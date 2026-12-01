;;; init-project.el --- Project navigation via project.el + ripgrep -*- lexical-binding: t; -*-

;; `project.el' is built into Emacs: it knows how to find a project's root
;; (via .git and friends) and provides commands like `project-find-file'.
;; Out of the box, `project-find-regexp' searches with grep; this module
;; wires it (and a keybinding) to ripgrep via the `rg' package instead.
;;
;; Keys live under C-c p (the "project" prefix), mirroring how C-c f is
;; our "find" prefix in init-finder.el.

(require 'cl-lib)

(use-package project
  :ensure nil                      ; built in to Emacs, not a package to install
  :custom
  ;; Keep the project list (remembered project roots) in var/, next to the
  ;; other Emacs-generated state, instead of ~/.emacs.d.
  (project-list-file (locate-user-emacs-file "projects"))
  (project-switch-commands '((?f "Find file"    project-find-file)
                             (?g "Find regexp"  project-find-regexp)
                             (?d "Dired"        project-dired)
                             (?c "Compile"      project-compile)
                             (?m "Magit"        magit-status)))
  :bind (("C-c p f" . project-find-file)
         ("C-c p p" . project-switch-project)
         ("C-c p g" . project-find-regexp)
         ("C-c p d" . project-dired)
         ("C-c p c" . project-compile)))

;; --- Make `project-find-file' use fd instead of find(1) --------------
;; `project.el' computes the file list via the generic function
;; `project-files'; the source comment in project.el explicitly names
;; it as the method to optimize. We specialize it for the VC backend
;; (what `project-current' returns in a git repo) to shell out to `fd',
;; which is much faster and respects .gitignore/.fdignore out of the box.
;; The default find-based implementation remains as a fallback when fd is
;; missing or a directory is remote (our call-process can't run fd over
;; TRAMP).
(defun my/project-fd-files (dir)
  "Return the sorted list of absolute file paths under DIR, using fd.
fd ignores hidden files unless asked otherwise, so pass --hidden; and
pass --print0 so filenames with spaces/newlines survive intact."
  (let ((output (with-temp-buffer
                  (let ((status (call-process "fd" nil t nil
                                               "--type" "f"
                                               "--hidden"
                                               "--color=never"
                                               "--print0"
                                               "."            ; match everything
                                               (directory-file-name dir))))
                    (unless (zerop status)
                      (error "fd failed in %s (exit %s): %s"
                             dir status (buffer-string)))
                    (buffer-string)))))
    (sort (split-string output "\0" t) #'string<)))

;; `project-files' is autoloaded along with the rest of project.el;
;; if we specialize it before project.el is actually loaded, our method
;; is silently lost when project.el gets defined later. Defer both method
;; and alias until project.el is loaded, whenever that happens.
(with-eval-after-load 'project
  (cl-defmethod project-files ((project (head vc)) &optional dirs)
    (let ((dirs (or dirs (list (project-root project)))))
      (if (and (executable-find "fd")
               (not (seq-some #'file-remote-p dirs)))
          (mapcan #'my/project-fd-files dirs)
        ;; fd unavailable or remote dir: fall back to the built-in
        ;; find-based implementation.
        (cl-call-next-method))))
  (when (executable-find "rg")
    (defalias 'project-find-regexp #'rg-project)))

;; `rg': Emacs frontend to ripgrep (the `rg' binary). We only need its
;; project integration (`rg-project'); if the `rg' binary is missing we
;; keep the default grep-based `project-find-regexp' instead. The alias
;; itself is set in `with-eval-after-load' above because project.el may
;; not be loaded yet at this point.
(use-package rg
  :commands (rg-project))

(provide 'init-project)
;;; init-project.el ends here

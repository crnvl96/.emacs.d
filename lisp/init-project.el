;;; init-project.el --- Project navigation via project.el + ripgrep -*- lexical-binding: t; -*-

;; `project.el' is built into Emacs: it knows how to find a project's root
;; (via .git and friends) and provides commands like `project-find-file'.
;; Out of the box, `project-find-regexp' searches with grep; this module
;; wires it (and a keybinding) to ripgrep via the `rg' package instead.
;;
;; Keys live under C-c p (the "project" prefix), mirroring how C-c f is
;; our "find" prefix in init-finder.el.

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

;; We deliberately do not specialize `project-files': stock project.el
;; lists files itself and works everywhere — machines without fd(1), and
;; remote (TRAMP) projects — with no fd/find dispatch to get wrong. This
;; mirrors d12frosted's setup, which keeps project.el stock and only
;; swaps the regexp search for ripgrep below.

;; `rg': Emacs frontend to ripgrep (the `rg' binary). We only need its
;; project integration (`rg-project'); if the `rg' binary is missing we
;; keep the default grep-based `project-find-regexp' instead. The alias
;; is set in `:init' (not `with-eval-after-load') so it is in place no
;; matter which order project.el and rg end up loading.
(use-package rg
  :commands (rg-project)
  :init
  (when (executable-find "rg")
    (defalias 'project-find-regexp #'rg-project)))

(provide 'init-project)
;;; init-project.el ends here

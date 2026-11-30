;;; early-init.el --- Settings before the first frame -*- lexical-binding: t; -*-

;; Redirect all Emacs-generated state (packages, native-comp cache, history,
;; auto-saves, Custom output) into `var/' so the repo root only holds
;; hand-edited files. This must happen before anything derives paths from
;; `user-emacs-directory'. The variables below are frozen at dump time and
;; therefore need explicit re-pointing; everything else resolves lazily.
(let ((old-user-emacs-directory user-emacs-directory))
  (setq user-emacs-directory (expand-file-name "var/" old-user-emacs-directory))
  (setq package-user-dir (expand-file-name "elpa/" user-emacs-directory)
        package-quickstart-file (expand-file-name "package-quickstart.el" user-emacs-directory)
        auto-save-list-file-prefix (expand-file-name "auto-save-list/.saves-" user-emacs-directory)
        abbrev-file-name (expand-file-name "abbrev_defs" user-emacs-directory))
  ;; Keep the dumped system native-comp cache dirs; redirect only the user one.
  (setq native-comp-eln-load-path
        (cons (expand-file-name "eln-cache/" user-emacs-directory)
              (let (system-dirs)
                (dolist (dir native-comp-eln-load-path (nreverse system-dirs))
                  (unless (string-prefix-p (expand-file-name old-user-emacs-directory)
                                           (expand-file-name dir))
                    (push dir system-dirs))))))
  (make-directory user-emacs-directory t))

(setq
  use-package-expand-minimally t
  use-package-minimum-reported-time (if init-file-debug 0 0.1)
  use-package-verbose init-file-debug
  use-package-always-ensure (not noninteractive)
  package-enable-at-startup nil  ; Let the init.el file handle this
  package-quickstart-file (expand-file-name "package-quickstart.el" user-emacs-directory)
  package-archives '(("melpa"        . "https://melpa.org/packages/")
                     ("gnu"          . "https://elpa.gnu.org/packages/")
                     ("nongnu"       . "https://elpa.nongnu.org/nongnu/")
                     ("melpa-stable" . "https://stable.melpa.org/packages/"))
  package-archive-priorities '(("gnu"    . 99)
                               ("nongnu" . 80)
                               ("melpa"  . 70)
                               ("melpa-stable" . 50)))

;; On macOS, make the physical Command key produce Control events, so
;; standard Emacs bindings are triggered with Cmd instead of Ctrl:
;;   C-x -> Cmd-x, C-c -> Cmd-c, C-f -> Cmd-f, C-x C-f -> Cmd-x Cmd-f, ...
;; The physical Control key keeps producing Control as well; set
;; `mac-control-modifier' (or `ns-control-modifier') to something else
;; (e.g. 'super) if you want to disable it. `mac-command-modifier' and
;; `ns-command-modifier' are aliases; set both for port compatibility.
;; Option stays Meta. Terminal Emacs never sees Cmd, so this is a no-op there.
(when (eq system-type 'darwin)
  (setq mac-command-modifier 'control
        ns-command-modifier 'control))

(when (fboundp 'tool-bar-mode)
  (tool-bar-mode -1))
(when (fboundp 'scroll-bar-mode)
  (scroll-bar-mode -1))

(setq default-frame-alist
      (append '((width . 120)
                (height . 40)
                (font . "Berkeley Mono-20"))
              default-frame-alist))

;;; early-init.el ends here

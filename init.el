;;; init.el --- Minimal Emacs defaults -*- lexical-binding: t; -*-

;;; Modules
;; Hand-edited modules live in modules/; state lives in var/.
;; Conventions: one feature per file, `modules/<name>.el' provides the
;; feature `<name>'; add the name to `my/modules' below to load it.
;; `user-init-file' is used because `user-emacs-directory' points at var/.
(defconst my/modules-directory
  (expand-file-name "modules" (file-name-directory user-init-file))
  "Directory of hand-edited modules loaded by init.el.")

(add-to-list 'load-path my/modules-directory)

(defun my/new-module (name)
  "Create `modules/NAME.el' with standard boilerplate.
Then add the feature NAME to `my/modules' to load it."
  (interactive "sModule name: ")
  (unless (string-match-p "\\`[a-z][a-z0-9-]*\\'" name)
    (user-error "Module name must match [a-z][a-z0-9-]*: %s" name))
  (let ((file (expand-file-name (concat name ".el") my/modules-directory)))
    (when (file-exists-p file)
      (user-error "Already exists: %s" file))
    (with-temp-file file
      (insert (format ";;; %s.el --- TODO: summary -*- lexical-binding: t; -*-\n\n" name)
              (format "(provide '%s)\n;;; %s.el ends here\n" name name)))
    (message "Created %s -- add '%s' to my/modules in init.el" file name)))

(defconst my/modules '(ui)
  "Modules to load at startup, in order. Each is a feature provided by
modules/<name>.el; see `my/modules-directory'.")

(dolist (module my/modules)
  (require module))

;; Package archives and built-in use-package.
(require 'package)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)
(setq package-archive-priorities
      '(("gnu" . 3)
        ("nongnu" . 2)
        ("melpa" . 1)))

(require 'use-package)
(setq use-package-always-ensure t)

(use-package which-key
  :ensure nil
  :custom
  (which-key-idle-delay 0.5)
  :config
  (which-key-mode 1)
  (which-key-add-key-based-replacements "C-c l" "eglot"))

(use-package eglot
  :ensure nil
  :bind (("C-c l e" . eglot)
         :map eglot-mode-map
         ("C-c l a" . eglot-code-actions)
         ("C-c l r" . eglot-rename)
         ("C-c l f" . eglot-format)
         ("C-c l o" . eglot-code-action-organize-imports)
         ("C-c l i" . eglot-find-implementation)
         ("C-c l t" . eglot-find-typeDefinition)
         ("C-c l q" . eglot-shutdown))
  :custom
  (eglot-autoshutdown t)
  (eglot-sync-connect nil)
  (eglot-extend-to-xref t))

(use-package key-chord
  :config
  (key-chord-mode 1)
  (dolist (chord '("jk" "kl" "sd" "df"))
    ;; Register globally so key-chord-input-method detects the chord, then
    ;; translate the chord event to a real C-x so mode-local C-x bindings work.
    (key-chord-define-global chord 'Control-X-prefix)
    (key-chord-define key-translation-map chord (kbd "C-x"))))

;; Keep recovery files out of project directories without disabling them.
(let ((recovery-dir (locate-user-emacs-file "recovery/")))
  (make-directory recovery-dir t)
  (setq backup-directory-alist (list (cons "." recovery-dir)))
  ;; Append so Emacs keeps its existing rules for remote files.
  (add-to-list 'auto-save-file-name-transforms
               (list ".*" recovery-dir 'sha256) 'append))

;; Keep settings written by Customize out of this hand-edited file.
(setq custom-file (locate-user-emacs-file "custom.el"))
(load custom-file 'noerror 'nomessage)

;;; init.el ends here

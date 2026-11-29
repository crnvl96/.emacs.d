;;; init.el --- Minimal Emacs defaults -*- lexical-binding: t; -*-

(setq inhibit-startup-screen t
      ring-bell-function #'ignore)
(setq-default indent-tabs-mode nil)

(column-number-mode 1)
(delete-selection-mode 1)
(global-auto-revert-mode 1)
(savehist-mode 1)
(save-place-mode 1)

;; Typography: Berkeley Mono for code, Berkeley Mono Variable for prose.
(set-face-attribute 'default nil :family "Berkeley Mono" :height 160)
(set-face-attribute 'fixed-pitch nil :family "Berkeley Mono" :height 160)
(set-face-attribute 'variable-pitch nil :family "Berkeley Mono Variable" :height 160)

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

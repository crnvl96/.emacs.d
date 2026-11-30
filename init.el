;;; init.el --- Minimal Emacs defaults -*- lexical-binding: t; -*-

;; `package-enable-at-startup' is nil (see early-init.el), so activation
;; must happen here instead — otherwise installed packages are not on the
;; load-path on any launch after the first one (the first launch only
;; succeeds because `use-package' installs, and installs activate).
(package-initialize)

(require 'use-package)

(setq use-package-always-ensure t)

(setq inhibit-startup-screen t
      ring-bell-function #'ignore)

(column-number-mode 1)
(recentf-mode 1)
(savehist-mode 1)
(save-place-mode 1)
(delete-selection-mode 1)
(global-auto-revert-mode 1)

;; Absolute line numbers in every non-minibuffer buffer.
(setq display-line-numbers-type 'absolute)
(global-display-line-numbers-mode 1)

(set-face-attribute 'default nil :family "Berkeley Mono" :height 160)
(set-face-attribute 'fixed-pitch nil :family "Berkeley Mono" :height 160)
(set-face-attribute 'variable-pitch nil :family "Berkeley Mono Variable" :height 160)

;; Local modules live in `modules/' and are loaded with `require'.
(add-to-list 'load-path (expand-file-name
                         "modules"
                         (file-name-directory (or load-file-name user-init-file))))

;; Theme: ef-themes on top of modus-themes (see modules/theme.el).
(require 'theme)

;; Import PATH (and a few env vars) from the login shell on macOS; a no-op
;; elsewhere.  Replaces exec-path-from-shell (see modules/path.el).
(require 'path)

(setq-default indent-tabs-mode nil)
(setq auto-save-default t
      auto-save-interval 300
      auto-save-timeout 30)

(use-package corfu
  :init
  (setq text-mode-ispell-word-completion nil)
  (setq read-extended-command-predicate #'command-completion-default-include-p)
  (setq tab-always-indent 'complete)
  (global-corfu-mode 1))

(use-package cape
  :commands (cape-file)
  :init
  (add-hook 'completion-at-point-functions #'cape-file))

(use-package vertico
  :init
  (vertico-mode 1))

(use-package orderless
  :init
  (setq completion-styles '(orderless basic))
  (setq completion-category-overrides '((file (styles partial-completion))))
  (setq completion-pcm-leading-wildcard t))

(use-package marginalia
  :init
  (marginalia-mode 1))

(use-package consult
  :bind (("C-c f h" . consult-history)
         ("C-c f i" . consult-info)
         ([remap Info-search] . consult-info)
         ("C-c f b" . consult-buffer)
         ("C-c f G" . consult-goto-line)
         ("C-c f f" . consult-fd)
         ("C-c f g" . consult-ripgrep)
         ("C-c f l" . consult-line))
  :init
  (advice-add #'register-preview :override #'consult-register-window)
  (setq register-preview-delay 0.5)
  (setq xref-show-xrefs-function #'consult-xref
        xref-show-definitions-function #'consult-xref)
  :config
  (consult-customize
   consult-theme :preview-key '(:debounce 0.2 any)
   consult-ripgrep consult-git-grep consult-grep consult-man
   consult-bookmark consult-recent-file consult-xref
   consult-source-bookmark consult-source-file-register
   consult-source-recent-file consult-source-project-recent-file
   :preview-key '(:debounce 0.4 any))
  (setq consult-narrow-key "<"))

(use-package undo-fu
  :commands (undo-fu-only-undo
             undo-fu-only-redo
             undo-fu-only-redo-all
             undo-fu-disable-checkpoint)
  :init
  (global-unset-key (kbd "C-z"))
  (global-set-key (kbd "C-z") #'undo-fu-only-undo)
  (global-set-key (kbd "C-S-z") #'undo-fu-only-redo))

(use-package undo-fu-session
  :init
  (undo-fu-session-global-mode 1))

(use-package markdown-mode
  :commands (gfm-mode
             gfm-view-mode
             markdown-mode
             markdown-view-mode)
  :mode (("\\.markdown\\'" . markdown-mode)
         ("\\.md\\'" . markdown-mode)
         ("README\\.md\\'" . gfm-mode))
  :bind
  (:map markdown-mode-map
        ("C-c C-e" . markdown-do)))

(use-package apheleia
  :commands (apheleia-mode
             apheleia-global-mode)
  :hook ((prog-mode . apheleia-mode)))

(use-package dumb-jump
  :commands dumb-jump-xref-activate
  :init
  (with-eval-after-load 'xref
    (add-hook 'xref-backend-functions #'dumb-jump-xref-activate 80))
  (setq dumb-jump-aggressive nil)
  (setq dumb-jump-max-find-time 3)
  (setq dumb-jump-selector 'completing-read)
  :config
  (when (executable-find "rg")
    (setq dumb-jump-force-searcher 'rg)
    (setq dumb-jump-prefer-searcher 'rg)))

(use-package org
  :ensure nil
  :commands (org-mode org-version)
  :mode (("\\.org\\'" . org-mode))
  :init
  (setq org-hide-leading-stars t)
  (setq org-startup-indented t)
  (setq org-adapt-indentation nil)
  (setq org-edit-src-content-indentation 0)
  (setq org-startup-truncated t))

(use-package org-appear
  :commands org-appear-mode
  :hook (org-mode . org-appear-mode))

(use-package eglot
  :ensure nil
  :custom
  (eglot-autoshutdown t)
  (eglot-sync-connect nil)
  (eglot-extend-to-xref t)
  :commands (eglot-ensure
             eglot-format-buffer))

(use-package helpful
  :commands (helpful-callable
             helpful-variable
             helpful-key
             helpful-command
             helpful-at-point
             helpful-function)
  :bind
  ([remap describe-command] . helpful-command)
  ([remap describe-function] . helpful-callable)
  ([remap describe-key] . helpful-key)
  ([remap describe-symbol] . helpful-symbol)
  ([remap describe-variable] . helpful-variable)
  :init
  (setq helpful-max-buffers 7))

(use-package server
  :ensure nil
  :if (not (daemonp))
  :preface
  (defun my-server-start ()
    "Start the Emacs server if no server process is currently active."
    (unless (server-running-p)
      (server-start)))
  :init
  (add-hook 'emacs-startup-hook #'my-server-start))

(use-package ghostel
  :commands (ghostel
             ghostel-status-indicator-mode)
  :bind
  (("C-x m" . ghostel)
   :map ghostel-semi-char-mode-map
   ("C-s" . consult-line)
   ("M-p" . (lambda () (interactive) (ghostel-send-key "p" "ctrl")))
   ("M-n" . (lambda () (interactive) (ghostel-send-key "n" "ctrl"))))
  :hook (after-init . ghostel-status-indicator-mode)
  :config
  ;; C-k: send C-k to the terminal and save the killed text into the kill-ring
  (defun my/ghostel-send-C-k-and-kill ()
    "Send `C-k' to ghostel and save the killed text into the kill-ring."
    (interactive)
    (kill-ring-save (point) (line-end-position))
    (ghostel-send-key "k" "ctrl"))
  (define-key ghostel-semi-char-mode-map (kbd "C-k") #'my/ghostel-send-C-k-and-kill)
  (add-to-list 'ghostel-eval-cmds '("find-file-other-window" find-file-other-window))
  (add-to-list 'ghostel-eval-cmds '("dired-other-window" dired-other-window))
  (add-to-list 'ghostel-eval-cmds '("magit-status-setup-buffer" magit-status-setup-buffer)))

(use-package ghostel-project
  :ensure nil
  :commands (ghostel-project
             ghostel-project-list-buffers)
  :bind (:map project-prefix-map
              ("m" . ghostel-project)
              ("M" . ghostel-project-list-buffers))
  :init
  (with-eval-after-load 'project
    (when (boundp 'project-kill-buffer-conditions)
      (add-to-list 'project-kill-buffer-conditions '(derived-mode . ghostel-mode)))))

(use-package which-key
  :ensure nil
  :custom
  (which-key-idle-delay 0.5)
  :config
  (which-key-mode 1)
  (which-key-add-key-based-replacements "C-c l" "eglot"))

(setq custom-file (locate-user-emacs-file "custom.el"))
(load custom-file 'noerror 'nomessage)

;;; init.el ends here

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

(set-face-attribute 'default nil :family "Berkeley Mono" :height 200)
(set-face-attribute 'fixed-pitch nil :family "Berkeley Mono" :height 200)
(set-face-attribute 'variable-pitch nil :family "Berkeley Mono Variable" :height 200)

(use-package ef-themes
             :demand t
             :config
             (ef-themes-take-over-modus-themes-mode 1)
             (setq modus-themes-mixed-fonts t)
             (setq modus-themes-italic-constructs t)
             (modus-themes-load-theme 'ef-dark))

;; Installed from upstream (https://github.com/purcell/exec-path-from-shell)
;; rather than nongnu ELPA, which still only publishes 2.2 (which triggers
;; Emacs 31.1 native-comp obsolete-function warnings for cl-gensym).
;; `:rev' is pinned to the 2.3 tag rather than `:last-release', because
;; package-vc determines releases from the "Package-Version:" header, which
;; still reads 2.2 at the 2.3 tag. `:vc' implies its own install, so the
;; archive fallback in `use-package-always-ensure' is automatically skipped.
;; Only install/load outside macOS: on macOS this machine launches Emacs
;; from the terminal, which inherits the full shell environment. On other
;; platforms (desktop launchers, systemd --user daemons, ...) GUI/daemon
;; Emacs can get a minimal environment, so the shell env is imported there.
(use-package exec-path-from-shell
             :if (and (not (eq system-type 'darwin))
                      (or (display-graphic-p) (daemonp)))
             :demand t
             :vc (:url "https://github.com/purcell/exec-path-from-shell"
                       :rev "2.3")
             :functions exec-path-from-shell-initialize
             ;; Keep the default arguments ("-l" "-i"): PATH is assembled in
             ;; `.zshrc' (mise activate, plus brew/cargo from `.zprofile'/
             ;; `.zshenv'), so a non-interactive login shell would miss the
             ;; mise shims and tool bin dirs. Cost is only ~70ms.
             :config
             (dolist (var '("TMPDIR" "SSH_AUTH_SOCK"
                            "LANG" "LC_CTYPE"))
               (add-to-list 'exec-path-from-shell-variables var))
             (exec-path-from-shell-initialize))

(use-package recentf
             :ensure nil
             :init
             (setq recentf-auto-cleanup (if (daemonp) 300 'never))
             (setq recentf-exclude
                   (list "\\.tar$" "\\.tbz2$" "\\.tbz$" "\\.tgz$" "\\.bz2$"
                         "\\.bz$" "\\.gz$" "\\.gzip$" "\\.xz$" "\\.zip$"
                         "\\.7z$" "\\.rar$"
                         "COMMIT_EDITMSG\\'"
                         "\\.\\(?:gz\\|gif\\|svg\\|png\\|jpe?g\\|bmp\\|xpm\\)$"
                         "-autoloads\\.el$" "autoload\\.el$"))
             (recentf-mode 1)
             :config
             ;; A cleanup depth of -90 ensures that `recentf-cleanup' runs before
             ;; `recentf-save-list', allowing stale entries to be removed before the list
             ;; is saved by `recentf-save-list', which is automatically added to
             ;; `kill-emacs-hook' by `recentf-mode'.
             (add-hook 'kill-emacs-hook #'recentf-cleanup -90))

(use-package savehist
             :ensure nil
             :init
             (setq history-length 300)
             (setq savehist-autosave-interval 600)
             (savehist-mode 1))

(use-package saveplace
             :ensure nil
             :init
             (setq save-place-limit 400)
             (save-place-mode 1))

;; Native compilation reports only "important" warnings by default;
;; report every warning (and all errors) from async native compilation
;; so nothing is silently dropped from *Async-native-compile-log*.
;; Warnings are not persisted to disk; save the buffer before quitting:
;;   C-x b *Warnings* RET
;;   C-x C-w ~/emacs-warnings.log RET
;; *Warnings* holds only the filtered, user-facing warnings. For the
;; complete record, save the other two buffers the same way:
;;   *Async-native-compile-log* - full raw native-compiler output
;;   *Compile-Log* - byte-compilation warnings (packages)
(setq native-comp-async-warnings-errors-kind 'all)

(setq-default indent-tabs-mode nil)
(delete-selection-mode 1)

(setq auto-revert-interval 3
      auto-revert-remote-files nil
      auto-revert-use-notify t
      auto-revert-avoid-polling nil)
(global-auto-revert-mode 1)

(setq auto-save-default t
      auto-save-interval 300
      auto-save-timeout 30)

(let ((recovery-dir (locate-user-emacs-file "recovery/")))
  (make-directory recovery-dir t)
  (setq backup-directory-alist (list (cons "." recovery-dir)))
  (add-to-list 'auto-save-file-name-transforms
               (list ".*" recovery-dir 'sha256) 'append))

(use-package corfu
             :init
             (setq text-mode-ispell-word-completion nil)
             (setq read-extended-command-predicate #'command-completion-default-include-p)
             (setq tab-always-indent 'complete)
             (global-corfu-mode 1))

(use-package cape
             :commands (cape-dabbrev cape-file cape-elisp-block)
             :bind ("C-c p" . cape-prefix-map)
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
             :bind (:map minibuffer-local-map
                         ("M-A" . marginalia-cycle))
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

(use-package buffer-terminator
             :demand t
             :config
             (setq buffer-terminator-verbose nil)
             (setq buffer-terminator-inactivity-timeout (* 30 60))
             (setq buffer-terminator-interval (* 10 60))
             (buffer-terminator-mode 1))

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

(use-package key-chord
             :config
             (key-chord-mode 1)
             (dolist (chord '("jk" "kl" "sd" "df"))
               (key-chord-define-global chord 'Control-X-prefix)
               (key-chord-define key-translation-map chord (kbd "C-x"))))

(setq custom-file (locate-user-emacs-file "custom.el"))
(load custom-file 'noerror 'nomessage)

;;; init.el ends here

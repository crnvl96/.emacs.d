;;; init.el --- Minimal Emacs defaults -*- lexical-binding: t; -*-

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
(blink-cursor-mode -1)
(global-hl-line-mode 1)

;; Do not break long lines onto the next screen line; truncate them at
;; the window edge instead.  Scroll horizontally with `C-x <' / `C-x >',
;; or per buffer with `M-x toggle-truncate-lines'.
(setq-default truncate-lines t)

;; Absolute line numbers in every non-minibuffer buffer.
(setq display-line-numbers-type 'absolute)
(global-display-line-numbers-mode 1)

(setq-default indent-tabs-mode nil)

(set-face-attribute 'default nil :family "Berkeley Mono" :height 140)
(set-face-attribute 'fixed-pitch nil :family "Berkeley Mono" :height 140)
(set-face-attribute 'variable-pitch nil :family "Berkeley Mono Variable" :height 140)

;; Local modules live in `modules/' and are loaded with `require'.
(add-to-list 'load-path (expand-file-name
                         "modules"
                         (file-name-directory (or load-file-name user-init-file))))

;; Theme: ef-themes on top of modus-themes (see modules/theme.el).
(require 'theme)

;; Import PATH (and a few env vars) from the login shell on macOS; a no-op
;; elsewhere.  Replaces exec-path-from-shell (see modules/path.el).
(require 'path)

;; macOS GUI: make Cmd behave like Control (see modules/keys.el).
(require 'keys)

;; Completion framework: corfu/cape in-buffer, orderless matching style
;; (see modules/completion.el).
(require 'completion)

;; Minibuffer completion UI: vertico + marginalia (see modules/minibuffer-config.el).
(require 'minibuffer-config)

;; Search and navigation commands: consult (see modules/finder-config.el).
(require 'finder-config)

;; Jump navigation: avy (see modules/navigation.el).
(require 'navigation)

;; Undo: undo-fu + undo-fu-session (see modules/undo.el).
(require 'undo)

;; Markdown editing (see modules/md-config.el).
(require 'md-config)

;; Automatic formatting: apheleia (see modules/formatter.el).
(require 'formatter)

;; LSP: eglot and dumb-jump (see modules/lsp-features.el).
(require 'lsp-features)

;; Go: go-mode, gopls via eglot, gofmt via apheleia (see modules/go.el).
(require 'go)

;; Org mode (see modules/org-config.el).
(require 'org-config)

;; Git: magit (see modules/git.el).
(require 'git)

;; Better help buffers: helpful (see modules/help-config.el).
(require 'help-config)

;; Emacs server: auto-start on launch (see modules/server-config.el).
(require 'server-config)

;; Terminal emulator: ghostel (see modules/term-config.el).
(require 'term-config)

(setq custom-file (locate-user-emacs-file "custom.el"))
(load custom-file 'noerror 'nomessage)

;;; init.el ends here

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

;; Absolute line numbers in every non-minibuffer buffer.
(setq display-line-numbers-type 'absolute)
(global-display-line-numbers-mode 1)

(setq-default indent-tabs-mode nil)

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

;; macOS GUI: make Cmd behave like Control (see modules/keys.el).
(require 'keys)

;; Completion framework: corfu/cape in-buffer, orderless matching style
;; (see modules/completion.el).
(require 'completion)

;; Minibuffer completion UI: vertico + marginalia (see modules/minibuffer-config.el).
(require 'minibuffer-config)

;; Search and navigation commands: consult (see modules/finder-config.el).
(require 'finder-config)

;; Undo: undo-fu + undo-fu-session (see modules/undo.el).
(require 'undo)

;; Markdown editing (see modules/md-config.el).
(require 'md-config)

;; Automatic formatting: apheleia (see modules/formatter.el).
(require 'formatter)

;; LSP: eglot and dumb-jump (see modules/lsp-features.el).
(require 'lsp-features)

;; Org mode (see modules/org-config.el).
(require 'org-config)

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

;; Emacs server: auto-start on launch (see modules/server-config.el).
(require 'server-config)

;; Terminal emulator: ghostel (see modules/term-config.el).
(require 'term-config)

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

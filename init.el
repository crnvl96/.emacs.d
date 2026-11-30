;;; init.el --- Minimal Emacs defaults -*- lexical-binding: t; -*-

;; Package archives and built-in use-package.
(require 'package)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)
(setq package-archive-priorities
      '(("gnu" . 3)
        ("nongnu" . 2)
        ("melpa" . 1)))

(require 'use-package)
(setq use-package-always-ensure t)

;; GUI or daemon Emacs does not inherit the login shell's environment.
(use-package exec-path-from-shell
  :if (or (display-graphic-p) (daemonp))
  :demand t
  :functions exec-path-from-shell-initialize
  :config
  (dolist (var '("TMPDIR"
                 "SSH_AUTH_SOCK" "SSH_AGENT_PID"
                 "GPG_AGENT_INFO"
                 "LANG" "LC_CTYPE"))
    (add-to-list 'exec-path-from-shell-variables var))
  (exec-path-from-shell-initialize))

;; Recentf is an Emacs package that maintains a list of recently
;; accessed files, making it easy to reopen files you worked on recently.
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
  ;; Enable `recentf-mode'
  (recentf-mode 1)
  :config
  ;; A cleanup depth of -90 ensures that `recentf-cleanup' runs before
  ;; `recentf-save-list', allowing stale entries to be removed before the list
  ;; is saved by `recentf-save-list', which is automatically added to
  ;; `kill-emacs-hook' by `recentf-mode'.
  (add-hook 'kill-emacs-hook #'recentf-cleanup -90))

;; savehist is an Emacs feature that preserves the minibuffer history between
;; sessions. It saves the history of inputs in the minibuffer, such as commands,
;; search strings, and other prompts, to a file. This allows users to retain
;; their minibuffer history across Emacs restarts.
(use-package savehist
  :ensure nil
  :init
  (setq history-length 300)
  (setq savehist-autosave-interval 600)
  (savehist-mode 1))

;; save-place-mode enables Emacs to remember the last location within a file
;; upon reopening. This feature is particularly beneficial for resuming work at
;; the precise point where you previously left off.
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

;; Auto-revert updates buffers automatically when the underlying file
;; changes on disk.
(setq auto-revert-interval 3
      auto-revert-remote-files nil
      auto-revert-use-notify t
      auto-revert-avoid-polling nil)
(global-auto-revert-mode 1)

;; Hand-edited modules live in modules/; state lives in var/.
;; Loaded after the package bootstrap so modules may use use-package.
;; user-init-file is used because `user-emacs-directory' points at var/.
(add-to-list 'load-path
             (expand-file-name "modules" (file-name-directory user-init-file)))
(require 'auto-save)
(require 'completion)
(require 'undo)
(require 'markdown)
(require 'formatting)
(require 'goto-definition)
(require 'org-config)
(require 'eglot-config)
(require 'buffers)
(require 'helpful-config)
(require 'server-config)
(require 'ghostel-config)
(require 'ef-themes-config)
(require 'ui)
(require 'keys)

;; Keep settings written by Customize out of this hand-edited file.
(setq custom-file (locate-user-emacs-file "custom.el"))
(load custom-file 'noerror 'nomessage)

;;; init.el ends here

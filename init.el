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

;; Auto-save protects against data loss in a crash. Use `recover-file' or
;; `recover-session' to restore unsaved changes. Note: the interval/timeout
;; values below are Emacs's own defaults, pinned explicitly.
(setq auto-save-default t
      ;; Trigger an auto-save after 300 keystrokes.
      auto-save-interval 300
      ;; Trigger an auto-save after 30 seconds of idle time.
      auto-save-timeout 30)

;; Keep recovery files out of project directories without disabling them.
(let ((recovery-dir (locate-user-emacs-file "recovery/")))
  (make-directory recovery-dir t)
  (setq backup-directory-alist (list (cons "." recovery-dir)))
  ;; Append so Emacs keeps its existing rules for remote files.
  (add-to-list 'auto-save-file-name-transforms
               (list ".*" recovery-dir 'sha256) 'append))

;; Corfu enhances in-buffer completion by displaying a compact popup with
;; candidates. Candidates are inserted with TAB and selected with RET.
;; Corfu's auto mode is intentionally NOT enabled: continuous polling of
;; heavy completion-at-point functions on every keystroke adds latency and
;; is a hazard with untrusted code. Complete explicitly with TAB instead.
(use-package corfu
  :init
  ;; Disable Ispell completion function. As an alternative try `cape-dict'.
  (setq text-mode-ispell-word-completion nil)
  ;; Hide commands in M-x which do not apply to the current mode.
  (setq read-extended-command-predicate #'command-completion-default-include-p)
  ;; Enable completion by pressing TAB.
  (setq tab-always-indent 'complete)
  (global-corfu-mode 1))

;; Cape (Completion At Point Extensions) extends completion-at-point with
;; extra backends (dabbrev, file names, elisp blocks).
(use-package cape
  :commands (cape-dabbrev cape-file cape-elisp-block)
  :bind ("C-c p" . cape-prefix-map)
  :init
  ;; Add to the global default value of `completion-at-point-functions'
  ;; which is used by `completion-at-point'.
  (add-hook 'completion-at-point-functions #'cape-file))

;; Vertico provides a vertical completion interface for the minibuffer.
(use-package vertico
  :init
  ;; (setq vertico-scroll-margin 0) ;; Different scroll margin
  ;; (setq vertico-count 20)       ;; Show more candidates
  ;; (setq vertico-resize t)       ;; Grow and shrink the minibuffer
  ;; (setq vertico-cycle t)        ;; Enable cycling for `vertico-next/previous'
  (vertico-mode 1))

;; Orderless: several space-separated patterns matched in any order.
(use-package orderless
  :init
  (setq completion-styles '(orderless basic))
  (setq completion-category-overrides '((file (styles partial-completion))))
  ;; Emacs 31: partial-completion behaves like substring
  (setq completion-pcm-leading-wildcard t))

;; Marginalia annotates minibuffer candidates with extra information.
(use-package marginalia
  :bind (:map minibuffer-local-map
         ("M-A" . marginalia-cycle))
  :init
  ;; Activate in :init so the mode is enabled right away.
  (marginalia-mode 1))

;; Consult provides commands for efficient searching and navigation.
(use-package consult
  ;; Replace bindings. Lazily loaded by `use-package'.
  :bind (;; C-c bindings in `mode-specific-map'
         ("C-c f h" . consult-history)
         ("C-c f i" . consult-info)
         ([remap Info-search] . consult-info)
         ("C-c f b" . consult-buffer)                ;; orig. switch-to-buffer
         ("C-c f G" . consult-goto-line)             ;; orig. goto-line
         ("C-c f f" . consult-fd)
         ("C-c f g" . consult-ripgrep)
         ("C-c f l" . consult-line))
  :init
  ;; Tweak the register preview for `consult-register-load',
  ;; `consult-register-store' and the built-in commands.
  (advice-add #'register-preview :override #'consult-register-window)
  (setq register-preview-delay 0.5)
  ;; Use Consult to select xref locations with preview
  (setq xref-show-xrefs-function #'consult-xref
        xref-show-definitions-function #'consult-xref)
  :config
  ;; Preview with a small debounce; disable per-command if it feels laggy.
  (consult-customize
   consult-theme :preview-key '(:debounce 0.2 any)
   consult-ripgrep consult-git-grep consult-grep consult-man
   consult-bookmark consult-recent-file consult-xref
   consult-source-bookmark consult-source-file-register
   consult-source-recent-file consult-source-project-recent-file
   :preview-key '(:debounce 0.4 any))
  (setq consult-narrow-key "<"))

;; Hand-edited modules live in modules/; state lives in var/.
;; Loaded after the package bootstrap so modules may use use-package.
;; user-init-file is used because `user-emacs-directory' points at var/.
(add-to-list 'load-path
             (expand-file-name "modules" (file-name-directory user-init-file)))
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

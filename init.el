;;; init.el --- Minimal Emacs defaults -*- lexical-binding: t; -*-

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

;; undo-fu is a lightweight wrapper around Emacs' built-in undo system.
;; It fixes two issues of the default undo:
;;   1. Redo requires two steps (`undo' then `undo-only'... ).
;;   2. Accidental over-redo steps past the point you started from.
(use-package undo-fu
             :commands (undo-fu-only-undo
                         undo-fu-only-redo
                         undo-fu-only-redo-all
                         undo-fu-disable-checkpoint)
             :init
             (global-unset-key (kbd "C-z"))
             (global-set-key (kbd "C-z") #'undo-fu-only-undo)
             (global-set-key (kbd "C-S-z") #'undo-fu-only-redo))

;; undo-fu-session saves undo history across Emacs sessions, so undo works
;; even after restarting Emacs.
(use-package undo-fu-session
             :init
             (undo-fu-session-global-mode 1))

;; The markdown-mode package provides a major mode for Emacs for syntax
;; highlighting, editing commands, and preview support for Markdown documents.
;; It supports core Markdown syntax as well as extensions like GitHub
;; Flavored Markdown (GFM).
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

;; Apheleia runs code formatters (Shfmt, Black, Prettier, rustfmt, gofmt,
;; stylua, ...) asynchronously from `after-save-hook' and patches the result
;; into the buffer without moving the cursor. Formatting only happens for
;; modes whose formatter executable is found; otherwise it is a no-op.
(use-package apheleia
             :commands (apheleia-mode
                         apheleia-global-mode)
             :hook ((prog-mode . apheleia-mode)))

;; dumb-jump finds definitions with regex heuristics across project files.
;; It plugs into `xref-backend-functions' as a language-agnostic fallback:
;; eglot's backend (project-local) wins when active; priority 80 keeps
;; dumb-jump behind any more specific backend.
(use-package dumb-jump
             :commands dumb-jump-xref-activate
             :init
             (with-eval-after-load 'xref
                                   (add-hook 'xref-backend-functions #'dumb-jump-xref-activate 80))
             (setq dumb-jump-aggressive nil)
             ;; (setq dumb-jump-quiet t)
             ;; Seconds a search command may run before dumb-jump warns.
             (setq dumb-jump-max-find-time 3)
             ;; Use `completing-read' so jump-target selection integrates with the
             ;; completing framework in use (Vertico here).
             (setq dumb-jump-selector 'completing-read)
             :config
             ;; Prefer ripgrep when available: significantly faster and more accurate
             ;; than the default searchers.
             (when (executable-find "rg")
               (setq dumb-jump-force-searcher 'rg)
               (setq dumb-jump-prefer-searcher 'rg)))

;; Org itself is built into Emacs; use the built-in instead of downloading a
;; replacement from the archives.
(use-package org
             :ensure nil
             :commands (org-mode org-version)
             :mode (("\\.org\\'" . org-mode))
             :init
             (setq org-hide-leading-stars t)
             (setq org-startup-indented t)
             (setq org-adapt-indentation nil)
             (setq org-edit-src-content-indentation 0)
             ;; (setq org-fontify-done-headline t)
             ;; (setq org-fontify-todo-headline t)
             ;; (setq org-fontify-whole-heading-line t)
             ;; (setq org-fontify-quote-and-verse-blocks t)
             (setq org-startup-truncated t))

;; org-appear temporarily reveals normally hidden elements (emphasis markers,
;; links, entities) when the cursor enters them, and hides them again when
;; the cursor leaves.
(use-package org-appear
             :commands org-appear-mode
             :hook (org-mode . org-appear-mode))

;; Eglot (built into Emacs) is a Language Server Protocol client. It talks
;; to external language servers for diagnostics (via flymake), completion,
;; go-to-definition, rename, and formatting. The servers are separate
;; executables that must be installed per language (e.g. rust-analyzer,
;; gopls, python-lsp-server); without one, `eglot-ensure' in a buffer is a
;; no-op with a message. Dumb-jump (configured above) stays the
;; fallback definition finder when no server is active.
(use-package eglot
             :ensure nil
             :custom
             (eglot-autoshutdown t)
             (eglot-sync-connect nil)
             (eglot-extend-to-xref t)
             :commands (eglot-ensure
                         eglot-format-buffer))

;; --- Python example, NOT enabled ------------------------------------------
;; Requires python-lsp-server:  pip3 install "python-lsp-server[all]"
;; Uncomment to enable automatic eglot for Python buffers:
;;
;(add-hook 'python-mode-hook #'eglot-ensure)
;(add-hook 'python-ts-mode-hook #'eglot-ensure)
;(setq-default eglot-workspace-configuration
;              '(:pylsp (:plugins
;                        (:isort (:enabled t)
;                         :autopep8 (:enabled t)
;                         :pylint (:enabled t)
;                         :pycodestyle (:enabled t)
;                         :flake8 (:enabled t)
;                         :pyflakes (:enabled t)
;                         :pydocstyle (:enabled t)
;                         :mccabe (:enabled t)
;                         :yapf (:enabled :json-false)
;                         :rope_autoimport (:enabled :json-false)))))

;; buffer-terminator automatically and safely kills inactive buffers,
;; reducing the number of open buffers, active modes, timers, and processes.
;; The defaults (kill buffers unused for 30 minutes, checked every 10
;; minutes) suit most users; see `buffer-terminator-rules-alist' to decide
;; which buffers to keep or kill.
(use-package buffer-terminator
             ; global mode: eager load (this config does not eager-load package autoloads)
             :demand t
             :config
             ;; Enable/disable verbose mode to log buffer cleanup events
             (setq buffer-terminator-verbose nil)
             ;; Inactivity timeout (in seconds) after which buffers are considered
             ;; inactive (default is 30 minutes):
             (setq buffer-terminator-inactivity-timeout (* 30 60)) ; 30 minutes
             ;; How frequently the cleanup process runs (default is every 10 minutes):
             (setq buffer-terminator-interval (* 10 60))           ; 10 minutes
             (buffer-terminator-mode 1))

;; Helpful is an alternative to the built-in Emacs help that provides much
;; more contextual information. The describe-* help commands are remapped to
;; their helpful counterparts.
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

;; The Emacs server lets external programs (emacsclient) connect to a single
;; running Emacs instance, opening files in the existing session instead of
;; starting a new process each time. Once it runs, e.g. "emacsclient -n
;; filename.txt" opens the file in the active session without blocking the
;; terminal.
;;
;; Typical use with coding agents (pi's ctrl+g, i.e. `app.editor.external'):
;; the external editor command should be a BLOCKING client invocation, e.g.
;;   emacsclient FILE
;; so the agent waits until editing is finished (C-x # / `server-edit') and
;; then reads the edited file back. `emacsclient -n' would return immediately
;; and the agent would see the unedited file.
;;
;; Note: when Emacs itself is running as a daemon (--daemon[=name]) the server
;; socket is already set up automatically at daemon startup; this block exists
;; for non-daemon instances (e.g. a plain `emacs' on a desktop). It never
;; interferes with a daemon: :if excludes daemon instances, and
;; `server-running-p' guards against double-starting.
(use-package server
             :ensure nil
             :if (not (daemonp))
             :preface
             (defun my-server-start ()
               "Start the Emacs server if no server process is currently active."
               (unless (server-running-p)
                 (server-start)))
             :init
             ;; Start the server only after Emacs has finished initializing.
             (add-hook 'emacs-startup-hook #'my-server-start))

;; Ghostel is a terminal emulator powered by libghostty-vt (the VT engine
;; behind the Ghostty terminal): synchronized output, true color, Kitty
;; keyboard/graphics protocols, hyperlinks, OSC progress reports, and shell
;; integration (directory tracking, prompt navigation) out of the box for
;; bash, zsh, fish, and nushell.
;;
;; On first interactive use, Ghostel offers to download a prebuilt native
;; module (no toolchain required).
;;
;; M-x ghostel, or C-x m. C-x m takes over the compose-mail binding, matching
;; the upstream recommended setup.
(use-package ghostel
             :commands (ghostel
                         ghostel-status-indicator-mode)
             :bind
             (("C-x m" . ghostel)
              :map ghostel-semi-char-mode-map
              ;; Incremental search through scrollback (consult is installed):
              ("C-s" . consult-line)
              ;; eshell-style history navigation: M-p / M-n send C-p / C-n
              ("M-p" . (lambda () (interactive) (ghostel-send-key "p" "ctrl")))
              ("M-n" . (lambda () (interactive) (ghostel-send-key "n" "ctrl"))))
             :hook (after-init . ghostel-status-indicator-mode)
             :config
             ;; C-u: send ^U to the terminal (readline's `unix-line-discard': kill from
             ;; point back to the start of the line) instead of Emacs' `universal-argument',
             ;; matching a normal terminal.  Drop it from the pass-through exceptions;
             ;; setopt runs the defcustom's :set function, which rebuilds the keymap.
             (setopt ghostel-keymap-exceptions (remove "C-u" ghostel-keymap-exceptions))
             ;; C-k: send C-k to the terminal and save the killed text into the kill-ring
             (defun my/ghostel-send-C-k-and-kill ()
               "Send `C-k' to ghostel and save the killed text into the kill-ring."
               (interactive)
               (kill-ring-save (point) (line-end-position))
               (ghostel-send-key "k" "ctrl"))
             (define-key ghostel-semi-char-mode-map (kbd "C-k") #'my/ghostel-send-C-k-and-kill)
             ;; Whitelist Emacs functions callable from the shell (via `ghostel_cmd'):
             ;;   e()   { ghostel_cmd find-file-other-window "$@"; }    # open file in Emacs
             ;;   dow() { ghostel_cmd dired-other-window "$@"; }        # dired
             ;;   gst() { ghostel_cmd magit-status-setup-buffer "$(pwd)"; }  # magit
             (add-to-list 'ghostel-eval-cmds '("find-file-other-window" find-file-other-window))
             (add-to-list 'ghostel-eval-cmds '("dired-other-window" dired-other-window))
             (add-to-list 'ghostel-eval-cmds '("magit-status-setup-buffer" magit-status-setup-buffer)))

;; ghostel-project ships with the ghostel package: open project terminals
;; via the project prefix map (`C-x p m') and list them (`C-x p M').
;; :ensure nil because ghostel-project is not a separate ELPA package.
(use-package ghostel-project
             :ensure nil
             :commands (ghostel-project
                         ghostel-project-list-buffers)
             :bind (:map project-prefix-map
                         ("m" . ghostel-project)
                         ("M" . ghostel-project-list-buffers))
             ;; `project-kill-buffers' should kill the project's terminals too. The
             ;; variable only exists once project.el is loaded; adjust it then, keeping
             ;; ghostel-project itself lazy. (Emacs >= 28's project switching uses
             ;; transient for its command list, so the old `project-switch-commands'
             ;; knob from the Ghostel README no longer exists.)
             :init
             (with-eval-after-load 'project
                                   (when (boundp 'project-kill-buffer-conditions)
                                     (add-to-list 'project-kill-buffer-conditions '(derived-mode . ghostel-mode)))))

;; which-key pops up a summary of the keys available after a prefix
;; (e.g. C-c) once you pause for `which-key-idle-delay' seconds, so
;; prefixes are discoverable without memorizing every binding.
(use-package which-key
             :ensure nil
             :custom
             (which-key-idle-delay 0.5)
             :config
             (which-key-mode 1)
             (which-key-add-key-based-replacements "C-c l" "eglot"))

;; key-chord triggers a command when two keys are typed in quick
;; succession. These chords all stand in for C-x so mode-local C-x
;; bindings keep working.
(use-package key-chord
             :config
             (key-chord-mode 1)
             (dolist (chord '("jk" "kl" "sd" "df"))
               ;; Register globally so key-chord-input-method detects the chord, then
               ;; translate the chord event to a real C-x so mode-local C-x bindings work.
               (key-chord-define-global chord 'Control-X-prefix)
               (key-chord-define key-translation-map chord (kbd "C-x"))))

;; Keep settings written by Customize out of this hand-edited file.
(setq custom-file (locate-user-emacs-file "custom.el"))
(load custom-file 'noerror 'nomessage)

;;; init.el ends here

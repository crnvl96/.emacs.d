;;; init-eglot.el --- LSP client (eglot) for Go and Rust -*- lexical-binding: t; -*-

;; eglot ships with Emacs (since 29) and drives external language servers.
;; It is already mapped to both major modes in `eglot-server-programs':
;;
;;   Go    -> gopls         (go-ts-mode / go-mode)
;;   Rust  -> rust-analyzer (rust-ts-mode / rust-mode)
;;
;; Formatting is done by the servers (textDocument/formatting) and applied
;; on save via a buffer-local `before-save-hook' (depth -10, so eglot's
;; willSave notification sees the formatted text).  It is a no-op in
;; buffers eglot is not managing.  To format only on demand instead, drop
;; the `add-hook' line in `init-eglot--mode-setup' and use M-x
;; eglot-format-buffer manually.
;;
;; Go: gopls formats either with gofmt or gofumpt, picked via its
;; `gofumpt' workspace setting:
;;   * gofumpt executable on PATH -> gofumpt (a stricter superset of gofmt)
;;   * otherwise                  -> gofmt (gopls default)
;; Caveat: gopls vendors gofumpt internally (`go version -m "$(which gopls)"'
;; lists mvdan.cc/gofumpt), so the binary is not strictly required; the
;; `executable-find' guard exists because this config wants "gofumpt if
;; present, else gofmt".  Drop the guard to always use gofumpt.
;;
;; Rust: rust-analyzer formats with rustfmt (ships with the toolchain, so
;; nothing to configure).  Its on-save check command is `cargo check' by
;; default; when the cargo-clippy subcommand is installed we point
;; `rust-analyzer.check.command' at clippy instead.  This uses the
;; `check.command' key inside the `:rust-analyzer' workspace section
;; (equivalent to the `check.command' rust-analyzer setting); it is sent
;; in workspace/didChangeConfiguration, which rust-analyzer applies to
;; subsequent checks.  The rust-analyzer manual recommends
;; :initializationOptions for settings needed before the first request
;; (see https://rust-analyzer.github.io/book/other_editors.html); the
;; workspace setting is sufficient for the check command and keeps all
;; server configuration in one place.  Remove that branch to keep the
;; default `cargo check'.

;; Plain `defvar' so the byte compiler doesn't warn about assignments to a
;; free variable; eglot's own `defcustom' supplies the default and docstring
;; when it loads (`defvar' won't clobber it).
(defvar eglot-workspace-configuration nil)
(declare-function eglot-ensure "eglot")
(declare-function eglot-format-buffer "eglot")
(declare-function eglot-managed-p "eglot")

(defun init-eglot--format-before-save ()
  "Format the buffer with eglot, but only if eglot is managing it."
  (when (eglot-managed-p)
    (eglot-format-buffer)))

(defun init-eglot--mode-setup ()
  "Enable eglot for the current buffer and format on save."
  (add-hook 'before-save-hook #'init-eglot--format-before-save -10 t)
  (eglot-ensure))

;; Build `eglot-workspace-configuration' once, before any server connects:
;; eglot sends it as workspace/didChangeConfiguration on initialization.
;; Sections for absent tools are omitted entirely, leaving that server's
;; defaults in place.
(let ((config nil))
  ;; gopls: gofumpt when present, else gofmt (default).
  (when (executable-find "gofumpt")
    (push '(:gopls . ((gofumpt . t))) config))
  ;; rust-analyzer: prefer clippy when the clippy cargo subcommand exists.
  (when (executable-find "cargo-clippy")
    (push '(:rust-analyzer . ((check . ((command . "clippy"))))) config))
  (when config
    (setq-default eglot-workspace-configuration config)))

;; `:ensure nil' because eglot is built into Emacs since 29.
(use-package eglot
  :ensure nil
  :hook ((go-ts-mode go-mode rust-ts-mode rust-mode) . init-eglot--mode-setup))

(provide 'init-eglot)
;;; init-eglot.el ends here

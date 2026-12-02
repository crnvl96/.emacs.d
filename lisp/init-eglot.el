;;; init-eglot.el --- LSP client (eglot) and Go via gopls -*- lexical-binding: t; -*-

;; eglot ships with Emacs (since 29) and drives external language servers;
;; for Go that is gopls. Emacs 31's built-in `go-ts-mode' (see
;; init-treesit.el) is already mapped to gopls in `eglot-server-programs',
;; so there is nothing to install client-side beyond gopls itself:
;;
;;   go install golang.org/x/tools/gopls@latest
;;
;; Formatting is done by the server (textDocument/formatting). Which
;; formatter it uses is selected with the gopls `gofumpt' workspace
;; setting, NOT by installing a hook per buffer:
;;
;;   * gofumpt executable on PATH -> gopls formats with gofumpt (a stricter
;;     superset of gofmt)
;;   * otherwise                  -> setting left unset; gopls falls back
;;     to its default, gofmt
;;
;; Caveat: gopls vendors gofumpt internally (see
;; `go version -m "$(which gopls)"') and implements gofumpt semantics by
;; itself, so the gofumpt *binary* is not strictly required for gopls to
;; format with gofumpt. The `executable-find' guard below is there because
;; this config wants "gofumpt if present, else gofmt"; drop the guard if
;; you want gofumpt unconditionally.
;;
;; `eglot-format-buffer' is bound onto `before-save-hook' (buffer-locally,
;; depth -10 so eglot's willSave notification sees the formatted text),
;; and is a no-op in buffers eglot is not managing. To format only on
;; demand instead, remove the `add-hook' line in `init-eglot--go-mode-setup'
;; and use M-x eglot-format-buffer manually.

;; Plain `defvar' so the byte compiler doesn't warn about an assignment to
;; a free variable; eglot's own `defcustom' supplies the real default and
;; docstring when it loads (`defvar' won't clobber it).
(defvar eglot-workspace-configuration nil)
(declare-function eglot-ensure "eglot")
(declare-function eglot-format-buffer "eglot")
(declare-function eglot-managed-p "eglot")

(defun init-eglot--format-before-save ()
  "Format the buffer with eglot, but only if eglot is managing it."
  (when (eglot-managed-p)
    (eglot-format-buffer)))

(defun init-eglot--go-mode-setup ()
  "Enable gopls for Go buffers and arrange to format on save."
  (add-hook 'before-save-hook #'init-eglot--format-before-save -10 t)
  (eglot-ensure))

;; `:ensure nil' because eglot is built into Emacs since 29.
(use-package eglot
  :ensure nil
  :init
  ;; Pick the formatter up front, before any server connects: eglot reads
  ;; `eglot-workspace-configuration' each time it sends workspace/didChange
  ;; configuration, so the setting is in place before the first client
  ;; handshake. Only the gopls section is set, leaving room for other
  ;; servers to be added later.
  (when (executable-find "gofumpt")
    (setq-default eglot-workspace-configuration
                  '((:gopls . ((gofumpt . t))))))
  :hook ((go-ts-mode . init-eglot--go-mode-setup)
         ;; Also cover classic go-mode in case it ever gets installed;
         ;; adding the hook to a void variable is harmless.
         (go-mode . init-eglot--go-mode-setup)))

(provide 'init-eglot)
;;; init-eglot.el ends here

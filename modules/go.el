;;; go.el --- Go support (go-mode, gopls via eglot, gofmt) -*- lexical-binding: t; -*-

;; Go editing: `go-mode' for the major mode, `gopls' as the language
;; server through the built-in eglot client (see modules/lsp-features.el),
;; and `gofmt' for formatting via apheleia (see modules/formatter.el).
;;
;; Requires gopls and gofmt on PATH; both ship with the Go toolchain
;; (`go install golang.org/x/tools/gopls@latest').  modules/path.el imports
;; the login-shell PATH on macOS, so mise/homebrew installs are found.
;;
;; Formatting note: apheleia runs gofmt on save for go-mode buffers (and
;; go-ts-mode buffers) out of the box; the mapping is restated explicitly
;; below so Go keeps gofmt even if that default changes.  Do NOT add
;; `eglot-format-buffer' to before-save-hook here -- it would fight
;; apheleia.  LSP-provided code actions (e.g. "Organize Imports") remain
;; available manually via `M-x eglot-code-actions'.

(use-package go-mode
  :ensure t
  :mode "\\.go\\'"
  :hook (go-mode . eglot-ensure))

;; Eglot locates the workspace with project.el, and project.el does not
;; know about Go modules; without this, eglot would fall back to the
;; enclosing git repository or prompt for a root.  Tell it that the
;; nearest parent directory containing a go.mod is the project root.
;; add-hook prepends, so this runs before `project-try-vc' and the
;; module root wins over the git root.  (For Go workspaces, look for a
;; go.work file instead/also: (locate-dominating-file dir "go.work").)
(require 'project)
(defun project-find-go-module (dir)
  "Return the Go module root (nearest parent of DIR with a go.mod), if any."
  (let ((root (locate-dominating-file dir "go.mod")))
    (when root
      (cons 'go-module root))))
(cl-defmethod project-root ((project (head go-module)))
  (cdr project))
(add-hook 'project-find-functions #'project-find-go-module)

;; Pin gofmt as the on-save formatter for Go buffers (apheleia's
;; built-in default), explicitly and for the record.
(with-eval-after-load 'apheleia
  (setf (alist-get 'go-mode apheleia-mode-alist) 'gofmt))

;; eglot-workspace-configuration can be set here for gopls settings, e.g.
;;   (setq-default eglot-workspace-configuration
;;                 '((:gopls . ((staticcheck . t)))))
;; or per project in a .dir-locals.el.  Defaults are fine to start with.

(provide 'go)
;;; go.el ends here

;;; lsp-features.el --- Language Server Protocol support -*- lexical-binding: t; -*-

;; eglot (built-in client) plus dumb-jump as an xref backend fallback
;; for buffers without a language server.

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

(use-package eglot
  :ensure nil
  :custom
  (eglot-autoshutdown t)
  (eglot-sync-connect nil)
  (eglot-extend-to-xref t)
  :commands (eglot-ensure
             eglot-format-buffer))

(provide 'lsp-features)
;;; lsp-features.el ends here

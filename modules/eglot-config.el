;;; eglot-config.el --- LSP via built-in eglot -*- lexical-binding: t; -*-

;; Eglot (built into Emacs) is a Language Server Protocol client. It talks
;; to external language servers for diagnostics (via flymake), completion,
;; go-to-definition, rename, and formatting. The servers are separate
;; executables that must be installed per language (e.g. rust-analyzer,
;; gopls, python-lsp-server); without one, `eglot-ensure' in a buffer is a
;; no-op with a message. Dumb-jump (modules/goto-definition.el) stays the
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

(provide 'eglot-config)
;;; eglot-config.el ends here

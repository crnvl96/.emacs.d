;;; goto-definition.el --- Context-aware go-to-definition -*- lexical-binding: t; -*-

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

(provide 'goto-definition)
;;; goto-definition.el ends here

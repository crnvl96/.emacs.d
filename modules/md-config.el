;;; md-config.el --- Markdown support (markdown-mode) -*- lexical-binding: t; -*-

;; Markdown editing configuration.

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

(provide 'md-config)
;;; md-config.el ends here

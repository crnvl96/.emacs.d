;;; dired-config.el --- Dired customizations -*- lexical-binding: t; -*-

(use-package dired
  :ensure nil
  :bind (:map dired-mode-map
              ;; "-" goes to the parent directory (like vim), instead of "^"
              ("-" . dired-up-directory)))

(provide 'dired-config)
;;; dired-config.el ends here

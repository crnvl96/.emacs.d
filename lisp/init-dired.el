;;; init-dired.el --- Dired customizations -*- lexical-binding: t; -*-

(use-package dired
  :ensure nil
  :bind (:map dired-mode-map
              ;; "-" goes to the parent directory (like vim), instead of "^"
              ("-" . dired-up-directory)))

;; Automatically preview the file at point in a side window while
;; browsing Dired.  Available in GNU ELPA.  `dired-preview-global-mode'
;; enables it for all Dired buffers; the command is autoloaded, so
;; calling it here loads the package at startup.
(use-package dired-preview
  :init
  (dired-preview-global-mode 1))

(provide 'init-dired)
;;; init-dired.el ends here

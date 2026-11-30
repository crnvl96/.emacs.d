;;; ef-themes-config.el --- Ef themes -*- lexical-binding: t; -*-

(use-package ef-themes
  :demand t
  :bind
  (("<f5>"   . modus-themes-rotate)
   ("C-<f5>" . modus-themes-select)
   ("M-<f5>" . modus-themes-load-random))
  :config
  (ef-themes-take-over-modus-themes-mode 1)
  (setq modus-themes-mixed-fonts t)
  (setq modus-themes-italic-constructs t)
  (modus-themes-load-theme 'ef-dark))

(provide 'ef-themes-config)

;;; ef-themes-config.el ends here

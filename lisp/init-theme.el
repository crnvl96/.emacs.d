;;; init-theme.el --- Theme configuration (ef-themes) -*- lexical-binding: t; -*-

(use-package ef-themes
  :demand t
  :config
  (ef-themes-take-over-modus-themes-mode 1)
  (setq modus-themes-mixed-fonts t)
  (setq modus-themes-italic-constructs t)
  (modus-themes-load-theme 'ef-dark))

(provide 'init-theme)
;;; init-theme.el ends here

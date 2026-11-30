;;; theme.el --- Theme configuration (ef-themes) -*- lexical-binding: t; -*-

;; Loads ef-themes on top of modus-themes, configured to integrate the
;; Ef palettes with modus-themes commands and loaded at startup as
;; `ef-dark'.

(use-package ef-themes
  :demand t
  :config
  (ef-themes-take-over-modus-themes-mode 1)
  (setq modus-themes-mixed-fonts t)
  (setq modus-themes-italic-constructs t)
  (modus-themes-load-theme 'ef-dark))

(provide 'theme)
;;; theme.el ends here

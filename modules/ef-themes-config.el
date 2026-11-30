;;; ef-themes-config.el --- Ef themes -*- lexical-binding: t; -*-

;; Ef themes (Protesilaos Stavrou) are light and dark color schemes built on
;; top of modus-themes. Customisation goes through the modus-themes user
;; options. See (info "(ef-themes) Top") and (info "(modus-themes) Top").
;;
;; The themes are loaded eagerly at startup: a theme must be up before the
;; display comes up, so use-package's :demand is used here instead of lazy
;; loading. <f5> rotates themes, C-<f5> selects one, M-<f5> loads a random
;; one (both restricted to the Ef themes).
(use-package ef-themes
  :demand t
  :bind
  (("<f5>"   . modus-themes-rotate)
   ("C-<f5>" . modus-themes-select)
   ("M-<f5>" . modus-themes-load-random))
  :config
  ;; Restrict the modus-themes commands to the Ef themes (instead of also
  ;; covering modus-operandi/modus-vivendi and their derivatives).
  (ef-themes-take-over-modus-themes-mode 1)
  (setq modus-themes-mixed-fonts t)
  (setq modus-themes-italic-constructs t)
  ;; Starting theme; always easy to switch with the f5 keys above.
  (modus-themes-load-theme 'ef-frost))

(provide 'ef-themes-config)
;;; ef-themes-config.el ends here

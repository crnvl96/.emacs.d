;;; ui.el --- Visual defaults and typography -*- lexical-binding: t; -*-

(setq inhibit-startup-screen t
      ring-bell-function #'ignore)

(column-number-mode 1)

;; Typography: Berkeley Mono for code, Berkeley Mono Variable for prose.
(set-face-attribute 'default nil :family "Berkeley Mono" :height 200)
(set-face-attribute 'fixed-pitch nil :family "Berkeley Mono" :height 200)
(set-face-attribute 'variable-pitch nil :family "Berkeley Mono Variable" :height 200)

(provide 'ui)
;;; ui.el ends here

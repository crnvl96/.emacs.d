;;; ui.el --- UI defaults and typography -*- lexical-binding: t; -*-

(setq inhibit-startup-screen t
      ring-bell-function #'ignore)
(setq-default indent-tabs-mode nil)

(column-number-mode 1)
(delete-selection-mode 1)
(global-auto-revert-mode 1)
(savehist-mode 1)
(save-place-mode 1)

;; Typography: Berkeley Mono for code, Berkeley Mono Variable for prose.
(set-face-attribute 'default nil :family "Berkeley Mono" :height 160)
(set-face-attribute 'fixed-pitch nil :family "Berkeley Mono" :height 160)
(set-face-attribute 'variable-pitch nil :family "Berkeley Mono Variable" :height 160)

(provide 'ui)
;;; ui.el ends here

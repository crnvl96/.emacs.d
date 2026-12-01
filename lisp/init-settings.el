;;; init-settings.el --- Settings configuration -*- lexical-binding: t; -*-

(setq inhibit-startup-screen t
      ring-bell-function #'ignore)

(column-number-mode 1)
(recentf-mode 1)
(savehist-mode 1)
(save-place-mode 1)
(delete-selection-mode 1)
(global-auto-revert-mode 1)
(blink-cursor-mode -1)
(global-hl-line-mode 1)

;; Do not break long lines onto the next screen line; truncate them at
;; the window edge instead.  Scroll horizontally with `C-x <' / `C-x >',
;; or per buffer with `M-x toggle-truncate-lines'.
(setq-default truncate-lines t)

;; Absolute line numbers in every non-minibuffer buffer.
(setq display-line-numbers-type 'absolute)
(global-display-line-numbers-mode 1)

(setq-default indent-tabs-mode nil)

(provide 'init-settings)
;;; init-settings.el ends here

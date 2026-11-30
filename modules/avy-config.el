;;; avy-config.el --- Efficient jumps -*- lexical-binding: t; -*-

;; Avy is a navigation framework for jumping directly to any visible text
;; on the screen with minimal keystrokes. C-' jumps to the location of a
;; two-character sequence: at each press, avy overlays the visible instances
;; with unique key sequences, and typing the overlay selects the target.
(use-package avy
  :commands (avy-goto-char
             avy-goto-char-2
             avy-next)
  :init
  (global-set-key (kbd "C-'") 'avy-goto-char-2))

(provide 'avy-config)
;;; avy-config.el ends here

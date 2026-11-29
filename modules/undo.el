;;; undo.el --- Enhanced undo/redo -*- lexical-binding: t; -*-

;; undo-fu is a lightweight wrapper around Emacs' built-in undo system.
;; It fixes two issues of the default undo:
;;   1. Redo requires two steps (`undo' then `undo-only'... ).
;;   2. Accidental over-redo steps past the point you started from.
(use-package undo-fu
  :commands (undo-fu-only-undo
             undo-fu-only-redo
             undo-fu-only-redo-all
             undo-fu-disable-checkpoint)
  :init
  (global-unset-key (kbd "C-z"))
  (global-set-key (kbd "C-z") #'undo-fu-only-undo)
  (global-set-key (kbd "C-S-z") #'undo-fu-only-redo))

;; undo-fu-session saves undo history across Emacs sessions, so undo works
;; even after restarting Emacs.
(use-package undo-fu-session
  :init
  (undo-fu-session-global-mode 1))

(provide 'undo)
;;; undo.el ends here

;;; undo.el --- Undo configuration (undo-fu) -*- lexical-binding: t; -*-

;; undo-fu provides linear, command-aware undo; undo-fu-session makes the
;; undo history persist across sessions.

(use-package undo-fu
  :commands (undo-fu-only-undo
             undo-fu-only-redo
             undo-fu-only-redo-all
             undo-fu-disable-checkpoint)
  :init
  (global-unset-key (kbd "C-z"))
  (global-set-key (kbd "C-z") #'undo-fu-only-undo)
  (global-set-key (kbd "C-S-z") #'undo-fu-only-redo))

(use-package undo-fu-session
  :init
  (undo-fu-session-global-mode 1))

(provide 'undo)
;;; undo.el ends here

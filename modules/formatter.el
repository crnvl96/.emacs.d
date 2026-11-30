;;; formatter.el --- Automatic buffer formatting (apheleia) -*- lexical-binding: t; -*-

;; apheleia formats buffers on save, outside the undo history, using the
;; right formatter per mode.  Enabled in prog-mode buffers.

(use-package apheleia
  :commands (apheleia-mode
             apheleia-global-mode)
  :hook ((prog-mode . apheleia-mode)))

(provide 'formatter)
;;; formatter.el ends here

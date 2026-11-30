;;; formatting.el --- Async code formatting without cursor disruption -*- lexical-binding: t; -*-

;; Apheleia runs code formatters (Shfmt, Black, Prettier, rustfmt, gofmt,
;; stylua, ...) asynchronously from `after-save-hook' and patches the result
;; into the buffer without moving the cursor. Formatting only happens for
;; modes whose formatter executable is found; otherwise it is a no-op.
(use-package apheleia
  :commands (apheleia-mode
             apheleia-global-mode)
  :hook ((prog-mode . apheleia-mode)))

(provide 'formatting)
;;; formatting.el ends here

;;; help-config.el --- Better help buffers (helpful) -*- lexical-binding: t; -*-

;; helpful provides richer *Help* buffers than the built-in describe-*
;; commands, with source links and callable actions.

(use-package helpful
  :commands (helpful-callable
             helpful-variable
             helpful-key
             helpful-command
             helpful-at-point
             helpful-function)
  :bind
  ([remap describe-command] . helpful-command)
  ([remap describe-function] . helpful-callable)
  ([remap describe-key] . helpful-key)
  ([remap describe-symbol] . helpful-symbol)
  ([remap describe-variable] . helpful-variable)
  :init
  (setq helpful-max-buffers 7))

(provide 'help-config)
;;; help-config.el ends here

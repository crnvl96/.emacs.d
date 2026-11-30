;;; helpful-config.el --- A better help buffer -*- lexical-binding: t; -*-

;; Helpful is an alternative to the built-in Emacs help that provides much
;; more contextual information. The describe-* help commands are remapped to
;; their helpful counterparts.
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

(provide 'helpful-config)
;;; helpful-config.el ends here

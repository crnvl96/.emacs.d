;;; git.el --- Git porcelain (magit) -*- lexical-binding: t; -*-

(defvar magit-define-global-key-bindings)
(use-package magit
  :init
  (setq magit-define-global-key-bindings nil)
  :bind ("C-c g" . magit-status))

(provide 'git)
;;; git.el ends here

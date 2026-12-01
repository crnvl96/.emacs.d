;;; init-git.el --- Git porcelain (magit) -*- lexical-binding: t; -*-

;; Resolve VC operations through symlinks to the real file. Important for
;; symlinked dotfiles-style setups, where the checkout path and the
;; symlinked path differ.
(setq-default vc-follow-symlinks t)

(defvar magit-define-global-key-bindings)
(use-package magit
  :init
  (setq magit-define-global-key-bindings nil)
  :bind ("C-c g" . magit-status))

(provide 'init-git)
;;; init-git.el ends here

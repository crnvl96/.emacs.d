;;; init-orderless.el --- Orderless configuration -*- lexical-binding: t; -*-

(use-package orderless
  :init
  (setq completion-styles '(orderless basic))
  (setq completion-category-overrides '((file (styles partial-completion))))
  (setq completion-pcm-leading-wildcard t))

(provide 'init-orderless)
;;; init-orderless.el ends here

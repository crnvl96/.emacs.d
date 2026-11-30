;;; completion.el --- Completion framework (corfu, orderless) -*- lexical-binding: t; -*-

(use-package orderless
  :init
  (setq completion-styles '(orderless basic))
  (setq completion-category-overrides '((file (styles partial-completion))))
  (setq completion-pcm-leading-wildcard t))

(provide 'completion)
;;; completion.el ends here

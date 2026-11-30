;;; completion.el --- Completion framework (corfu, orderless) -*- lexical-binding: t; -*-

;; In-buffer completion via corfu + cape; orderless provides the
;; completion style used by both.  The minibuffer UI (vertico,
;; marginalia) lives in modules/minibuffer-config.el.

(use-package corfu
  :init
  (setq text-mode-ispell-word-completion nil)
  (setq read-extended-command-predicate #'command-completion-default-include-p)
  (setq tab-always-indent 'complete)
  (global-corfu-mode 1))

(use-package cape
  :init
  (add-hook 'completion-at-point-functions #'cape-file))

(use-package orderless
  :init
  (setq completion-styles '(orderless basic))
  (setq completion-category-overrides '((file (styles partial-completion))))
  (setq completion-pcm-leading-wildcard t))

(provide 'completion)
;;; completion.el ends here

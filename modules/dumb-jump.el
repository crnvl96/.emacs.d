;;; dumb-jump.el --- dumb-jump xref backend -*- lexical-binding: t; -*-

(use-package dumb-jump
  :commands dumb-jump-xref-activate
  :init
  (with-eval-after-load 'xref
    (add-hook 'xref-backend-functions #'dumb-jump-xref-activate 80))
  (setq dumb-jump-aggressive nil)
  (setq dumb-jump-max-find-time 3)
  (setq dumb-jump-selector 'completing-read)
  :config
  (when (executable-find "rg")
    (setq dumb-jump-force-searcher 'rg)
    (setq dumb-jump-prefer-searcher 'rg)))

(provide 'dumb-jump)
;;; dumb-jump.el ends here

;;; init-navigation.el --- Jump and window navigation (avy, ace-window) -*- lexical-binding: t; -*-

(declare-function avy-isearch "avy")
(use-package avy
  :bind (("C-o"   . avy-goto-char-2))
  :init
  (with-eval-after-load 'isearch
    (define-key isearch-mode-map (kbd "C-o") #'avy-isearch)))

(use-package ace-window
  :bind (("C-x o" . ace-window))
  :custom
  (aw-keys '(?a ?s ?d ?f ?g ?h ?j ?k ?l)))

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

(provide 'init-navigation)
;;; init-navigation.el ends here

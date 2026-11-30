;;; navigation.el --- Jump and window navigation (avy, ace-window) -*- lexical-binding: t; -*-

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

(provide 'navigation)
;;; navigation.el ends here

;;; navigation.el --- Jump navigation (avy) -*- lexical-binding: t; -*-

;; avy: jump to any visible character, word, or line using a two-key
;; "decision tree" instead of scrolling or eyeballing.  See the avy
;; README (https://github.com/abo-abo/avy) for the full command list;
;; the most useful ones are bound below.

;; `avy-isearch' is only known once avy is loaded; declared here so
;; byte-compiling before that does not warn.
(declare-function avy-isearch "avy")

(use-package avy
  :bind (("C-o"   . avy-goto-char-2))
  :init
  ;; Bind C-o in isearch to `avy-isearch', so the visible isearch
  ;; candidates become jump targets.  This is what `avy-setup-default'
  ;; does; hand-rolled here so it works without loading avy at startup
  ;; (`avy-isearch' is autoloaded, so isearch gets the binding even
  ;; before avy itself is ever loaded).
  (with-eval-after-load 'isearch
    (define-key isearch-mode-map (kbd "C-o") #'avy-isearch)))

(provide 'navigation)
;;; navigation.el ends here

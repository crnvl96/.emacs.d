;;; navigation.el --- Jump navigation (avy) -*- lexical-binding: t; -*-

;; avy: jump to any visible character, word, or line using a two-key
;; "decision tree" instead of scrolling or eyeballing.  See the avy
;; README (https://github.com/abo-abo/avy) for the full command list;
;; the most useful ones are bound below.

;; `avy-isearch' is only known once avy is loaded; declared here so
;; byte-compiling before that does not warn.
(declare-function avy-isearch "avy")

(use-package avy
  :bind (("C-'"   . avy-goto-char-2)
         ("M-g w" . avy-goto-word-1)
         ("M-g l" . avy-goto-line))
  :init
  ;; Bind C-' in isearch to `avy-isearch', so the visible isearch
  ;; candidates become jump targets.  This is what `avy-setup-default'
  ;; does; hand-rolled here so it works without loading avy at startup
  ;; (`avy-isearch' is autoloaded, so isearch gets the binding even
  ;; before avy itself is ever loaded).
  (with-eval-after-load 'isearch
    (define-key isearch-mode-map (kbd "C-'") #'avy-isearch)))

(provide 'navigation)
;;; navigation.el ends here

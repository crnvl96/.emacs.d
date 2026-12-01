;;; init-selection.el --- Region selection helpers -*- lexical-binding: t; -*-

;; `expand-region' grows the active region by semantic units
;; (word -> quoted string -> sexp -> enclosing pair -> defun ...).
;; Keep pressing C-= to expand; use a negative prefix (\`C-- C-=') or
;; `-' while expanding to contract again. Language-specific expansions
;; ship with the package and load automatically per major mode.

(use-package expand-region
  :bind ("C-=" . er/expand-region))

(provide 'init-selection)
;;; init-selection.el ends here

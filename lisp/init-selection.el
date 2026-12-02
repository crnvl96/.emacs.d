;;; init-selection.el --- Selection and multi-cursor editing -*- lexical-binding: t; -*-

;; `expand-region' grows the active region by semantic units
;; (word -> quoted string -> sexp -> enclosing pair -> defun ...).
;; Keep pressing C-= to expand; use a negative prefix (\`C-- C-=') or
;; `-' while expanding to contract again. Language-specific expansions
;; ship with the package and load automatically per major mode.

(use-package expand-region
  :bind ("C-=" . er/expand-region))

;; `multiple-cursors' puts a cursor wherever you've marked occurrences and
;; then types once for all of them. Typical flow: select a region (or a
;; word), press `C->' until every occurrence has a cursor, then edit.
;; `C-j' inserts a newline while active; `C-g' exits (it first disables
;; multiple-regions, then the cursors). The mark bindings sit next to
;; `C-=' on purpose: expand the region, then spray cursors over the
;; matches. With no region selected, `mc/mark-next-like-this' just adds a
;; cursor on the next line; `-word' / `-symbol' variants mark the word or
;; symbol at point first. Multiple-cursors remembers which commands are
;; safe to run for all cursors (vs once) in `mc/list-file', which
;; defaults to `var/.mc-lists.el' via `locate-user-emacs-file' — nothing
;; to configure, and it stays out of the repo.
(use-package multiple-cursors
  :bind (("C->"         . mc/mark-next-like-this)     ; cursor at next match
         ("C-<"         . mc/mark-previous-like-this) ; cursor at previous match
         ("C-c C-<"     . mc/mark-all-like-this)      ; cursor at every match in buffer
         ("C-S-c C-S-c" . mc/edit-lines)))            ; cursor on each line of region

(provide 'init-selection)
;;; init-selection.el ends here

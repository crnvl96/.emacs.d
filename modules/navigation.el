;;; navigation.el --- Jump and window navigation (avy, ace-window) -*- lexical-binding: t; -*-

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

;; ace-window: jump straight to any visible window by label, replacing
;; the `other-window' cycling that C-x o is bound to by default.  Each
;; window gets a label (a digit by default, `aw-keys') in its top-left
;; corner; press the label's character and point jumps to that window.
;; Windows are labeled top-down, left-to-right, so with a remembered
;; layout you can switch without looking.
;;
;; Unlike `other-window', this also works across frames (`aw-scope'
;; defaults to `global'; set it to `frame' to restrict to the current
;; frame).  With two windows it behaves exactly like `other-window'
;; (set `aw-dispatch-always' to t to get dispatch keys there too).
;;
;; After pressing ace-window you can switch the action midway: `x'
;; deletes the chosen window, `m' swaps it, `v'/`b' split it
;; vertically/horizontally, `o' deletes the other windows, `j' picks a
;; buffer for it, `?' lists all dispatch keys.  C-u and C-u C-u prefix
;; do the same (swap / delete).  See
;; https://github.com/abo-abo/ace-window for the full command list.
(use-package ace-window
  :bind (("C-x o" . ace-window)))

(provide 'navigation)
;;; navigation.el ends here

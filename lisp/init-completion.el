;;; init-completion.el --- In-buffer completion UI (corfu + cape) -*- lexical-binding: t; -*-

;; Minibuffer completion (vertico + orderless, in init-minibuffer.el and
;; init-orderless.el) covers completion lists in the minibuffer. This
;; module covers the OTHER half of the UI: the little popup that appears
;; AT POINT while you type in a buffer (like an IDE's autocomplete).
;;
;; corfu  — the popup itself. It is a thin UI on top of Emacs's standard
;;          `completion-at-point' (CAPF) machinery, so it works with every
;;          mode that provides a CAPF (elisp, LSP servers, dabbrev, ...).
;; cape   — extra CAPF sources: words from existing buffers, file names,
;;          and other things no mode provides on its own.

;; (use-package corfu
;;   :custom
;;   (corfu-auto t)              ; pop up automatically while typing (instead of waiting for a key)
;;   (corfu-auto-delay 0.2)      ; …after this many seconds of pause
;;   (corfu-auto-prefix 2)       ; …and this many characters typed
;;   (corfu-cycle t)             ; wrap around to the first/last candidate when cycling
;;   (corfu-preview-current nil) ; don't rewrite the buffer text while browsing candidates
;;   :init
;;   (global-corfu-mode)         ; enable the popup in all buffers
;;   :config
;;   (corfu-popupinfo-mode 1))   ; documentation box next to the popup (toggle with M-h in corfu)

;; (use-package cape
;;   :init
;;   ;; Offer words seen in this and other open buffers as candidates. This is
;;   ;; the classic "complete from open buffers" fallback and works in any mode.
;;   (add-hook 'completion-at-point-functions #'cape-dabbrev 90)
;;   ;; Offer file names (e.g. in prose, config files, comments).
;;   (add-hook 'completion-at-point-functions #'cape-file 90))

(provide 'init-completion)
;;; init-completion.el ends here

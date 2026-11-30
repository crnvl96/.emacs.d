;;; minibuffer-config.el --- Minibuffer UI (vertico + marginalia) -*- lexical-binding: t; -*-

;; Minibuffer completion UI: vertico provides the vertical candidate
;; list, marginalia annotates candidates (this used to live in
;; modules/completion.el).

(use-package vertico
  :init
  (vertico-mode 1))

(use-package marginalia
  :init
  (marginalia-mode 1))

(provide 'minibuffer-config)
;;; minibuffer-config.el ends here

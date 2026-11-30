;;; minibuffer-config.el --- Minibuffer UI (vertico + marginalia) -*- lexical-binding: t; -*-

(use-package vertico
  :init
  (vertico-mode 1))

(use-package marginalia
  :init
  (marginalia-mode 1))

(provide 'minibuffer-config)
;;; minibuffer-config.el ends here

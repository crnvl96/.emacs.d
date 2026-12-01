;;; init-minibuffer.el --- Minibuffer UI (vertico + marginalia) -*- lexical-binding: t; -*-

(use-package vertico
  :init
  (vertico-mode 1))

(use-package marginalia
  :init
  (marginalia-mode 1))

(provide 'init-minibuffer)
;;; init-minibuffer.el ends here

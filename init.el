;;; init.el --- Minimal Emacs defaults -*- lexical-binding: t; -*-

(package-initialize)
;; use-package behavior variables are set in early-init.el, before
;; use-package is loaded; `use-package-always-ensure' is gated on
;; non-interactive sessions there.
(require 'use-package)

;; Local modules live in `lisp/' and are loaded with `require'.
(add-to-list 'load-path (expand-file-name
                         "lisp"
                         (file-name-directory (or load-file-name user-init-file))))

(require 'init-settings)
(require 'init-fonts)
(require 'init-ui)
(require 'init-theme)
(require 'init-path)
(require 'init-keys)
(require 'init-orderless)
(require 'init-minibuffer)
(require 'init-finder)
(require 'init-navigation)
(require 'init-dired)
(require 'init-undo)
(require 'init-treesit)
(require 'init-git)
(require 'init-help)
(require 'init-server)
(require 'init-term)

(setq custom-file (locate-user-emacs-file "custom.el"))
(load custom-file 'noerror 'nomessage)

;;; init.el ends here

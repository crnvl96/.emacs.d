;;; init.el --- Minimal Emacs defaults -*- lexical-binding: t; -*-

(package-initialize)
(require 'use-package)
(setq use-package-always-ensure t)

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
(require 'init-completion)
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

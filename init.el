;;; init.el --- Minimal Emacs defaults -*- lexical-binding: t; -*-

(package-initialize)
(require 'use-package)
(setq use-package-always-ensure t)

;; Local modules live in `modules/' and are loaded with `require'.
(add-to-list 'load-path (expand-file-name
                         "modules"
                         (file-name-directory (or load-file-name user-init-file))))

(require 'settings)
(require 'fonts)
(require 'ui)
(require 'theme)
(require 'path)
(require 'keys)
(require 'completion)
(require 'minibuffer-config)
(require 'finder-config)
(require 'navigation)
(require 'dired-config)
(require 'undo)
(require 'init-treesit)
(require 'go-config)
(require 'git)
(require 'help-config)
(require 'server-config)
(require 'term-config)

(setq custom-file (locate-user-emacs-file "custom.el"))
(load custom-file 'noerror 'nomessage)

;;; init.el ends here

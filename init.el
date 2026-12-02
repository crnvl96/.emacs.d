;;; init.el --- Minimal Emacs defaults -*- lexical-binding: t; -*-

;; This is the entry point Emacs loads after early-init.el. It stays
;; minimal on purpose: everything interesting lives in the modules under
;; lisp/. Roughly:
;;
;;   1. activate packages (package.el) and the use-package macro engine
;;   2. teach Emacs where our lisp/ modules live (`load-path')
;;   3. load each module, one per feature area
;;   4. load Custom's saved settings, overriding module defaults where set
;;
;; early-init.el already ran at this point: state was redirected into
;; var/, and `package-enable-at-startup' was set to nil so step 1 happens
;; here, under our control, rather than automatically before init.el.

;; Step 1: activate all installed packages (adds them to `load-path' and
;; loads their autoload definitions). Required because early-init.el
;; disabled the automatic startup activation.
(package-initialize)
;; use-package ships with Emacs (since 29); it's the macro engine the
;; modules use. Its behavior variables (always-ensure etc.) were set in
;; early-init.el, before it was first loaded — `defcustom' won't clobber
;; variables that are already set, so those values win.
(require 'use-package)

;; Step 2: add lisp/ to `load-path', the list of directories Emacs searches
;; when resolving (require 'foo). Derived from `load-file-name' (the path
;; this file was loaded from) so the config works no matter where the repo
;; is checked out; `user-init-file' is the fallback for indirect loading.
(add-to-list 'load-path (expand-file-name
                         "lisp"
                         (file-name-directory (or load-file-name user-init-file))))

;; Step 3: load the modules. Each file in lisp/ ends with (provide 'init-x),
;; and `require' loads each exactly once (erroring loudly if missing).
;; Order is roughly: foundations first (settings, fonts, UI, theme), then
;; supporting features (paths, keys, completion), then the rest.
(require 'init-settings)
(require 'init-fonts)
(require 'init-ui)
(require 'init-theme)
(require 'init-path)
(require 'init-keys)
(require 'init-orderless)
(require 'init-minibuffer)
(require 'init-completion)
(require 'init-finder)
(require 'init-navigation)
(require 'init-selection)
(require 'init-project)
(require 'init-dired)
(require 'init-undo)
(require 'init-treesit)
(require 'init-git)
(require 'init-help)
(require 'init-server)
(require 'init-term)
(require 'init-markdown)

;; Step 4: `custom-file' is where Customize (M-x customize) and safe local
;; variables from .dir-locals.el write their changes. We redirect it into
;; var/ (it defaults to the init file itself, which we never want). Loaded
;; last so these saved settings override the module defaults above.
;; `noerror' = don't fail if the file doesn't exist yet; `nomessage' =
;; don't print a "Loading ..." line.
(setq custom-file (locate-user-emacs-file "custom.el"))
(load custom-file 'noerror 'nomessage)

;;; init.el ends here

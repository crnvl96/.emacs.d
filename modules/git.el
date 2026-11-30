;;; git.el --- Git porcelain (magit) -*- lexical-binding: t; -*-

;; Magit is the interface to git.  Its manual recommends the C-c g /
;; C-c f prefixes for its global bindings, but C-c f is taken by the
;; finder commands (see modules/finder-config.el), so magit's automatic
;; global bindings are disabled outright and C-c g is bound to
;; `magit-status', the usual entry point.

;; `magit-define-global-key-bindings' is only defined once magit is
;; loaded; declared here so byte-compiling before that does not warn,
;; and so the setq below creates the variable for magit's autoloads to
;; see (they are loaded during package-initialize, before magit itself).
(defvar magit-define-global-key-bindings)

(use-package magit
  ;; Set before after-init-hook runs: magit consults this when it adds
  ;; its own global bindings there.  Must be in :init (runs at startup)
  ;; rather than :custom (runs when magit is first loaded).
  :init
  (setq magit-define-global-key-bindings nil)
  :bind ("C-c g" . magit-status))

(provide 'git)
;;; git.el ends here

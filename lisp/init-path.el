;;; init-path.el --- Import environment variables from the login shell -*- lexical-binding: t; -*-

;; A GUI or daemon Emacs is usually started by launchd/systemd or the
;; desktop, not by your shell, so it starts with a minimal environment
;; and misses the PATH your shell assembles (mise shims, Homebrew,
;; cargo, ...).  This module fixes that by copying PATH (and MANPATH)
;; out of your interactive login shell into Emacs, using the
;; `exec-path-from-shell' package.
;;
;; Gating (per the package README and d12frosted's config):
;;   1. Skip entirely when an emacs-plus build already injected the
;;      shell's PATH into the GUI app at launch (`ns-emacs-plus-injected-path').
;;   2. Otherwise only import for a GUI frame (window-system is `mac',
;;      `ns', `x' or `pgtk') or a daemon (started before any frame
;;      exists) — those launch with a minimal environment.
;;   Terminal Emacs inherits the shell's environment already, so the
;;   import is skipped there (it would just add startup latency).
;; By default the package invokes the shell as `-l -i' (login +
;; interactive) and updates `process-environment', `exec-path' and
;; `eshell-path-env'.

(use-package exec-path-from-shell  ; package that reads env vars from the shell into Emacs
  ;; Skip if an emacs-plus GUI build already injected the shell PATH (d12frosted's guard).
  :if (and (not (bound-and-true-p ns-emacs-plus-injected-path))
           ;; ... otherwise import only for daemons or GUI frames, per the package README.
           (or (daemonp)
               (memq window-system '(mac ns x pgtk))))  ; mac=Emacs.app (emacs-mac), ns=Emacs.app (emacs-plus), x/pgtk=Linux
  :demand t                            ; load it eagerly during startup, never lazily
  :init                               ; run this form now, while Emacs is starting
  (exec-path-from-shell-initialize))  ; import PATH/MANPATH before later modules spawn subprocesses

(provide 'init-path)  ; register this file as feature 'init-path so (require 'init-path) works
;;; init-path.el ends here

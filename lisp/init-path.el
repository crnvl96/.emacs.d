;;; init-path.el --- Import environment variables from the login shell -*- lexical-binding: t; -*-

;; A GUI or daemon Emacs is usually started by launchd/systemd or the
;; desktop, not by your shell, so it starts with a minimal environment
;; and misses the PATH your shell assembles (mise shims, Homebrew,
;; cargo, ...).  This module fixes that by copying variables out of
;; your interactive login shell into Emacs, using the
;; `exec-path-from-shell' package.
;;
;; It runs on every startup, on every platform, with no conditionals.
;; By default the package copies PATH and MANPATH, invokes the shell
;; as an interactive login shell (`-l -i') so your shell config is
;; fully loaded, and updates not only `process-environment' (what
;; subprocesses inherit) but also `exec-path' (what `M-x' and
;; `call-process' search) and `eshell-path-env'.

(use-package exec-path-from-shell  ; the package that reads variables from the shell into Emacs
  :demand t                        ; load it eagerly during startup, never lazily
  :init                            ; run this form now, while Emacs is starting
  (exec-path-from-shell-initialize))  ; ...actually do the import, so everything loaded later sees it

(provide 'init-path)  ; register this file as feature 'init-path so (require 'init-path) works
;;; init-path.el ends here

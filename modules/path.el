;;; path.el --- Shell environment for non-login sessions -*- lexical-binding: t; -*-

;; macOS-oriented upstream, but the same problem exists on Linux desktops:
;; GUI or daemon Emacs does not inherit the login shell's environment.
(use-package exec-path-from-shell
  :if (or (display-graphic-p) (daemonp))
  :demand t
  :functions exec-path-from-shell-initialize
  :config
  (dolist (var '("TMPDIR"
                 "SSH_AUTH_SOCK" "SSH_AGENT_PID"
                 "GPG_AGENT_INFO"
                 "LANG" "LC_CTYPE"))
    (add-to-list 'exec-path-from-shell-variables var))
  (exec-path-from-shell-initialize))

(provide 'path)
;;; path.el ends here

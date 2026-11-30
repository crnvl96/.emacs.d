;;; server-config.el --- Emacs server for emacsclient -*- lexical-binding: t; -*-

;; The Emacs server lets external programs (emacsclient) connect to a single
;; running Emacs instance, opening files in the existing session instead of
;; starting a new process each time. Once it runs, e.g. "emacsclient -n
;; filename.txt" opens the file in the active session without blocking the
;; terminal.
;;
;; Typical use with coding agents (pi's ctrl+g, i.e. `app.editor.external'):
;; the external editor command should be a BLOCKING client invocation, e.g.
;;   emacsclient FILE
;; so the agent waits until editing is finished (C-x # / `server-edit') and
;; then reads the edited file back. `emacsclient -n' would return immediately
;; and the agent would see the unedited file.
;;
;; Note: when Emacs itself is running as a daemon (--daemon[=name]) the server
;; socket is already set up automatically at daemon startup; this block exists
;; for non-daemon instances (e.g. a plain `emacs' on a desktop). It never
;; interferes with a daemon: :if excludes daemon instances, and
;; `server-running-p' guards against double-starting.
(use-package server
  :ensure nil
  :if (not (daemonp))
  :preface
  (defun my-server-start ()
    "Start the Emacs server if no server process is currently active."
    (unless (server-running-p)
      (server-start)))
  :init
  ;; Start the server only after Emacs has finished initializing.
  (add-hook 'emacs-startup-hook #'my-server-start))

;; Inside Emacs, child processes (ghostel, shell/eshell, `M-x compile',
;; magit, git commit, crontab -e, ...) should use this same instance as their
;; editor: point EDITOR and VISUAL at emacsclient. `emacsclient' blocks until
;; the editing session ends (C-x # / `server-edit') and then exits, letting
;; the calling tool resume. `exec-path-from-shell' does not import
;; EDITOR/VISUAL, so this is not overwritten; the login shell keeps nvim.
;; Note the plain `emacsclient' reuses the existing frame -- no `--tty', or
;; it would open a nested terminal frame inside ghostel.
(setenv "EDITOR" "emacsclient")
(setenv "VISUAL" "emacsclient")

(provide 'server-config)
;;; server-config.el ends here

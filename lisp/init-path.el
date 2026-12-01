;;; init-path.el --- Import PATH from the login shell (macOS, Linux) -*- lexical-binding: t; -*-

;; GUI/daemon Emacs can start with a minimal environment, not the PATH
;; assembled by the shell (mise shims, Homebrew/cargo paths from the
;; interactive shell config).  This imports the variables in
;; `my/path-variables' from the user's interactive login shell and installs
;; them into `process-environment' and (for PATH) `exec-path', so Emacs and
;; its subprocesses find the same executables the shell does.
;;
;; Deliberately minimal: a cut-down exec-path-from-shell containing only
;; what this config needs.  When it runs:
;;
;; - macOS: always; launchd gives GUI/daemon Emacs a minimal environment.
;;   Shell config lives in ~/.zprofile and ~/.zshrc.
;; - GNU/Linux: only when Emacs was probably not started from a login
;;   shell, i.e. a GUI frame (started from the desktop) or daemon mode.
;;   A terminal-launched Emacs already inherits the right PATH, so the
;;   import is skipped there.  Shell config lives in ~/.profile and
;;   ~/.bashrc; note ~/.bashrc runs only for interactive shells, so a
;;   desktop-launched app misses it just like on macOS.
;;
;; Assumes a POSIX-ish shell invoked as `SHELL -l -i -c ...' (zsh, bash).

(defconst my/path-variables '("PATH" "TMPDIR" "SSH_AUTH_SOCK" "LANG" "LC_CTYPE")
  "Variables to import from the login shell.
PATH is the essential one; the rest match what this config previously
imported.  Trim it to just PATH if you only want the executable search path.")

(defconst my/path--import-p
  (or (eq system-type 'darwin)
      (and (eq system-type 'gnu/linux)
           ;; Probably launched outside a login shell, so its PATH is
           ;; whatever the desktop or systemd session provided (no mise,
           ;; no Homebrew).  Terminal Emacs and batch Emacs: skip.
           (or (daemonp) window-system)))
  "Non-nil when the login-shell import below should run.")

(when my/path--import-p
  (let* ((shell (or (getenv "SHELL")
                    (if (eq system-type 'darwin) "/bin/zsh" "/bin/bash")))
         (marker "__EMACS_PATH_IMPORT__")
         (format-string
          (concat marker "\\000"
                  (mapconcat (lambda (_) "%s\\000") my/path-variables "")
                  marker))
         (command
          (concat "printf '" format-string "' "
                  (mapconcat (lambda (v) (format "\"${%s}\"" v))
                             my/path-variables " ")))
         (raw (with-temp-buffer
                ;; Insert the command's raw output (NUL bytes included), so
                ;; parsing does not depend on where shell chatter goes.
                (let ((code (call-process shell nil t nil "-l" "-i" "-c" command)))
                  (when (zerop code)
                    (buffer-string)))))
         (start (and raw (string-match (regexp-quote marker) raw)))
         (payload-start (and start (+ start (length marker))))
         (payload-end (and payload-start
                           (string-match (regexp-quote marker) raw payload-start))))
    (cond
     ((not raw)
      (message "init-path.el: shell %s exited non-zero; environment not imported" shell))
     ((not (and payload-start payload-end))
      (message "init-path.el: could not find markers in shell output; environment not imported"))
     (t
      ;; The payload is NUL-separated values wrapped in NULs: "\0v1\0v2\0...".
      ;; Drop the leading/trailing empty strings; interior empties stay for
      ;; alignment with `my/path-variables'.
      (let ((values (cdr (butlast
                          (split-string (substring raw payload-start payload-end)
                                        "\000"))))
            (names (copy-sequence my/path-variables)))
        (while (and names values)
          (let ((name (pop names))
                (value (pop values)))
            (unless (string-empty-p value)
              (setenv name value)
              (when (string= name "PATH")
                (setq exec-path (append (split-string value path-separator t)
                                        (list exec-directory))))))))))))

(provide 'init-path)
;;; init-path.el ends here

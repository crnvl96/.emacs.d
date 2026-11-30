;;; server-config.el --- Emacs server auto-start -*- lexical-binding: t; -*-

;; Start the emacs server on startup so that emacsclient can connect.

(use-package server
  :ensure nil
  :if (not (daemonp))
  :preface
  (defun my-server-start ()
    "Start the Emacs server if no server process is currently active."
    (unless (server-running-p)
      (server-start)))
  :init
  (add-hook 'emacs-startup-hook #'my-server-start))

(provide 'server-config)
;;; server-config.el ends here

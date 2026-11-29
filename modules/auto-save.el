;;; auto-save.el --- Auto-save and crash recovery -*- lexical-binding: t; -*-

;; Auto-save protects against data loss in a crash. Use `recover-file' or
;; `recover-session' to restore unsaved changes. Note: the interval/timeout
;; values below are Emacs's own defaults, pinned explicitly.
(setq auto-save-default t
      ;; Trigger an auto-save after 300 keystrokes.
      auto-save-interval 300
      ;; Trigger an auto-save after 30 seconds of idle time.
      auto-save-timeout 30)

;; Keep recovery files out of project directories without disabling them.
(let ((recovery-dir (locate-user-emacs-file "recovery/")))
  (make-directory recovery-dir t)
  (setq backup-directory-alist (list (cons "." recovery-dir)))
  ;; Append so Emacs keeps its existing rules for remote files.
  (add-to-list 'auto-save-file-name-transforms
               (list ".*" recovery-dir 'sha256) 'append))

(provide 'auto-save)
;;; auto-save.el ends here

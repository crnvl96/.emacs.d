;;; defaults.el --- Editor behavior and file watching -*- lexical-binding: t; -*-

(setq-default indent-tabs-mode nil)

(delete-selection-mode 1)

;; Auto-revert updates buffers automatically when the underlying file
;; changes on disk.
(setq auto-revert-interval 3
      auto-revert-remote-files nil
      auto-revert-use-notify t
      auto-revert-avoid-polling nil)
(global-auto-revert-mode 1)

(provide 'defaults)
;;; defaults.el ends here

;;; buffers.el --- Safely terminating unused buffers -*- lexical-binding: t; -*-

;; buffer-terminator automatically and safely kills inactive buffers,
;; reducing the number of open buffers, active modes, timers, and processes.
;; The defaults (kill buffers unused for 30 minutes, checked every 10
;; minutes) suit most users; see `buffer-terminator-rules-alist' to decide
;; which buffers to keep or kill.
(use-package buffer-terminator
  :demand t            ; global mode: eager load (this config does not
                       ; eager-load package autoloads)
  :config
  ;; Enable/disable verbose mode to log buffer cleanup events
  (setq buffer-terminator-verbose nil)

  ;; Inactivity timeout (in seconds) after which buffers are considered
  ;; inactive (default is 30 minutes):
  (setq buffer-terminator-inactivity-timeout (* 30 60)) ; 30 minutes

  ;; How frequently the cleanup process runs (default is every 10 minutes):
  (setq buffer-terminator-interval (* 10 60))           ; 10 minutes

  (buffer-terminator-mode 1))

(provide 'buffers)
;;; buffers.el ends here

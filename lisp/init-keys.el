;;; init-keys.el --- Key configuration -*- lexical-binding: t; -*-

(when (eq system-type 'darwin)
  (defvar mac-command-modifier)
  (setq mac-command-modifier 'control))

(defun scroll-up-half-screen ()
  "Scroll up (toward the end of the buffer) by half the window height."
  (interactive)
  (scroll-up-command (/ (window-body-height) 2)))

(defun scroll-down-half-screen ()
  "Scroll down (toward the beginning of the buffer) by half the window height."
  (interactive)
  (scroll-down-command (/ (window-body-height) 2)))

(global-set-key (kbd "C-v") #'scroll-up-half-screen)
(global-set-key (kbd "M-v") #'scroll-down-half-screen)

(defun kill-line-or-whole-line (&optional arg)
  "Kill to end of line, or the whole line when point is at end of line.
When point is not at the end of the line, behave exactly like
`kill-line'.  When it is, act as if point were at the beginning of
the line and call `kill-line' there.  Any prefix argument ARG is
passed through to `kill-line'."
  (interactive "P")
  (when (eolp)
    (beginning-of-line))
  (kill-line arg))
(global-set-key (kbd "C-k") #'kill-line-or-whole-line)

(use-package which-key
  :ensure nil
  :custom
  (which-key-idle-delay 0.5)
  :config
  (which-key-mode 1))

(provide 'init-keys)
;;; init-keys.el ends here

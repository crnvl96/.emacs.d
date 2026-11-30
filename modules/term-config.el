;;; term-config.el --- Terminal emulator integration (ghostel) -*- lexical-binding: t; -*-

;; ghostel terminal emulator: key bindings, kill-ring integration, and the
;; ghostel-project integration for project-scoped terminals.

(use-package ghostel
  :commands (ghostel
             ghostel-status-indicator-mode)
  :bind
  (("C-x m" . ghostel)
   :map ghostel-semi-char-mode-map
   ("C-s" . consult-line)
   ("M-p" . (lambda () (interactive) (ghostel-send-key "p" "ctrl")))
   ("M-n" . (lambda () (interactive) (ghostel-send-key "n" "ctrl"))))
  :hook (after-init . ghostel-status-indicator-mode)
  :config
  ;; C-k: send C-k to the terminal and save the killed text into the kill-ring
  (defun my/ghostel-send-C-k-and-kill ()
    "Send `C-k' to ghostel and save the killed text into the kill-ring."
    (interactive)
    (kill-ring-save (point) (line-end-position))
    (ghostel-send-key "k" "ctrl"))
  (define-key ghostel-semi-char-mode-map (kbd "C-k") #'my/ghostel-send-C-k-and-kill)
  (add-to-list 'ghostel-eval-cmds '("find-file-other-window" find-file-other-window))
  (add-to-list 'ghostel-eval-cmds '("dired-other-window" dired-other-window))
  (add-to-list 'ghostel-eval-cmds '("magit-status-setup-buffer" magit-status-setup-buffer)))

(use-package ghostel-project
  :ensure nil
  :commands (ghostel-project
             ghostel-project-list-buffers)
  :bind (:map project-prefix-map
              ("m" . ghostel-project)
              ("M" . ghostel-project-list-buffers))
  :init
  (with-eval-after-load 'project
    (when (boundp 'project-kill-buffer-conditions)
      (add-to-list 'project-kill-buffer-conditions '(derived-mode . ghostel-mode)))))

(provide 'term-config)
;;; term-config.el ends here

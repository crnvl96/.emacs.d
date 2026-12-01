;;; term-config.el --- Terminal emulator integration (ghostel) -*- lexical-binding: t; -*-

(use-package ghostel
  :ensure t
  :demand t
  :hook (after-init . ghostel-status-indicator-mode)
  :config
  (defun my/ghostel-send-C-k-and-kill ()
    "Send `C-k' to ghostel and save the killed text into the kill-ring."
    (interactive)
    (kill-ring-save (point) (line-end-position))
    (ghostel-send-key "k" "ctrl"))
  (define-key ghostel-semi-char-mode-map (kbd "C-k") #'my/ghostel-send-C-k-and-kill)
  (add-to-list 'ghostel-eval-cmds '("magit-status-setup-buffer" magit-status-setup-buffer)))

;; The extensions ship inside the `ghostel' package; there is no separate
;; `ghostel-eshell' etc. on MELPA.  They need `:ensure nil' because
;; `use-package-always-ensure' is set.
(use-package ghostel-eshell
  :ensure nil
  :hook (eshell-load . ghostel-eshell-visual-command-mode))

(use-package ghostel-compile
  :ensure nil
  :hook (after-init . ghostel-compile-global-mode))

(use-package ghostel-shell-command
  :ensure nil
  :hook (after-init . ghostel-shell-command-global-mode))

(use-package ghostel-comint
  :ensure nil
  :hook (after-init . ghostel-comint-global-mode))

(use-package ghostel-project
  :ensure nil
  :after ghostel
  :bind (:map project-prefix-map
         ("M" . ghostel-project-list-buffers))
  :config
  (add-to-list 'project-switch-commands '(ghostel-project "Ghostel") t)
  (add-to-list 'project-switch-commands '(ghostel-project-list-buffers "Ghostel buffers") t)
  (add-to-list 'project-kill-buffer-conditions '(derived-mode . ghostel-mode)))

(use-package ghostel-org
  :ensure nil
  :after (ghostel org))

(use-package consult-ghostel
  :ensure t
  ;; No :after: consult loads lazily in finder-config, so deferring this
  ;; form behind both features would delay it past `after-init-hook' and
  ;; `consult-ghostel-mode' would never activate.
  :hook (after-init . consult-ghostel-mode)
  :bind (("C-x m" . consult-ghostel)
         :map project-prefix-map
         ("m" . consult-ghostel-project)
         :map ghostel-semi-char-mode-map
         ("C-c h" . consult-ghostel-history)))

(provide 'term-config)
;;; term-config.el ends here

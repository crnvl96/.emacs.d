;;; org-config.el --- Org mode configuration -*- lexical-binding: t; -*-

;; Org mode appearance and behavior, plus org-appear for emphasis markers.

(use-package org
  :ensure nil
  :commands (org-mode org-version)
  :mode (("\\.org\\'" . org-mode))
  :init
  (setq org-hide-leading-stars t)
  (setq org-startup-indented t)
  (setq org-adapt-indentation nil)
  (setq org-edit-src-content-indentation 0)
  (setq org-startup-truncated t))

(use-package org-appear
  :commands org-appear-mode
  :hook (org-mode . org-appear-mode))

(provide 'org-config)
;;; org-config.el ends here

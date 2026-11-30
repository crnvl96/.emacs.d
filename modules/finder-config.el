;;; finder-config.el --- Search and navigation commands (consult) -*- lexical-binding: t; -*-

;; consult-backed search/navigation commands, replacing a bunch of ad hoc
;; finders with a single consistent interface.

(use-package consult
  :bind (("C-c f h" . consult-history)
         ("C-c f i" . consult-info)
         ([remap Info-search] . consult-info)
         ("C-c f b" . consult-buffer)
         ("C-c f G" . consult-goto-line)
         ("C-c f f" . consult-fd)
         ("C-c f g" . consult-ripgrep)
         ("C-c f l" . consult-line))
  :init
  (advice-add #'register-preview :override #'consult-register-window)
  (setq register-preview-delay 0.5)
  (setq xref-show-xrefs-function #'consult-xref
        xref-show-definitions-function #'consult-xref)
  :config
  (consult-customize
   consult-theme :preview-key '(:debounce 0.2 any)
   consult-ripgrep consult-git-grep consult-grep consult-man
   consult-bookmark consult-recent-file consult-xref
   consult-source-bookmark consult-source-file-register
   consult-source-recent-file consult-source-project-recent-file
   :preview-key '(:debounce 0.4 any))
  (setq consult-narrow-key "<"))

(provide 'finder-config)
;;; finder-config.el ends here

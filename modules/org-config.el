;;; org-config.el --- org-mode configuration -*- lexical-binding: t; -*-

;; Org mode is a major mode for organizing notes, planning, task management
;; and authoring documents using plain text with a simple and expressive
;; markup syntax. It supports hierarchical outlines, TODO lists, scheduling,
;; deadlines, time tracking, and exporting to multiple formats including
;; HTML, LaTeX, PDF, and Markdown.

;; Org itself is built into Emacs; use the built-in instead of downloading a
;; replacement from the archives.
(use-package org
  :ensure nil
  :commands (org-mode org-version)
  :mode (("\\.org\\'" . org-mode))
  :init
  (setq org-hide-leading-stars t)
  (setq org-startup-indented t)
  (setq org-adapt-indentation nil)
  (setq org-edit-src-content-indentation 0)
  ;; (setq org-fontify-done-headline t)
  ;; (setq org-fontify-todo-headline t)
  ;; (setq org-fontify-whole-heading-line t)
  ;; (setq org-fontify-quote-and-verse-blocks t)
  (setq org-startup-truncated t))

;; org-appear temporarily reveals normally hidden elements (emphasis markers,
;; links, entities) when the cursor enters them, and hides them again when
;; the cursor leaves.
(use-package org-appear
  :commands org-appear-mode
  :hook (org-mode . org-appear-mode))

(provide 'org-config)
;;; org-config.el ends here

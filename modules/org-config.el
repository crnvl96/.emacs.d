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

;; Scratch org buffer that exports itself to the clipboard as Markdown.
;; `my/org-scratch' opens a fresh *org-scratch* buffer (not visiting a
;; file; safe to kill without prompting).  C-x # inside it exports the
;; buffer to Markdown, pushes it onto the kill ring (and the clipboard on
;; GUI frames / with a terminal clipboard helper), and closes the buffer.
;; C-x k closes without exporting. Both bindings are buffer-local only.
(declare-function org-export-string-as "ox" (string backend &optional body-only ext-plist))
(defun my/org-scratch-export-and-quit ()
  "Export the scratch org buffer as Markdown, then close it.
The Markdown goes onto the kill ring; with `select-enable-clipboard'
(the default) it also lands on the system clipboard."
  (interactive)
  (require 'ox-md)
  (let ((markdown (org-export-string-as (buffer-string) 'md t '(:with-toc nil))))
    (kill-new markdown)
    (message "Org buffer copied as Markdown (%d chars)" (length markdown)))
  (set-buffer-modified-p nil)      ; killing without a "modified buffer" prompt
  (kill-buffer (current-buffer)))

(defun my/org-scratch-discard ()
  "Close the scratch buffer without copying anything."
  (interactive)
  (set-buffer-modified-p nil)
  (kill-buffer (current-buffer)))

(defun my/org-scratch ()
  "Open a new scratch org buffer.
C-x # exports it to Markdown and closes it; C-x k closes it, discarding."
  (interactive)
  (let ((buf (generate-new-buffer "*org-scratch*")))
    (switch-to-buffer buf)
    (org-mode)
    (local-set-key (kbd "C-x #") #'my/org-scratch-export-and-quit)
    (local-set-key (kbd "C-x k") #'my/org-scratch-discard)))

(provide 'org-config)
;;; org-config.el ends here

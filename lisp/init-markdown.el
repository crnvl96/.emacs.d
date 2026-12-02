;;; init-markdown.el --- Markdown editing -*- lexical-binding: t; -*-

;; Markdown major mode comes from the `markdown-mode' ELPA package and
;; autoloads itself for .md/.markdown/... files.  `gfm-mode' derives
;; from `markdown-mode', so hooking `markdown-mode-hook' covers both.

(use-package markdown-mode
  ;; Soft-wrap long lines for prose: wrap at word boundaries at the
  ;; window edge without inserting newlines into the buffer.  Sets
  ;; `truncate-lines' nil and `word-wrap' t buffer-locally, overriding
  ;; the global `truncate-lines' default for these buffers only.
  ;; (Hard line breaking stays off globally; see init-settings.el.)
  :hook (markdown-mode . visual-line-mode))

(provide 'init-markdown)
;;; init-markdown.el ends here

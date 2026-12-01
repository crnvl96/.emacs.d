;;; init-term.el --- Terminal emulator integration (ghostel) -*- lexical-binding: t; -*-

(use-package ghostel
  :ensure t
  :demand t
  :hook (after-init . ghostel-status-indicator-mode)
  :config
  ;; Absolute line numbers are meaningless in a terminal grid (every row
  ;; gets numbered) and shift the cell layout right by the number gutter.
  ;; Only live `ghostel-mode' buffers opt out; finished compile buffers
  ;; (`compilation-mode') keep theirs.  hl-line needs no such hook —
  ;; ghostel itself suppresses it in these buffers.
  (defun my/ghostel-disable-line-numbers ()
    "Disable `display-line-numbers-mode' in the current ghostel buffer."
    (display-line-numbers-mode -1))
  (add-hook 'ghostel-mode-hook #'my/ghostel-disable-line-numbers)

  ;; C-k, renderer-aware analog of `kill-line-or-whole-line': ghostel owns
  ;; the buffer contents, so text is pushed to the kill-ring (via `kill-new',
  ;; without activating the region, which would switch input mode) and the
  ;; matching strokes go to the terminal instead of deleting buffer text.
  ;; At end of line, clear the whole input line: C-a C-k is `beginning-of-line'
  ;; + `kill-line' in both readline (bash) and zle (zsh, emacs keymap), so it
  ;; behaves the same across shells.  No trailing newline is pushed, so
  ;; yanking back can never execute a shell command by accident.
  (defun my/ghostel-kill-line-or-whole-line ()
    "Kill to end of line, or the whole line at end of line, in ghostel.
Copies the text to the kill-ring and sends the matching control keys
to the terminal; nothing is deleted from the buffer itself.
Not at end of line: copy point to end of line, send C-k.
At end of line: copy the whole line, send C-a C-k (clear the input line)."
    (interactive)
    (if (eolp)
        (let ((beg (line-beginning-position))
              (end (line-end-position)))
          (unless (= beg end)
            (kill-new (buffer-substring-no-properties beg end)))
          (ghostel-send-key "a" "ctrl")
          (ghostel-send-key "k" "ctrl"))
      (kill-new (buffer-substring-no-properties (point) (line-end-position)))
      (ghostel-send-key "k" "ctrl")))
  (define-key ghostel-semi-char-mode-map (kbd "C-k") #'my/ghostel-kill-line-or-whole-line)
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
  ;; No :after: consult loads lazily in init-finder, so deferring this
  ;; form behind both features would delay it past `after-init-hook' and
  ;; `consult-ghostel-mode' would never activate.
  :hook (after-init . consult-ghostel-mode)
  :bind (("C-x m" . consult-ghostel)
         :map project-prefix-map
         ("m" . consult-ghostel-project)
         :map ghostel-semi-char-mode-map
         ("C-c h" . consult-ghostel-history)))

(provide 'init-term)
;;; init-term.el ends here

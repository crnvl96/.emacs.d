;;; init-keys.el --- Key configuration -*- lexical-binding: t; -*-

(when (eq system-type 'darwin)
  (defvar mac-command-modifier)
  (setq mac-command-modifier 'control))

(defun scroll-up-half-screen ()
  "Scroll up (toward the end of the buffer) by half the window height.
Re-center point afterwards.  Near the end of the buffer the scroll
itself is a no-op (it signals `end-of-buffer'); still recenter so point
stays centered -- Emacs can show blank lines past the end of the buffer."
  (interactive)
  (condition-case nil
      (scroll-up-command (/ (window-body-height) 2))
    (end-of-buffer nil))
  (recenter))

(defun scroll-down-half-screen ()
  "Scroll down (toward the beginning of the buffer) by half the window height.
Re-center point afterwards.  Near the beginning of the buffer the scroll
itself is a no-op (it signals `beginning-of-buffer'); still recenter so
point is positioned as close to the middle as possible."
  (interactive)
  (condition-case nil
      (scroll-down-command (/ (window-body-height) 2))
    (beginning-of-buffer nil))
  (recenter))

(global-set-key (kbd "C-v") #'scroll-up-half-screen)
(global-set-key (kbd "M-v") #'scroll-down-half-screen)

;; Unshifted jumps. The stock bindings for these all need Shift on a
;; US layout (M-{ / M-} / M-< / M->), so add homerow/arrow alternatives.
;; Stock bindings stay in place; modes with their own M-p/M-n or
;; M-up/M-down (Info, comint, org-mode, ...) keep theirs via mode maps.
;;
;;   M-p / M-n          prev/next paragraph    (cf. built-in C-<up> / C-<down>)
;;   M-<up> / M-<down>  top/bottom of buffer   (cf. built-in C-<home> / C-<end>)
;; `mac-command-modifier' is `control' here, so C-<up>/C-<down> is ⌘↑/⌘↓.
(global-set-key (kbd "M-p") #'backward-paragraph)
(global-set-key (kbd "M-n") #'forward-paragraph)
(global-set-key (kbd "M-<up>") #'beginning-of-buffer)
(global-set-key (kbd "M-<down>") #'end-of-buffer)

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

;; mwim "Move Where I Mean": C-a / C-e cycle between indentation, code,
;; and absolute line boundaries instead of always jumping to column 0 / EOL.
;; Remapping the built-in commands means every mode picking up the default
;; bindings (including isearch) gets the smarter behavior.
(use-package mwim
  :ensure t
  :bind (([remap move-beginning-of-line] . mwim-beginning-of-line-or-code)
         ([remap move-end-of-line] . mwim-end-of-line-or-code)))

;; unfill: inverse of fill-paragraph. `unfill-toggle' joins a wrapped
;; paragraph into one line, and pressing it again re-wraps it. Bound to M-Q;
;; M-q remains the stock fill-paragraph.
(use-package unfill
  :ensure t
  :bind ("M-Q" . unfill-toggle))

(use-package which-key
  :ensure nil
  :custom
  (which-key-idle-delay 0.5)
  :config
  (which-key-mode 1))

(provide 'init-keys)
;;; init-keys.el ends here

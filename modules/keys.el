;;; keys.el --- Key configuration -*- lexical-binding: t; -*-

;; On macOS (GUI), make the Command key behave exactly like Control, so
;; pressing e.g. Cmd-x sends C-x, Cmd-c sends C-c and Cmd-f sends C-f —
;; whatever Control does.  No keys are remapped one by one; the NS port
;; checks `mac-command-modifier' when it reads a key event and reports
;; the chosen modifier instead of the Command key's usual one.  The
;; physical Control key keeps its meaning, so both Cmd and Control act
;; as Control.
;;
;; macOS-only; on other systems this is a no-op.  Only affects the GUI
;; build: in a terminal Emacs the terminal sees Cmd before Emacs does
;; (use the terminal's own key mappings there instead).

(when (eq system-type 'darwin)
  ;; `mac-command-modifier' is only defined in the macOS builds (an
  ;; alias of `ns-command-modifier' in the NS port).  Declared here so
  ;; byte-compiling on other systems does not warn about a free
  ;; variable.
  (defvar mac-command-modifier)
  (setq mac-command-modifier 'control))

;; Vim-style paragraph motions on Cmd-] and Cmd-[.  Since the Command
;; key is translated to Control (see above), Cmd-[ arrives as C-[ and
;; Cmd-] as C-], and the bindings below cover both Command and Control.
;; C-] normally runs `abort-recursive-edit' and C-[ runs `ESC-prefix';
;; both are shadowed here.  In a terminal build C-[ is indistinguishable
;; from ESC, so these bindings are only installed in macOS GUI sessions.
(when (and (eq system-type 'darwin) (display-graphic-p))
  (global-set-key (kbd "C-]") #'forward-paragraph)
  (global-set-key (kbd "C-[") #'backward-paragraph))

;; C-v and M-v: scroll half a screen instead of a full screen.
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

;; C-k: normally kill to end of line.  When point is at the end of the
;; line, instead behave as if point were at the beginning of the line,
;; killing the whole line's contents.  Respects `kill-whole-line' and
;; passes any prefix argument on to `kill-line'.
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

;; which-key: pop up the possible key completions after a prefix key.
(use-package which-key
  :ensure nil
  :custom
  (which-key-idle-delay 0.5)
  :config
  (which-key-mode 1)
  (which-key-add-key-based-replacements "C-c l" "eglot"))

(provide 'keys)
;;; keys.el ends here

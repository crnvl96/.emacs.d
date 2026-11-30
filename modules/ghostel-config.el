;;; ghostel-config.el --- Terminal emulator -*- lexical-binding: t; -*-

;; Ghostel is a terminal emulator powered by libghostty-vt (the VT engine
;; behind the Ghostty terminal): synchronized output, true color, Kitty
;; keyboard/graphics protocols, hyperlinks, OSC progress reports, and shell
;; integration (directory tracking, prompt navigation) out of the box for
;; bash, zsh, fish, and nushell.
;;
;; On first interactive use, Ghostel offers to download a prebuilt native
;; module (no toolchain required).
;;
;; M-x ghostel, or C-x m. C-x m takes over the compose-mail binding, matching
;; the upstream recommended setup.
(use-package ghostel
  :commands (ghostel
             ghostel-status-indicator-mode)
  :bind
  (("C-x m" . ghostel)
   :map ghostel-semi-char-mode-map
   ;; Incremental search through scrollback (consult is installed):
   ("C-s" . consult-line)
   ;; eshell-style history navigation: M-p / M-n send C-p / C-n
   ("M-p" . (lambda () (interactive) (ghostel-send-key "p" "ctrl")))
   ("M-n" . (lambda () (interactive) (ghostel-send-key "n" "ctrl"))))
  :hook (after-init . ghostel-status-indicator-mode)
  :config
  ;; C-u: send ^U to the terminal (readline's `unix-line-discard': kill from
  ;; point back to the start of the line) instead of Emacs' `universal-argument',
  ;; matching a normal terminal.  Drop it from the pass-through exceptions;
  ;; setopt runs the defcustom's :set function, which rebuilds the keymap.
  (setopt ghostel-keymap-exceptions (remove "C-u" ghostel-keymap-exceptions))
  ;; C-k: send C-k to the terminal and save the killed text into the kill-ring
  (defun my/ghostel-send-C-k-and-kill ()
    "Send `C-k' to ghostel and save the killed text into the kill-ring."
    (interactive)
    (kill-ring-save (point) (line-end-position))
    (ghostel-send-key "k" "ctrl"))
  (define-key ghostel-semi-char-mode-map (kbd "C-k") #'my/ghostel-send-C-k-and-kill)
  ;; Whitelist Emacs functions callable from the shell (via `ghostel_cmd'):
  ;;   e()   { ghostel_cmd find-file-other-window "$@"; }    # open file in Emacs
  ;;   dow() { ghostel_cmd dired-other-window "$@"; }        # dired
  ;;   gst() { ghostel_cmd magit-status-setup-buffer "$(pwd)"; }  # magit
  (add-to-list 'ghostel-eval-cmds '("find-file-other-window" find-file-other-window))
  (add-to-list 'ghostel-eval-cmds '("dired-other-window" dired-other-window))
  (add-to-list 'ghostel-eval-cmds '("magit-status-setup-buffer" magit-status-setup-buffer)))

;; ghostel-project ships with the ghostel package: open project terminals
;; via the project prefix map (`C-x p m') and list them (`C-x p M').
;; :ensure nil because ghostel-project is not a separate ELPA package.
(use-package ghostel-project
  :ensure nil
  :commands (ghostel-project
             ghostel-project-list-buffers)
  :bind (:map project-prefix-map
              ("m" . ghostel-project)
              ("M" . ghostel-project-list-buffers))
  ;; `project-kill-buffers' should kill the project's terminals too. The
  ;; variable only exists once project.el is loaded; adjust it then, keeping
  ;; ghostel-project itself lazy. (Emacs >= 28's project switching uses
  ;; transient for its command list, so the old `project-switch-commands'
  ;; knob from the Ghostel README no longer exists.)
  :init
  (with-eval-after-load 'project
    (when (boundp 'project-kill-buffer-conditions)
      (add-to-list 'project-kill-buffer-conditions '(derived-mode . ghostel-mode)))))

(provide 'ghostel-config)
;;; ghostel-config.el ends here

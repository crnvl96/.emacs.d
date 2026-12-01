;;; init-ui.el --- UI configuration -*- lexical-binding: t; -*-

(use-package pulsar
  :ensure t
  :hook ((next-error-hook . pulsar-pulse-line)
          (minibuffer-setup-hook . pulsar-pulse-line))
  :bind
  ( :map global-map
    ("C-x l" . pulsar-pulse-line)
    ("C-x L" . pulsar-highlight-permanently-dwim))
  :init
  (pulsar-global-mode 1)
  :config
  (setq pulsar-delay 0.055)
  (setq pulsar-iterations 5)
  (setq pulsar-face 'pulsar-green)
  (setq pulsar-region-face 'pulsar-yellow)
  (setq pulsar-highlight-face 'pulsar-magenta))

(use-package spacious-padding
  :ensure t
  :if (not noninteractive)  ; interactive sessions only, like dfrosted's `env-interactive-p`
  :config
  (setq spacious-padding-widths
        '( :internal-border-width 14
           :header-line-width 4
           :mode-line-width 6
           :tab-width 4
           :right-divider-width 14
           :scroll-bar-width 8))
  (spacious-padding-mode 1))

;; Vertical window divider between side-by-side windows. The 18px default
;; is what dfrosted sets; spacious-padding (interactive sessions) then
;; forces the frame parameter to its own :right-divider-width (14px).
(setq window-divider-default-right-width 18
      window-divider-default-places 'right-only)
(window-divider-mode 1)

;; colorful-mode: paint color literals (#rrggbb, rgb(), hsl(), color names,
;; ...) in buffers with their actual colors — handy in configs and CSS.
(use-package colorful-mode
  :ensure t
  :init
  (global-colorful-mode 1))

;; minions: collapse all minor-mode lighters in the mode line into a single
;; menu (a small icon/word), keeping the mode line readable.
(use-package minions
  :ensure t
  :init
  (minions-mode 1))

;; fancy-compilation: restyle compilation buffers (M-x compile, grep, etc.)
;; with highlighted output, clickable file/line references and cleaner look.
;; Only affects compilation buffers, not normal editing.
(use-package fancy-compilation
  :ensure t
  :init
  (fancy-compilation-mode 1))

;; indent-bars: faint vertical guide lines at each indentation level in
;; code buffers, with the current depth highlighted. Tree-sitter aware
;; (uses the parser instead of guessing from whitespace) where available;
;; --no-descend-string keeps bars out of string literals.
(use-package indent-bars
  :ensure t
  :hook (prog-mode . indent-bars-mode)
  :init
  (setq indent-bars-treesit-support t
        indent-bars-no-descend-string t
        indent-bars-width-frac 0.15
        indent-bars-pad-frac 0.2
        indent-bars-color '(highlight :face-bg t :blend 0.25)
        indent-bars-highlight-current-depth '(:blend 0.4)))

;; --- Display/interaction polish ------------------------------------------
;; Never pop OS-native dialogs or file choosers; use the minibuffer instead,
;; so the UI stays keyboard-driven and portable.
(setq use-file-dialog nil
      use-dialog-box nil)
;; Only draw the cursor in the focused window.
(setq cursor-in-non-selected-windows nil)
;; Resize frames/windows by pixels instead of whole character cells —
;; looks smoother and plays nicer with window managers.
(setq window-resize-pixelwise t
      frame-resize-pixelwise t)
;; Let ephemeral buffers (*Help*, *Completions*, …) shrink to fit their
;; content instead of taking a full window.
(temp-buffer-resize-mode 1)
(setq temp-buffer-max-height 8)

(provide 'init-ui)
;;; init-ui.el ends here

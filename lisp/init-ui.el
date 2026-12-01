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
  :init
  (spacious-padding-mode 1)
  :config
  (setq spacious-padding-subtle-frame-lines
      '( :mode-line-active spacious-padding-line-active
         :mode-line-inactive spacious-padding-line-inactive
         :header-line-active spacious-padding-line-active
         :header-line-inactive spacious-padding-line-inactive))
  (setq spacious-padding-widths
        '( :internal-border-width 15
           :header-line-width 4
           :mode-line-width 6
           :custom-button-width 3
           :tab-width 4
           :right-divider-width 30
           :scroll-bar-width 8
           :fringe-width 8)))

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

(provide 'init-ui)
;;; init-ui.el ends here

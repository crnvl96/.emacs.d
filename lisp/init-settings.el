;;; init-settings.el --- Editor and session defaults -*- lexical-binding: t; -*-

;; General-purpose, non-package defaults. UI/frame visuals live in
;; init-ui.el; keybindings in init-keys.el.

;; --- Startup -----------------------------------------------------------
;; No startup screen / echo-area notice; *scratch* starts empty.
(setq inhibit-startup-screen t
      inhibit-startup-message t
      inhibit-startup-echo-area-message t
      initial-scratch-message nil
      ring-bell-function #'ignore)   ; no beeps; errors show in the echo area
;; Don't load any site-wide `default.el' a machine might ship; our config
;; is self-contained.
(setq inhibit-default-init t)

(column-number-mode 1)
(recentf-mode 1)
(savehist-mode 1)
(save-place-mode 1)
(delete-selection-mode 1)
(global-auto-revert-mode 1)
(blink-cursor-mode -1)
(global-hl-line-mode 1)

;; --- Search ------------------------------------------------------------
;; Match accents/diacritics loosely: `cafe' matches "café".
(setq search-default-mode #'char-fold-to-regexp
      replace-char-fold t)

;; --- Files and buffers -------------------------------------------------
;; Asking whether to visit a nonexistent file is almost never what you want.
(setq confirm-nonexistent-file-or-buffer nil)
;; Every saved file ends with a newline (POSIX text files).
(setq-default require-final-newline t)
;; std: sentences end with one space, not two (affects M-a/M-e, fill-paragraph).
(setq-default sentence-end-double-space nil)
;; TAB reindents instead of inserting a tab character when point is inside
;; indentation.
(setq-default tab-always-indent t)
;; Uniquify buffer names for duplicate file names: "init.el<conf>" instead
;; of "init.el<2>"; refresh names when buffers are killed; leave *buffers* alone.
(require 'uniquify)
(setq uniquify-buffer-name-style 'reverse
      uniquify-separator " • "
      uniquify-after-kill-buffer-flag t
      uniquify-ignore-buffers-re "^\\*")

;; --- Coding systems ---------------------------------------------------
;; Pin everything to UTF-8 regardless of the environment locale.
(prefer-coding-system 'utf-8)
(set-default-coding-systems 'utf-8)
(set-terminal-coding-system 'utf-8)
(set-keyboard-coding-system 'utf-8)
(set-language-environment 'utf-8)

;; --- "y"/"n" instead of "yes"/"no" ------------------------------------
(fset #'yes-or-no-p #'y-or-n-p)

;; --- Scrolling ----------------------------------------------------------
;; Vertical scrolloff: keep at least this many screen lines between point
;; and the top/bottom window edge, scrolling the window instead of letting
;; point get stranded at the edge.  Pairs with the C-v / M-v commands in
;; init-keys.el, which recenter point after scrolling.
;; `maximum-scroll-margin' caps `scroll-margin' at a fraction of the window
;; height (default 0.25); raise it so the margin also applies on short
;; windows and can grow up to half the window if ever raised further.
(setq scroll-margin 8
      maximum-scroll-margin 0.5)

;; --- Editing helpers ---------------------------------------------------
;; Auto-insert matching brackets/quotes. `electric-indent-mode' is already
;; enabled by default since Emacs 24.4; we just make sure both are on.
(electric-pair-mode 1)
(electric-indent-mode 1)

;; Do not break long lines onto the next screen line; truncate them at
;; the window edge instead.  Scroll horizontally with `C-x <' / `C-x >',
;; or per buffer with `M-x toggle-truncate-lines'.  Markdown buffers are
;; the exception: they soft-wrap via `visual-line-mode' (see
;; lisp/init-markdown.el), which overrides this buffer-locally.
(setq-default truncate-lines t)
;; Auto Fill mode (hard line breaks inserted while typing past
;; `fill-column') stays off -- that is Emacs' built-in default, made
;; explicit here.  Wrapping in prose is done visually (visual-line-mode);
;; the buffer text is never rewritten with newlines behind our back.
(setq-default auto-fill-function nil)

;; Absolute line numbers in every non-minibuffer buffer.
(setq display-line-numbers-type 'absolute)
(global-display-line-numbers-mode 1)

(setq-default indent-tabs-mode nil)

(provide 'init-settings)
;;; init-settings.el ends here

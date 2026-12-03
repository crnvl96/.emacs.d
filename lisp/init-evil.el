;;; init-evil.el --- Evil (Vim emulation) -*- lexical-binding: t; -*-

;; Evil gives Emacs Vim's modal editing: a normal state for navigation
;; and commands, insert state for typing, and so on. This module loads
;; evil itself plus `evil-collection', which provides Evil-style
;; bindings for the modes evil does not cover itself (dired, help,
;; magit, term, ...). Undo goes through `undo-fu' (see init-undo.el) so
;; `u' / `C-r' in normal state drive the same engine as the rest of the
;; config, instead of evil's fallbacks.
;;
;; Everything in `:init' below is set BEFORE evil loads — evil reads
;; these variables at load time (that is also why they cannot use
;; `:custom'). The two `evil-want-*' settings marked "evil-collection"
;; are the required handshake: keep evil's integration glue, but turn
;; off its own keybinding layer, which evil-collection replaces.

(use-package evil
  :init
  ;; --- evil-collection handshake (must be set before evil loads) -----
  ;; Keep `evil-integration' (evil's state handling for built-in modes),
  ;; but don't load `evil-keybindings', evil's stock bindings for those
  ;; modes — evil-collection defines better ones.
  (setq evil-want-integration t
        evil-want-keybinding nil)
  ;; Which undo engine evil drives from normal state. `undo-fu' is
  ;; installed by init-undo.el; evil calls its commands via autoloads,
  ;; so no explicit `require' is needed here.
  (setq evil-undo-system 'undo-fu)
  ;; --- Sensible defaults ----------------------------------------------
  ;; Splits open below/to the right, matching both Vim's :split/:vsplit
  ;; and the "new windows appear where there is fresh space" intuition.
  (setq evil-split-window-below t
        evil-vsplit-window-right t)
  ;; j/k move by visual (screen) line when `visual-line-mode' is on, so
  ;; soft-wrapped prose (markdown buffers) navigates naturally.
  (setq evil-respect-visual-line-mode t)
  ;; Use evil's own search module instead of isearch: `/' highlights all
  ;; matches at once (Vim's hlsearch) and is incremental out of the box.
  (setq evil-search-module 'evil-search)
  ;; TAB in `:' completes Emacs command names too, not only evil ex
  ;; commands (the default, `in-turn', only falls back to them).
  (setq evil-ex-complete-emacs-commands t)
  ;; Y yanks to end of line, consistent with D and C. (Vim's `Y' = yy
  ;; is widely considered a historical mistake; most modern configs
  ;; make Y behave like y$.)
  (setq evil-want-Y-yank-to-eol t)
  ;; Vim-style Ctrl bindings in normal/motion state. `C-u' scrolls up
  ;; instead of acting as the universal-argument prefix (prefix args in
  ;; normal state are typed directly, e.g. 5dd; C-u still works as the
  ;; prefix in insert state). `C-i' walks forward through the jumplist
  ;; like Vim's Ctrl-I; this is evil's default, set explicitly for
  ;; symmetry and because the two are usually paired. Note: in a
  ;; terminal C-i and TAB are the same byte, so TAB jumps too there.
  (setq evil-want-C-u-scroll t
        evil-want-C-i-jump t)
  ;; Unbind the C-z "toggle emacs state" escape hatch so C-z reaches the
  ;; global binding from init-undo.el (undo-fu) everywhere, instead of
  ;; being shadowed by evil in normal/insert state. Empty string = no
  ;; key: evil then binds nothing.
  (setq evil-toggle-key "")
  :config
  ;; Turn evil-mode on: modal editing in every buffer.
  (evil-mode 1))

;; evil-collection: vim-style bindings for the modes evil doesn't cover.
;; Must load after evil. The set of modes it configures is controlled by
;; `evil-collection-mode-list'; the defaults cover the modes we use, so
;; nothing is customized here. The minibuffer is deliberately left out
;; (`evil-collection-setup-minibuffer' defaults to nil): vertico works
;; best with plain Emacs bindings there. The `evil-collection-want-*'
;; toggles all default to t, which is what we want.
(use-package evil-collection
  :after evil
  :config
  ;; Register the bindings for all configured modes.
  (evil-collection-init))

(provide 'init-evil)
;;; init-evil.el ends here

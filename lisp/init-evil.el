;;; init-evil.el --- Evil (Vim emulation) -*- lexical-binding: t; -*-

;; Evil gives Emacs Vim's modal editing: a normal state for navigation
;; and commands, insert state for typing, and so on. This is the vanilla
;; package plus one integration: route undo through `undo-fu' (see
;; init-undo.el) so `u' / `C-r' in normal state drive the same undo
;; engine as the rest of the config, instead of evil's fallbacks.
;;
;; Deliberately not here: evil-collection (extra keybindings for many
;; built-in and third-party modes) and friends. Vanilla only.

(use-package evil
  :init
  ;; Which undo engine evil drives from normal state. Must be set
  ;; BEFORE evil loads, which is what `:init' is for. `undo-fu' is
  ;; installed by init-undo.el; evil calls its commands via autoloads,
  ;; so no explicit `require' is needed here.
  (setq evil-undo-system 'undo-fu)
  :config
  ;; Turn evil-mode on: modal editing in every buffer.
  (evil-mode 1))

(provide 'init-evil)
;;; init-evil.el ends here

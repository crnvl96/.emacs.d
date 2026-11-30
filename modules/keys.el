;;; keys.el --- which-key popup and key-chord translations -*- lexical-binding: t; -*-

;; which-key pops up a summary of the keys available after a prefix
;; (e.g. C-c) once you pause for `which-key-idle-delay' seconds, so
;; prefixes are discoverable without memorizing every binding.
(use-package which-key
  :ensure nil
  :custom
  (which-key-idle-delay 0.5)
  :config
  (which-key-mode 1)
  (which-key-add-key-based-replacements "C-c l" "eglot"))

;; key-chord triggers a command when two keys are typed in quick
;; succession. These chords all stand in for C-x so mode-local C-x
;; bindings keep working.
(use-package key-chord
  :config
  (key-chord-mode 1)
  (dolist (chord '("jk" "kl" "sd" "df"))
    ;; Register globally so key-chord-input-method detects the chord, then
    ;; translate the chord event to a real C-x so mode-local C-x bindings work.
    (key-chord-define-global chord 'Control-X-prefix)
    (key-chord-define key-translation-map chord (kbd "C-x"))))

(provide 'keys)
;;; keys.el ends here

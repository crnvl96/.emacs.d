;;; init-devil.el --- Devil mode (modifier-free editing) -*- lexical-binding: t; -*-

;; Devil intercepts the comma key and translates comma-led key sequences
;; into ordinary Emacs key sequences, e.g. `, x , f' invokes `C-x C-f'
;; (find-file). See https://susam.github.io/devil/
;;
;; Typing literal commas while Devil is on:
;;   `, ,'    inserts a single comma
;;   `, SPC'  inserts a comma followed by a space
;;   `, RET'  inserts a comma followed by a newline
;; `C-,' toggles Devil off and on for the occasional comma-heavy session.

(use-package devil
  :config
  (global-devil-mode 1)
  ;; Global toggle, as suggested by the Devil documentation.
  (global-set-key (kbd "C-,") #'global-devil-mode))

(provide 'init-devil)
;;; init-devil.el ends here

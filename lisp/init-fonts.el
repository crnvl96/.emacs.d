;;; init-fonts.el --- Fonts configuration -*- lexical-binding: t; -*-

(let ((height (cond ((eq system-type 'darwin) 160)
                    ((eq system-type 'gnu/linux) 200)
                    (t 200))))
  (set-face-attribute 'default nil :family "Berkeley Mono" :height height)
  (set-face-attribute 'fixed-pitch nil :family "Berkeley Mono" :height height)
  (set-face-attribute 'variable-pitch nil :family "Berkeley Mono Variable" :height height))

(provide 'init-fonts)
;;; init-fonts.el ends here

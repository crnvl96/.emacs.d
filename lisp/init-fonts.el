;;; init-fonts.el --- Fonts configuration -*- lexical-binding: t; -*-

(defconst my/font-heights '((darwin . 160)     ; macOS
                            (gnu/linux . 200))  ; Linux
  "Font height per `system-type'.
Edit these values to change the font size; re-apply with `M-: (my/apply-fonts)'.")

(defun my/font-height ()
  "Return the configured font height for the current system."
  (or (alist-get system-type my/font-heights) 200))

(defun my/apply-fonts ()
  "Apply the configured font family and height to all faces."
  (interactive)
  (let ((height (my/font-height)))
    (set-face-attribute 'default nil :family "Berkeley Mono" :height height)
    (set-face-attribute 'fixed-pitch nil :family "Berkeley Mono" :height height)
    (set-face-attribute 'variable-pitch nil :family "Berkeley Mono Variable" :height height)))

(my/apply-fonts)

;; fontaine: named font presets on top of the faces configured above.
;; `M-x fontaine-set-preset' (or C-c F) switches between them live;
;; presets only change font-related face attributes, so cycling is cheap.
;; Small/large derive from the same base height as `my/font-heights'.
(use-package fontaine
  :ensure t
  :custom
  (fontaine-presets
   `((regular :default-family "Berkeley Mono"
              :default-height ,(my/font-height)
              :fixed-pitch-family "Berkeley Mono"
              :variable-pitch-family "Berkeley Mono Variable")
     (small   :default-family "Berkeley Mono"
              :default-height ,(- (my/font-height) 30)
              :fixed-pitch-family "Berkeley Mono"
              :variable-pitch-family "Berkeley Mono Variable")
     (large   :default-family "Berkeley Mono"
              :default-height ,(+ (my/font-height) 40)
              :fixed-pitch-family "Berkeley Mono"
              :variable-pitch-family "Berkeley Mono Variable")))
  :bind ("C-c F" . fontaine-set-preset))

(provide 'init-fonts)
;;; init-fonts.el ends here

;;; early-init.el --- Settings before the first frame -*- lexical-binding: t; -*-

;; Hide the toolbar and scroll bars before the first GUI frame is drawn.
(when (fboundp 'tool-bar-mode)
  (tool-bar-mode -1))
(when (fboundp 'scroll-bar-mode)
  (scroll-bar-mode -1))

;; Size new frames to 160x60 using Berkeley Mono 16pt before frame creation.
(setq default-frame-alist
      (append '((width . 160)
                (height . 60)
                (font . "Berkeley Mono-16"))
              default-frame-alist))

;;; early-init.el ends here

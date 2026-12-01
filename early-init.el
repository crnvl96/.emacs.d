;;; early-init.el --- Settings before the first frame -*- lexical-binding: t; -*-

;; Redirect all Emacs-generated state (packages, native-comp cache, history,
;; auto-saves, Custom output) into `var/' so the repo root only holds
;; hand-edited files. This must happen before anything derives paths from
;; `user-emacs-directory'. The variables below are frozen at dump time and
;; therefore need explicit re-pointing; everything else resolves lazily.
(let ((old-user-emacs-directory user-emacs-directory))
  (setq user-emacs-directory (expand-file-name "var/" old-user-emacs-directory))
  (setq package-user-dir (expand-file-name "elpa/" user-emacs-directory)
        package-quickstart-file (expand-file-name "package-quickstart.el" user-emacs-directory)
        auto-save-list-file-prefix (expand-file-name "auto-save-list/.saves-" user-emacs-directory)
        abbrev-file-name (expand-file-name "abbrev_defs" user-emacs-directory))
  ;; Keep the dumped system native-comp cache dirs; redirect only the user one.
  (setq native-comp-eln-load-path
        (cons (expand-file-name "eln-cache/" user-emacs-directory)
              (let (system-dirs)
                (dolist (dir native-comp-eln-load-path (nreverse system-dirs))
                  (unless (string-prefix-p (expand-file-name old-user-emacs-directory)
                                           (expand-file-name dir))
                    (push dir system-dirs))))))
  (make-directory user-emacs-directory t))

(setq
 ;; No ~ backups; git covers the dotfiles repo
 make-backup-files nil
 use-package-expand-minimally t
 use-package-minimum-reported-time (if init-file-debug 0 0.1)
 use-package-verbose init-file-debug
 use-package-always-ensure (not noninteractive)
 ;; Let the init.el file handle this
 package-enable-at-startup nil  
 package-quickstart-file (expand-file-name "package-quickstart.el" user-emacs-directory)
 package-archives '(("melpa"        . "https://melpa.org/packages/")
                    ("gnu"          . "https://elpa.gnu.org/packages/")
                    ("nongnu"       . "https://elpa.nongnu.org/nongnu/")
                    ("melpa-stable" . "https://stable.melpa.org/packages/"))
 package-archive-priorities '(("gnu"    . 99)
                              ("nongnu" . 80)
                              ("melpa"  . 70)
                              ("melpa-stable" . 50)))

;; Frame appearance: less clutter, and an internal border that makes the
;; frame read as a single surface. Applied via `default-frame-alist' so the
;; initial frame respects them too.
(add-to-list 'default-frame-alist '(tool-bar-lines . 0))
(add-to-list 'default-frame-alist '(menu-bar-lines . 0))
(add-to-list 'default-frame-alist '(undecorated . nil))
(add-to-list 'default-frame-alist '(vertical-scroll-bars . nil))
(add-to-list 'default-frame-alist '(horizontal-scroll-bars . nil))
(add-to-list 'default-frame-alist '(internal-border-width . 18))
(add-to-list 'default-frame-alist '(child-frame-border-width . 2))
;; `undecorated-round' is only meaningful on macOS (rounded window corners).
(when (eq system-type 'darwin)
  (add-to-list 'default-frame-alist '(undecorated-round . t)))

(when (fboundp 'tool-bar-mode)
  (tool-bar-mode -1))
(when (fboundp 'scroll-bar-mode)
  (scroll-bar-mode -1))
;;; early-init.el ends here

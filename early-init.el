;;; early-init.el --- Settings before the first frame -*- lexical-binding: t; -*-

;; Emacs loads this file at a very specific moment: after the command line
;; is parsed, but BEFORE the package system is started and BEFORE the first
;; (GUI) frame is drawn. That makes it the right place for anything that
;; must be true before Emacs draws or activates packages: redirecting where
;; state files live, tuning package.el, and controlling frame appearance.
;;
;; Everything else lives in init.el, which is loaded right after this file.

;; --- Keep Emacs-generated state out of the repo root -----------------
;; `user-emacs-directory' is Emacs's root for per-user state (packages,
;; history, caches). By default it's ~/.emacs.d; we point it at var/ so the
;; repo root only holds files we actually hand-edit (and var/ is gitignored).
;;
;; A handful of variables are "frozen at dump time" — their values were
;; captured when this Emacs binary was built and would keep pointing at the
;; old directory forever — so they must be re-pointed explicitly. This was
;; verified by probing defaults with `user-emacs-directory' temporarily
;; redirected: `package-gnupghome-dir' is derived from `package-user-dir' at
;; dump time, so re-pointing only `package-user-dir' is not enough. Note
;; `native-comp-eln-load-path' is handled separately below.
;; Everything else (e.g. `recentf-save-file') resolves lazily from
;; `user-emacs-directory' and follows the redirect.
(let ((old-user-emacs-directory user-emacs-directory))
  (setq user-emacs-directory (expand-file-name "var/" old-user-emacs-directory))
  ;; Re-point the frozen variables into var/.
  (setq package-user-dir (expand-file-name "elpa/" user-emacs-directory)           ; where packages are installed
        package-gnupghome-dir (expand-file-name "elpa/gnupg" user-emacs-directory)  ; signature keyring; frozen at dump time (derived from package-user-dir), so it needs its own pin
        package-quickstart-file (expand-file-name "package-quickstart.el" user-emacs-directory)  ; precomputed package autoloads
        auto-save-list-file-prefix (expand-file-name "auto-save-list/.saves-" user-emacs-directory)
        abbrev-file-name (expand-file-name "abbrev_defs" user-emacs-directory))
  ;; Native compilation stores its cache in `native-comp-eln-load-path'.
  ;; Replace only the user-writable entry, and keep the dumped system dirs
  ;; (they point at Emacs's own precompiled .eln files, which we can't
  ;; relocate). The dolist collects those system dirs (in reverse, hence the
  ;; nreverse) and conses our new user cache on the front.
  (setq native-comp-eln-load-path
        (cons (expand-file-name "eln-cache/" user-emacs-directory)
              (let (system-dirs)
                (dolist (dir native-comp-eln-load-path (nreverse system-dirs))
                  (unless (string-prefix-p (expand-file-name old-user-emacs-directory)
                                           (expand-file-name dir))
                    (push dir system-dirs))))))
  ;; Create var/ on a fresh clone so later code can assume it exists.
  (make-directory user-emacs-directory t))

(setq
 ;; No foo~ backups next to edited files; git already covers history for
 ;; this repo.
 make-backup-files nil

 ;; use-package (the macro engine our lisp/ modules are written in):
 ;; make macro expansion as small as possible; the trade-off is that
 ;; load-error reporting and slow-eval warnings get quieter (see the
 ;; variable's docstring). Fine for a config that works.
 use-package-expand-minimally t
 ;; During interactive startup, report a require/use-package form only if it
 ;; took more than this many seconds; with --debug-init, report everything
 ;; (0) so startup is fully traced.
 use-package-minimum-reported-time (if init-file-debug 0 0.1)
 use-package-verbose init-file-debug   ; noisier loading reports, but only with --debug-init
 ;; Treat every (use-package foo) as if it had :ensure t, i.e. install foo
 ;; automatically if missing. Skipped in batch (noninteractive) runs, where
 ;; we don't want scripts to unexpectedly hit the network.
 use-package-always-ensure (not noninteractive)

 ;; Emacs would otherwise activate packages before init.el runs, which
 ;; defeats the early-init step. We let init.el call `package-initialize'
 ;; itself, at a time we control.
 package-enable-at-startup nil
 ;; Keep the quickstart file inside var/ as well (it's derived from the
 ;; redirected package-user-dir anyway, but be explicit).
 package-quickstart-file (expand-file-name "package-quickstart.el" user-emacs-directory)
 ;; Which package archives to fetch from. MELPA carries most community
 ;; packages; GNU and NonGNU ELPA are curated/official.
 package-archives '(("melpa"        . "https://melpa.org/packages/")
                    ("gnu"          . "https://elpa.gnu.org/packages/")
                    ("nongnu"       . "https://elpa.nongnu.org/nongnu/")
                    ("melpa-stable" . "https://stable.melpa.org/packages/"))
 ;; When the same package exists in several archives, prefer the official
 ;; ones (higher number = higher priority) over MELPA's bleeding edge.
 package-archive-priorities '(("gnu"    . 99)
                              ("nongnu" . 80)
                              ("melpa"  . 70)
                              ("melpa-stable" . 50)))

;; Frame appearance, set via `default-frame-alist' so the INITIAL frame
;; respects them too (many UI modes only affect frames created later).
;; The alist maps frame parameters to values; `add-to-list' prepends only
;; if the key isn't there yet.
(add-to-list 'default-frame-alist '(tool-bar-lines . 0))      ; no toolbar row of icons
(add-to-list 'default-frame-alist '(menu-bar-lines . 0))      ; no menu bar
(add-to-list 'default-frame-alist '(undecorated . nil))       ; keep normal window decorations
(add-to-list 'default-frame-alist '(vertical-scroll-bars . nil))
(add-to-list 'default-frame-alist '(horizontal-scroll-bars . nil))
(add-to-list 'default-frame-alist '(internal-border-width . 18))  ; padding between frame edge and text
(add-to-list 'default-frame-alist '(child-frame-border-width . 2))  ; border on popup/child frames (e.g. posframe)
;; `undecorated-round' is only meaningful on macOS builds (rounded window
;; corners); elsewhere it's ignored, so only set it there.
(when (eq system-type 'darwin)
  (add-to-list 'default-frame-alist '(undecorated-round . t)))

;; Belt and braces: the frame alist keeps bars off new frames; the global
;; modes turn the features off everywhere (some code/frames consult the
;; modes rather than the alist). `fboundp' guards against builds without
;; these commands (e.g. terminal-only builds).
(when (fboundp 'tool-bar-mode)
  (tool-bar-mode -1))
(when (fboundp 'scroll-bar-mode)
  (scroll-bar-mode -1))
;;; early-init.el ends here

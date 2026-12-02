;;; init-finder.el --- Search and navigation commands (consult) -*- lexical-binding: t; -*-

;; Consult (by Daniel Mendler, minad) is a "completing-read" front end:
;; it doesn't ship its own UI, but instead reuses whatever completion
;; framework is in play (Vertico + Orderless in this config, see
;; init-minibuffer.el and init-orderless.el) and turns mundane prompts
;; ("which buffer?", "which line?") into searchable, previewable jumps.
;;
;; Everything is bound under the `C-c f` prefix ("find").  Two groups:
;;
;;   Jump-in-place                  Search/find
;;   ------------------------       --------------------------
;;   C-c f h  consult-history       C-c f f  consult-fd
;;   C-c f i  consult-info          C-c f g  consult-ripgrep
;;   C-c f b  consult-buffer        C-c f l  consult-line
;;   C-c f G  consult-goto-line
;;
;; Note: `consult-fd' and `consult-ripgrep' shell out to the external
;; `fd' and `rg' binaries, so they only work when those are installed
;; and on `exec-path' — which is exactly what init-path.el arranges for
;; GUI/daemon Emacs.  The preview feature (see below) is Consult's
;; party piece: moving point across candidates shows the target (buffer,
;; file, line, theme...) in another window before you commit.

(use-package consult
  :bind (("C-c f h" . consult-history)      ; at a minibuffer prompt, insert from that prompt's history — a completing-read take on `M-p'
         ("C-c f i" . consult-info)         ; full-text search through Info manuals (pick one or several), with preview on each hit
         ([remap Info-search] . consult-info)  ; Info-search is bound to `s' in Info-mode; this remap makes `s' do consult-info's completing-read full-text search instead
         ("C-c f b" . consult-buffer)       ; unified picker: open buffers + recent files + bookmarks + file-register locations (the `consult-source-*' groups below further narrow it); falls back to `C-x b' replacement
         ("C-c f G" . consult-goto-line)    ; jump to a line number in the current buffer, with a line preview
         ("C-c f f" . consult-fd)           ; find *files* by name in the project/cwd using fd (fast, respects .gitignore)
         ("C-c f g" . consult-ripgrep)      ; find *text* in files using ripgrep (fast, respects .gitignore); `C-u' prompts for the directories to search, `C-u C-u' picks among known projects
         ("C-c f l" . consult-line))        ; jump to a line matching a regexp *within the current buffer* — a filterable stand-in for isearch
  :init
  ;; When Emacs needs to show the "register preview" window (e.g. `C-x r i'
  ;; inserting a register, `C-x r j' jumping to one), replace the built-in
  ;; `register-preview' outright with Consult's window-based version: it
  ;; lists all registers with their contents and lets you pick from it.
  ;; `:override' means the built-in function is never called at all.
  (advice-add #'register-preview :override #'consult-register-window)
  ;; Route xref through Consult so that any xref-backed navigation
  ;; (eglot, dumb-jump, xref-etags, ...) presents candidates in the
  ;; completion UI with preview, instead of the plain *xref* buffer.
  ;; `xref-show-xrefs-function' is used when several locations match;
  ;; `xref-show-definitions-function' covers the "jump to definition"
  ;; (`xref-find-definitions') case specifically.
  (setq xref-show-xrefs-function #'consult-xref
        xref-show-definitions-function #'consult-xref)
  :config
  ;; `consult-customize' sets per-command or per-*source* options; unlike
  ;; defcustom it works on the named commands/sources directly.  Here we
  ;; tune which key triggers the live preview, which defaults to `any'
  ;; (preview immediately on every candidate change — great for cheap
  ;; buffers, bad for subprocess-backed greps and file previews).
  ;; `(:debounce 0.4 any)' means: wait 0.4s of typing/movement inactivity,
  ;; then preview on any key — smooth UI without hammering fd/rg/files.
  (consult-customize
   consult-theme :preview-key '(:debounce 0.2 any)  ; each candidate change re-loads the theme, so debounce (0.2s vs 0.4s below) to keep it smooth
   consult-ripgrep consult-git-grep consult-grep consult-man
   consult-bookmark consult-recent-file consult-xref
   ;; These are not commands but the *sources* that `consult-buffer' merges
   ;; into its candidate list (bookmarks, files saved in registers, recent
   ;; files, recent files of the current project) — they need their preview
   ;; keys set the same way so the delayed preview applies there too.
   consult-source-bookmark consult-source-file-register
   consult-source-recent-file consult-source-project-recent-file
   :preview-key '(:debounce 0.4 any))
  ;; Set the prefix key used to *narrow* a multi-source completion (like
  ;; `consult-buffer') down to a single source — press it mid-session, then
  ;; a source key (`C-h' lists them).  "<" and "C-+" are the two keys the
  ;; Consult docs recommend; the default is nil, i.e. no narrow key.
  (setq consult-narrow-key "<"))

(provide 'init-finder)
;;; init-finder.el ends here

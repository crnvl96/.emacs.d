;;; init-eglot.el --- LSP client (eglot) for Go, Rust and TypeScript -*- lexical-binding: t; -*-

;; eglot ships with Emacs (since 29) and drives external language servers.
;; It is already mapped to the relevant major modes in
;; `eglot-server-programs':
;;
;;   Go         -> gopls                    (go-ts-mode / go-mode)
;;   Rust       -> rust-analyzer            (rust-ts-mode / rust-mode)
;;   JS/TS/JSX  -> typescript-language-server (js-mode / js-ts-mode,
;;                                             typescript-ts-mode / typescript-mode,
;;                                             tsx-ts-mode)
;;
;; Formatting is done by the servers (textDocument/formatting) and applied
;; on save via a buffer-local `before-save-hook' (depth -10, so eglot's
;; willSave notification sees the formatted text).  It is a no-op in
;; buffers eglot is not managing.  To format only on demand instead, drop
;; the `add-hook' line in the mode setup functions and use M-x
;; eglot-format-buffer manually.
;;
;; Go: gopls formats either with gofmt or gofumpt, picked via its
;; `gofumpt' workspace setting:
;;   * gofumpt executable on PATH -> gofumpt (a stricter superset of gofmt)
;;   * otherwise                  -> gofmt (gopls default)
;; Caveat: gopls vendors gofumpt internally (`go version -m "$(which gopls)"'
;; lists mvdan.cc/gofumpt), so the binary is not strictly required; the
;; `executable-find' guard exists because this config wants "gofumpt if
;; present, else gofmt".  Drop the guard to always use gofumpt.
;;
;; Rust: rust-analyzer formats with rustfmt (ships with the toolchain, so
;; nothing to configure).  Its on-save check command is `cargo check' by
;; default; when the cargo-clippy subcommand is installed we point
;; `rust-analyzer.check.command' at clippy instead.  This uses the
;; `check.command' key inside the `:rust-analyzer' workspace section
;; (equivalent to the `check.command' rust-analyzer setting); it is sent
;; in workspace/didChangeConfiguration, which rust-analyzer applies to
;; subsequent checks.  The rust-analyzer manual recommends
;; :initializationOptions for settings needed before the first request
;; (see https://rust-analyzer.github.io/book/other_editors.html); the
;; workspace setting is sufficient for the check command and keeps all
;; server configuration in one place.  Remove that branch to keep the
;; default `cargo check'.
;;
;; TypeScript/JavaScript: ported from nvim-lspconfig's ts_ls.lua
;; (https://github.com/neovim/nvim-lspconfig/blob/master/lsp/ts_ls.lua):
;;   * The server binary is resolved like there: a project-local install
;;     at node_modules/.bin/typescript-language-server wins over PATH.
;;     eglot's built-in entry only looks at PATH, so this is overridden
;;     below (first match in `eglot-server-programs' wins).
;;   * Project root: JS lockfiles (package-lock.json, yarn.lock,
;;     pnpm-lock.yaml, bun.lock, bun.lockb) are registered globally as
;;     `project-vc-extra-root-markers', so eglot roots the project at the
;;     lockfile even without .git.  They are read from the variable's
;;     global value / dir-locals, not buffer-local bindings, so this has
;;     to be set globally.  Markers nest: a lockfile in a subdirectory
;;     makes that subdirectory its own project, mirroring nvim's root_dir
;;     with equal priority over .git.
;;   * Deno projects are left alone: if deno.json/deno.jsonc/deno.lock
;;     is found at or above the project root, eglot is not started for
;;     the buffer (nvim does the same).
;;   * The server is NOT installed by this config.  Install it with
;;       npm install -g typescript-language-server typescript
;;     (nvim notes typescript itself must stay < 7 for now), or per
;;     project with npm i -D typescript-language-server.  When no binary
;;     is resolvable, eglot is not started and a short message says why.
;;   * Client identification (hostInfo) needs no configuration: eglot
;;     already sends its own clientInfo, unlike nvim-lspconfig which
;;     hardcodes 'neovim'.
;;   * eglot does not implement nvim's LspTypescriptSourceAction /
;;     goToSourceDefinition extras; equivalent functionality lives in text
;;     code actions (M-x eglot-code-actions) and
;;     eglot-code-action-organize-imports.

;; Bare `defvar' (no initial value) so the byte compiler knows the symbols
;; are special, without pre-empting eglot's own `defcustom' -- giving
;; `eglot-server-programs' a value here would ERASE the built-in server
;; database when eglot loads later.
(defvar eglot-workspace-configuration)
(defvar eglot-server-programs)
(declare-function eglot-ensure "eglot")
(declare-function eglot-format-buffer "eglot")
(declare-function eglot-managed-p "eglot")
(declare-function project-root "project" (project))

;; JS/TS project markers, mirroring nvim-lspconfig's ts_ls `root_dir'.
(defconst init-eglot--ts-lockfiles
  '("package-lock.json" "yarn.lock" "pnpm-lock.yaml" "bun.lockb" "bun.lock")
  "Lockfiles that mark a JavaScript/TypeScript project root.")

;; project-vc reads `project-vc-extra-root-markers' from the global value
;; (or dir-locals), never from a buffer-local binding, so the lockfile
;; markers must be added globally.  `defvar' first so the value sticks even
;; if project.el loads later (defcustom won't clobber it).
(defvar project-vc-extra-root-markers (copy-sequence init-eglot--ts-lockfiles))

(defconst init-eglot--deno-markers
  '("deno.json" "deno.jsonc" "deno.lock")
  "Files that mark a Deno project, where ts_ls does not apply.")

(defun init-eglot--format-before-save ()
  "Format the buffer with eglot, but only if eglot is managing it."
  (when (eglot-managed-p)
    (eglot-format-buffer)))

(defun init-eglot--mode-setup ()
  "Enable eglot for the current buffer and format on save."
  (add-hook 'before-save-hook #'init-eglot--format-before-save -10 t)
  (eglot-ensure))

(defun init-eglot--find-upwards (file-names &optional start)
  "Search upward from START (default `default-directory') for FILE-NAMES.
FILE-NAMES may be a single file name or a list of them; a match on any of
them stops the search.  Return the absolute path of the first match, or
nil at the filesystem root."
  (let ((names (if (listp file-names) file-names (list file-names)))
        (dir (file-name-as-directory (expand-file-name (or start default-directory)))))
    (catch 'found
      (while t
        (dolist (name names)
          (let ((candidate (expand-file-name name dir)))
            (when (file-exists-p candidate)
              (throw 'found candidate))))
        (let ((parent (file-name-directory (directory-file-name dir))))
          (if (and parent (not (string= parent dir)))
              (setq dir (file-name-as-directory parent))
            (throw 'found nil)))))))

(defun init-eglot--deno-project-p ()
  "Return non-nil if this buffer belongs to a Deno project.
True when a Deno marker exists at or above the buffer's directory,
unless a JavaScript/TypeScript project root sits even higher up.
Mirrors the root-selection logic of nvim-lspconfig's ts_ls."
  (let ((deno-root (init-eglot--find-upwards init-eglot--deno-markers)))
    (when deno-root
      (let ((js-root (init-eglot--find-upwards
                      (append init-eglot--ts-lockfiles '(".git")))))
        (or (not js-root)
            (>= (length (directory-file-name (file-name-directory deno-root)))
                (length (directory-file-name (file-name-directory js-root)))))))))

(defun init-eglot--ts-ls-contact (&optional _interactive project)
  "Return the typescript-language-server contact for eglot.
Prefer a project-local <root>/node_modules/.bin/typescript-language-server
(resolved upward from the project root, which find the hoisted binary in
npm/yarn/pnpm/bun workspaces too), falling back to PATH.  Used as the
first `eglot-server-programs' entry for the JS/TS modes."
  (let* ((root (or (and project (ignore-errors (project-root project)))
                   default-directory))
         (local (init-eglot--find-upwards
                 "node_modules/.bin/typescript-language-server" root)))
    (if (and local (file-executable-p local))
        (list local "--stdio")
      (list "typescript-language-server" "--stdio"))))

(defun init-eglot--ts-ls-available-p ()
  "Return non-nil when a usable typescript-language-server can be found."
  (let ((local (init-eglot--find-upwards
                "node_modules/.bin/typescript-language-server")))
    (or (and local (file-executable-p local))
        (and (executable-find "typescript-language-server") t))))

(defun init-eglot--ts-mode-setup ()
  "Enable eglot for TS/JS buffers, mirroring nvim-lspconfig's ts_ls setup.
Does nothing in Deno projects or when no server binary is resolvable."
  (cond
   ((init-eglot--deno-project-p)
    (message "init-eglot: Deno project detected; not starting typescript-language-server"))
   ((not (init-eglot--ts-ls-available-p))
    (message (concat "init-eglot: typescript-language-server not found; "
                     "skipping eglot (install it with: "
                     "npm install -g typescript-language-server typescript)")))
   (t
    (init-eglot--mode-setup))))

;; Build `eglot-workspace-configuration' once, before any server connects:
;; eglot sends it as workspace/didChangeConfiguration on initialization.
;; Sections for absent tools are omitted entirely, leaving that server's
;; defaults in place.
(let ((config nil))
  ;; gopls: gofumpt when present, else gofmt (default).
  (when (executable-find "gofumpt")
    (push '(:gopls . ((gofumpt . t))) config))
  ;; rust-analyzer: prefer clippy when the clippy cargo subcommand exists.
  (when (executable-find "cargo-clippy")
    (push '(:rust-analyzer . ((check . ((command . "clippy"))))) config))
  (when config
    (setq-default eglot-workspace-configuration config)))

;; `:ensure nil' because eglot is built into Emacs since 29.
(use-package eglot
  :ensure nil
  :hook (((go-ts-mode go-mode rust-ts-mode rust-mode) . init-eglot--mode-setup)
         ((js-mode js-ts-mode typescript-mode typescript-ts-mode tsx-ts-mode)
          . init-eglot--ts-mode-setup))
  :config
  ;; Prefer the project-local ts_ls over PATH, like nvim-lspconfig.
  ;; `add-to-list' prepends, so this beats the built-in entry (the first
  ;; matching entry in `eglot-server-programs' wins).
  (add-to-list 'eglot-server-programs
               '((js-mode js-ts-mode tsx-ts-mode
                  typescript-ts-mode typescript-mode)
                 . init-eglot--ts-ls-contact)))

(provide 'init-eglot)
;;; init-eglot.el ends here

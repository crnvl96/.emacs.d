;;; init-treesit.el --- tree-sitter configuration -*- lexical-binding: t; -*-

;; `:ensure nil' because built-in `treesit' is not a package on the
;; archives, and `use-package-always-ensure' is set for interactive sessions.
(use-package treesit
  :ensure nil
  :custom
  ;; Automatically use *-ts-mode variants when available
  (treesit-enabled-modes t)
  ;; Prompt before building missing grammars ('always to skip prompts)
  (treesit-auto-install-grammar 'ask)
  :config
  ;; Grammar sources, pinned to the latest release tags so upstream
  ;; AST/query changes don't break the major modes without warning.
  ;; Bump the tags deliberately; the ABI must stay <= the library ABI
  ;; (15 for Emacs 31).
  (setq treesit-language-source-alist
        '((go "https://github.com/tree-sitter/tree-sitter-go" "v0.25.0")
          (rust "https://github.com/tree-sitter/tree-sitter-rust" "v0.24.2")
          (typescript "https://github.com/tree-sitter/tree-sitter-typescript" "v0.23.2" "typescript/src")
          (tsx "https://github.com/tree-sitter/tree-sitter-typescript" "v0.23.2" "tsx/src"))))

(provide 'init-treesit)
;;; init-treesit.el ends here

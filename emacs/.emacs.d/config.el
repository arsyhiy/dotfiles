;;; config.el --- configuration file in .el   -*- lexical-binding: t; -*-

(use-package exec-path-from-shell
  :straight t
  :ensure t
  :demand t
  :config (exec-path-from-shell-initialize))

(use-package consult
  :ensure t
  :init
  (setq xref-show-xrefs-function #'consult-xref
        xref-show-definitions-function #'consult-xref)
  :config
  (with-eval-after-load 'register
    (setq register-preview-function #'consult-register-window))
  (setq consult-narrow-key "<"
        consult-preview-key 'any)
  (setq consult-buffer-display-action #'display-buffer-same-window)
  (setq consult-async-min-input 2
        consult-async-refresh-delay 0.15
        consult-async-input-throttle 0.2
        consult-async-input-debounce 0.3))

(with-eval-after-load 'dired
  (setq dired-dwim-target t
        dired-kill-when-opening-new-dired-buffer t)
  (setq dired-listing-switches
        (if (eq system-type 'gnu/linux)
            "-lah --group-directories-first"
          "-lah"))
  (setq dired-guess-shell-alist-user
        '(("\\.\\(png\\|jpe?g\\|tiff\\)"
           (cond
            ((executable-find "feh") "feh")
            ((executable-find "xdg-open") "xdg-open")
            (t "open")))
          ("\\.\\(mp[34]\\|m4a\\|ogg\\|flac\\|webm\\|mkv\\)"
           (cond
            ((executable-find "mpv") "mpv")
            ((executable-find "xdg-open") "xdg-open")
            (t "open")))
          (".*"
           (or (and (executable-find "xdg-open") "xdg-open")
               "open")))))

(use-package emacs
  :ensure nil
  :custom

  ;; files ======================================;;
  (auto-save-default nil)
  (create-lockfiles nil)
  (delete-by-moving-to-trash t)
  (make-backup-files nil)
  (dired-free-space nil
                    dired-dwim-target t
                    dired-deletion-confirmer 'y-or-n-p
                    dired-filter-verbose nil
                    dired-recursive-deletes 'top
                    dired-recursive-copies 'always
                    dired-vc-rename-file t
                    dired-create-destination-dirs 'ask
                    dired-clean-confirm-killing-deleted-buffers nil
                    dired-auto-revert-buffer 'dired-directory-changed-p)

  ;; editing ====================================;;
  (delete-selection-mode 1)
  (indent-tabs-mode nil)
  (tab-always-indent 'complete)
  (tab-width 2)

  (comment-multi-line t)
  ;; (comment-auto-fill-only-comments t)
  (comment-empty-lines t)
  (sentence-end-double-space nil)
  (require-final-newline t)

  ;; buffers ====================================;;
  (global-auto-revert-non-file-buffers t)
  (history-length 25)
  (initial-scratch-message "")
  (switch-to-buffer-obey-display-actions t)
  (truncate-lines t)
  (dired-auto-revert-buffer t)
  (x-underline-at-descent-line t) (require-final-newline t)
  (truncate-string-ellipsis "…")
  (show-paren-delay 0.1
                    show-paren-highlight-openparen t
                    show-paren-when-point-inside-paren t
                    fshow-paren-when-point-in-periphery t)
  (custom-buffer-done-kill t)
  (display-line-numbers-width 3)
  (numbers-widen t)
  (split-width-threshold 170
                         split-height-threshold nil)

  ;; others =====================================;;
  (inhibit-startup-message t)
  (column-number-mode t)
  (ispell-dictionary "en_US")
  (pixel-scroll-precision-mode t)
  (pixel-scroll-precision-use-momentum nil)
  (ring-bell-function 'ignore)
  (split-width-threshold 300)
  (treesit-font-lock-level 4)
  (use-dialog-box nil)
  (use-short-answers t)
  (warning-minimum-level :emergency)
  (frame-title-format "%b — Emacs")
  (enable-local-eval nil)
  (bookmark-save-flag 1)
  (gc-cons-threshold #x40000000)
  (read-process-output-max (* 1024 1024 4))

  :hook
  (prog-mode . display-line-numbers-mode)
  ('before-save-hook #'delete-trailing-whitespace)
  ('after-save-hook #'executable-make-buffer-file-executable-if-script-p)
  :config
  (defun skip-these-buffers (_window buffer _bury-or-kill)
    (string-match "\\*[^*]+\\*" (buffer-name buffer)))
  (setq switch-to-prev-buffer-skip 'skip-these-buffers)

  (set-face-attribute 'default nil :family "JetBrainsMono Nerd Font" :height 150)

  (setq custom-file (locate-user-emacs-file "custom-vars.el"))
  (load custom-file 'noerror 'nomessage)

  (set-display-table-slot standard-display-table 'vertical-border (make-glyph-code ?│))

  :init
  (tool-bar-mode -1)
  (menu-bar-mode -1)
  (when scroll-bar-mode
    (scroll-bar-mode -1))
  (global-hl-line-mode -1)
  (global-auto-revert-mode 1)
  (recentf-mode 1)
  (savehist-mode 1)
  (save-place-mode 1)
  (winner-mode 1)
  (file-name-shadow-mode 1)
  (show-paren-mode 1)
  (electric-pair-mode 1)
  (electric-indent-mode 1)
  (modify-coding-system-alist 'file "" 'utf-8))

(use-package marginalia
  :ensure t
  :hook (after-init . marginalia-mode)
  :custom
  (marginalia-align 'right)
  (marginalia-align-offset 8)
  (marginalia-max-relative-age 0))

(use-package orderless
  :ensure t
  :init
  (setq completion-styles '(orderless basic)
        completion-category-defaults nil
        completion-category-overrides
        '((file (styles partial-completion))
          (command (styles orderless))
          (symbol (styles orderless))
          (variable (styles orderless))))
  (setq completion-flex-nospace t))

(use-package vterm
  :ensure t
  :commands vterm
  :bind
  ("C-c t" . vterm)
  :custom
  (vterm-max-scrollback 10000)
  (vterm-shell "/bin/zsh")
  :config
  (add-hook 'vterm-exit-functions
            (lambda (buffer _event)
              (when (buffer-live-p buffer)
                (kill-buffer buffer)))))

(use-package projectile
  :ensure t
  :config
  (projectile-mode +1))

(use-package undo-tree
  :config
  (setq undo-tree-auto-save-history nil
        undo-tree-visualizer-timestamps t
        undo-tree-visualizer-diff t
        undo-tree-history-directory-alist
        `(("." . ,(expand-file-name "undo" user-emacs-directory)))
        undo-limit 16000000
        undo-strong-limit 32000000
        undo-outer-limit 128000000)
  :hook
  (after-init . global-undo-tree-mode))

;; extra small functionality
(defun reload-config ()
  "hot reload emacs"
  (interactive)
  (org-babel-load-file
   (expand-file-name "config.org" user-emacs-directory)))

(use-package evil
  :hook
  (after-init . evil-mode)
  :init
  (setq evil-want-integration t)
  (setq evil-want-keybinding nil)
  (setq evil-want-C-u-scroll t)
  (setq evil-want-C-u-delete t)
  :config
  (evil-set-initial-state 'eshell-mode 'emacs)
  (evil-set-initial-state 'shell-mode 'emacs)
  (evil-set-undo-system 'undo-tree)

  (setq evil-leader/in-all-states t)
  (setq evil-want-fine-undo t)

  (evil-set-leader 'normal (kbd "SPC"))
  (evil-set-leader 'visual (kbd "SPC"))

  (evil-define-key 'normal 'global
    (kbd "C-h") #'windmove-left
    (kbd "C-j") #'windmove-down
    (kbd "C-k") #'windmove-up
    (kbd "C-l") #'windmove-right)

  (evil-define-key 'normal 'global (kbd "<leader> c f") 'consult-find)
  (evil-define-key 'normal 'global (kbd "<leader> c g") 'consult-grep)
  (evil-define-key 'normal 'global (kbd "<leader> c G") 'consult-git-grep)
  (evil-define-key 'normal 'global (kbd "<leader> c r") 'consult-ripgrep)
  (evil-define-key 'normal 'global (kbd "<leader> c i") 'consult-info)
  (evil-define-key 'normal 'global (kbd "<leader> c l") 'consult-line)
  (evil-define-key 'normal 'global (kbd "<leader> c s") #'consult-imenu)
  
  (evil-define-key 'normal 'global (kbd "<leader> f f") 'consult-flymake)
  (evil-define-key 'normal 'global (kbd "<leader> f n") 'flymake-goto-next-error)
  (evil-define-key 'normal 'global (kbd "<leader> f p") 'flymake-goto-prev-error)
  
  (evil-define-key 'normal 'global (kbd "<leader> d d") 'dired)
  (evil-define-key 'normal 'global (kbd "<leader> d j") 'dired-jump)
  (evil-define-key 'normal 'global (kbd "<leader> x f") 'find-file)

  (evil-define-key 'normal 'global (kbd "<leader> m s") 'magit-status) (evil-define-key 'normal 'global (kbd "<leader> m l") 'magit-log-current) (evil-define-key 'normal 'global (kbd "<leader> m d") 'magit-diff-buffer-file)
  (evil-define-key 'normal 'global (kbd "<leader> m r") #'my-review-last-commit)
  (evil-define-key 'normal 'global (kbd "<leader> m H") #'my-review-last-hour)
  (evil-define-key 'normal 'global (kbd "<leader> m D") #'my-review-last-day)
  (evil-define-key 'normal 'global (kbd "<leader> d D") 'diff-hl-show-hunk)
  (evil-define-key 'normal 'global (kbd "<leader> v a") 'vc-annotate)
  
  (evil-define-key 'normal 'global (kbd "<leader> s n") 'switch-to-next-buffer)
  (evil-define-key 'normal 'global (kbd "<leader> s p") 'switch-to-prev-buffer)
  (evil-define-key 'normal 'global (kbd "<leader> b k") 'kill-current-buffer)
  (evil-define-key 'normal 'global (kbd "<leader>SPC") 'consult-buffer)
  
  (evil-define-key 'normal 'global (kbd "<leader> D m") 'describe-mode)
  (evil-define-key 'normal 'global (kbd "<leader> D f") 'describe-function)
  (evil-define-key 'normal 'global (kbd "<leader> D v") 'describe-variable)
  (evil-define-key 'normal 'global (kbd "<leader> D k") 'describe-key)

  (evil-define-key 'normal lsp-mode-map
    (kbd "gr") 'lsp-find-references
    (kbd "<leader> c a") 'lsp-execute-code-action
    (kbd "<leader> r n") 'lsp-rename
    (kbd "gI") 'lsp-find-implementation
    (kbd "<leader> l f") 'lsp-format-buffer)
  
  (defun ek/lsp-describe-and-jump ()
    "Show hover documentation and jump to *lsp-help* buffer."
    (interactive)
    (lsp-describe-thing-at-point)
    (let ((help-buffer "*lsp-help*"))
      (when (get-buffer help-buffer)
        (switch-to-buffer-other-window help-buffer))))
  
  (evil-define-key 'normal 'global (kbd "K")
    (if (>= emacs-major-version 31)
        #'eldoc-box-help-at-point
      #'ek/lsp-describe-and-jump))

  (evil-define-key 'normal 'global (kbd "gcc")
    (lambda ()
      (interactive)
      (if (not (use-region-p))
          (comment-or-uncomment-region (line-beginning-position) (line-end-position)))))

  (evil-define-key 'visual 'global (kbd "gc")
    (lambda ()
      (interactive)
      (if (use-region-p)
          (comment-or-uncomment-region (region-beginning) (region-end)))))

  (evil-define-key 'normal 'global (kbd "<leader>lf") #'reload-config)

  (evil-mode 1))

(use-package evil-collection
  :custom
  (evil-collection-want-find-usages-bindings t)
  :hook
  (evil-mode . evil-collection-init))

(use-package evil-surround
  :after evil-collection
  :config
  (global-evil-surround-mode 1))

(use-package evil-matchit
  :after evil-collection
  :config
  (global-evil-matchit-mode 1))

(use-package corfu
  :ensure t
  :defer t
  :custom
  (corfu-auto t)
  (corfu-auto-prefix 3)
  (corfu-quit-no-match nil)
  (corfu-scroll-margin 5)
  (corfu-max-width 50)
  (corfu-min-width 50)
  (corfu-popupinfo-delay 0.5)
  :config
  :init
  (global-corfu-mode)
  (corfu-popupinfo-mode t))

(use-package cape
  :ensure t
  :init
  (add-hook 'completion-at-point-functions #'cape-file)
  (add-hook 'completion-at-point-functions #'cape-dabbrev)
  (add-hook 'completion-at-point-functions #'cape-keyword)
  (add-hook 'completion-at-point-functions #'cape-elisp-symbol)
  (add-hook 'completion-at-point-functions #'cape-elisp-block)
  (add-hook 'completion-at-point-functions #'cape-abbrev)
  (add-hook 'completion-at-point-functions #'cape-dict)
  (add-hook 'completion-at-point-functions #'cape-history)
  :config
  (setq cape-dabbrev-min-length 3)
  (setq cape-dabbrev-ignore-case t)
  (setq cape-dabbrev-check-other-buffers t)
  (setq cape-dabbrev-buffer-lerit 20))

(use-package vertico
  :ensure t
  :hook
  (after-init . vertico-mode)
  :custom
  (vertico-count 10)
  (vertico-resize nil)
  (vertico-cycle nil)
  (vertico-preselect 'directory))

(use-package which-key
  :ensure nil
  :defer t
  :hook
  (after-init . which-key-mode))

(use-package lsp-mode
  :ensure t
  :commands lsp-deferred
  :init
  (setq lsp-keymap-prefix "C-c l")
  :hook
  ((js-ts-mode
    tsx-ts-mode
    typescript-ts-mode
    python-ts-mode
    c-ts-mode
    go-ts-mode
    java-ts-mode
    java-mode
    typescript-mode
    js-mode
    html-ts-mode
    rust-ts-mode
    typescript-ts-mode
    web-mode)
   . lsp-deferred)
  :custom
  (lsp-completion-provider :capf)
  (lsp-diagnostics-provider :flymake)
  (lsp-idle-delay 0.5)
  (lsp-enable-snippet nil)
  (lsp-enable-file-watchers nil)
  (lsp-headerline-breadcrumb-enable nil)
  (lsp-enable-on-type-formatting nil)
  (lsp-enable-imenu t)
  (lsp-log-io nil)
  (lsp-keep-workspace-alive nil)
  (lsp-semantic-tokens-enable nil)
  (lsp-enable-indentation nil)
  (lsp-auto-guess-root t)
  (lsp-restart 'auto-restart)
  (lsp-eldoc-enable-hover nil)
  :config
  (lsp-enable-which-key-integration))

(use-package lsp-ui
  :after lsp-mode
  :hook (lsp-mode . lsp-ui-mode)
  :custom
  ;; Documentation popup
  (lsp-ui-doc-enable t)
  (lsp-ui-doc-delay 0.2)
  (lsp-ui-doc-position 'at-point)
  (lsp-ui-doc-max-width 80)
  (lsp-ui-doc-max-height 20)
  (lsp-ui-doc-show-with-cursor t)
  (lsp-ui-doc-show-with-mouse nil)
  (lsp-ui-doc-use-childframe t)
  ;; Disable inline hints
  (lsp-ui-sideline-enable nil)
  ;; Peek window
  (lsp-ui-peek-enable t))

(use-package lsp-pyright
  :after lsp-mode
  :custom
  (lsp-pyright-langserver-command "basedpyright"))

(use-package lsp-java
  :ensure t
  :after lsp-mode
  :init
  (add-hook 'java-ts-mode-hook #'lsp-deferred))

(use-package flymake
  :ensure nil
  :hook
  (prog-mode . flymake-mode)
  :custom
  (flymake-no-changes-timeout 0.5)
  (flymake-show-diagnostics-at-end-of-line t)
  (flymake-margin-indicators-string
   '((error   "✘" flymake-error)
     (warning "▲" flymake-warning)
     (note    "●" flymake-note))))

(with-eval-after-load 'rust-ts-mode
  (add-hook 'rust-ts-mode-hook
            (lambda ()
              (setq-local flymake-diagnostic-functions
                          (remove #'rust-ts-flymake
                                  flymake-diagnostic-functions)))))

(use-package dap-mode
  :ensure t
  :after lsp-mode
  :bind (:map dap-mode-map
              ("<f5>" . dap-debug)
              ("<f6>" . dap-next)
              ("<f7>" . dap-step-in)
              ("<f8>" . dap-step-out)
              ("<f9>" . dap-breakpoint-toggle))
  :config
  (dap-auto-configure-mode))

(use-package gud
  :ensure nil
  :commands (gdb gud-gdb)
  :bind (:map gud-mode-map
              ("<f5>" . gud-cont)
              ("<f6>" . gud-next)
              ("<f7>" . gud-step)
              ("<f8>" . gud-finish)
              ("<f9>" . gud-break))
  :config
  (setq gdb-many-windows t
        gdb-show-main t))

(defun my-review-commits-since (since)
  "Review commits reachable from HEAD since SINCE."
  (let* ((root (diff-review--root-here))
         (commits (split-string
                   (diff-review--git-at root
                                        "rev-list"
                                        (concat "--since=" since)
                                        "--reverse"
                                        "HEAD")
                   "\n" t))
         (oldest (car commits)))
    (unless oldest
      (user-error "No commits found since %s" since))
    (condition-case nil
        (diff-review--git-at root
                             "rev-parse"
                             "--verify"
                             "--quiet"
                             (concat oldest "^"))
      (error (user-error "The oldest commit has no parent")))
    (diff-review-find-file
     (diff-review--range-file root oldest "HEAD")
     root
     (concat oldest "^")
     "HEAD")))

(defun my-review-last-commit ()
  "Review changes from the last commit (HEAD~1..HEAD)."
  (interactive)
  (let ((root (diff-review--root-here)))
    (diff-review-find-file
     (diff-review--range-file root "HEAD~1" "HEAD")
     root "HEAD~1" "HEAD")))

(defun my-review-last-hour ()
  "Review commits from the last hour."
  (interactive)
  (my-review-commits-since "1 hour ago"))

(defun my-review-last-day ()
  "Review commits from the last day."
  (interactive)
  (my-review-commits-since "1 day ago"))

  (use-package diff-review
    :straight (diff-review
               :type git
               :host github
               :repo "xiaoxinghu/diff-review"
               :files ("*.el" "test" "LICENSE" "README.md"))

    :custom
    (diff-review-command-prefix "C-c r")
    (diff-review-sidebar-side 'right)
    (diff-review-sidebar-width 40)
    (diff-review-sidebar nil)
    (diff-review-context 3)
    (diff-review-inline-removed t)
    (diff-review-fringe 'left)
    (diff-review-author "arsyhiy")

    :hook
    ((diff-review-mode diff-review-sidebar-mode) . hl-line-mode)

    :init
    (with-eval-after-load 'magit
      (diff-review-magit-mode)))

;; Add ~/.local/bin to PATH and exec-path so Emacs finds the omp CLI.
(add-to-list 'exec-path "/home/arsyhiy/.local/bin")
(setenv "PATH"
        (concat "/home/arsyhiy/.local/bin:"
                (getenv "PATH")))

(use-package agent-shell
  :straight (:type git :host github :repo "xenodium/agent-shell")

  :custom
  (agent-shell-display-action
   '(display-buffer-in-side-window
     (side . right)
     (window-width . 0.40)
     (slot . 0)))

  :bind (("C-c a a" . agent-shell)
         ("C-c a o" . agent-shell-omp-start)
         ("C-c a c" . agent-shell-prompt-compose)
         ("C-c a v" . agent-shell-viewport)
         ("C-c a m" . agent-shell-menu)
         ("C-c a s" . agent-shell-send-region)
         :map agent-shell-mode-map
         ("C-c C-o" . agent-shell-other-buffer)
         )

  :config
  (require 'agent-shell-omp))

(use-package marginalia
  :ensure t
  :hook (after-init . marginalia-mode)
  :custom
  (marginalia-align 'right)
  (marginalia-align-offset 8)
  (marginalia-max-relative-age 0))

(add-to-list 'default-frame-alist '(fullscreen . maximized))

(setq display-buffer-alist
      '(
        ;; OMP Agent / agent-shell — правая боковая панель
        ("\\*\\(OMP Agent\\|agent-shell\\).*\\*"
         (display-buffer-in-side-window)
         (side . right)
         (window-width . 0.40)
         (slot . 0)
         (preserve-size . (t . t)))

        ;; Debug / help buffers
        ("\\*\\(backtrace\\|warnings\\|compile-log\\|help\\|messages\\|bookmark list\\|ibuffer\\|occur\\|eldoc.*\\)\\*"
         (display-buffer-in-side-window)
         (side . bottom)
         (window-height . 0.25)
         (slot . 0))

        ;; LSP / documentation buffers
        ("\\*lsp-help\\*"
         (display-buffer-in-side-window)
         (side . bottom)
         (window-height . 0.25)
         (slot . 0))

        ;; Diagnostics / xref / completion
        ("\\*\\(xref\\|flymake.*\\|completions.*\\)\\*"
         (display-buffer-in-side-window)
         (side . bottom)
         (window-height . 0.25)
         (slot . 1))))

(use-package recentf
  :ensure nil
  :init
  (recentf-mode 1)
  :custom
  (recentf-max-saved-items 100)
  (recentf-auto-cleanup 'never))

(use-package dashboard
  :ensure t
  :custom
  (dashboard-center-content t)
  (dashboard-items '((recents   . 5)
                     (projects  . 5)
                     (bookmarks . 5)
                     (registers . 5)
                     (agenda    . 5)))
  (dashboard-startup-banner 'official)
  (dashboard-set-init-info t)
  (dashboard-set-file-icons t)
  (dashboard-image-banner-max-width 300)
  (dashboard-set-footer t)

  :config
  (setq initial-buffer-choice #'dashboard-open)

  (dashboard-setup-startup-hook))

(use-package diff-hl
  :defer t
  :ensure t
  :hook
  (find-file . (lambda ()
                 (global-diff-hl-mode)
                 (diff-hl-flydiff-mode)
                 (diff-hl-margin-mode)))
  :custom
  (diff-hl-side 'left)
  (diff-hl-margin-symbols-alist '((insert . "┃")
                                  (delete . "-")
                                  (change . "┃")
                                  (unknown . "┆")
                                  (ignored . "i"))))

(use-package highlight-indent-guides
  :hook (prog-mode . highlight-indent-guides-mode)
  :custom
  (highlight-indent-guides-method 'character))

(use-package magit
  :ensure t)

(use-package smerge-mode
  :ensure nil
  :defer t
  :bind (:map smerge-mode-map
              ("C-c ^ u" . smerge-keep-upper)
              ("C-c ^ l" . smerge-keep-lower)
              ("C-c ^ n" . smerge-next)
              ("C-c ^ p" . smerge-previous)))

(use-package doom-modeline
  :ensure t
  :init
  (doom-modeline-mode 1)
  :custom
  (doom-modeline-height 40))

(defcustom ek-use-nerd-fonts t
  "Use Nerd Fonts icons."
  :type 'boolean
  :group 'appearance)

(use-package nerd-icons
  :if ek-use-nerd-fonts
  :ensure t)

(use-package nerd-icons-corfu
  :if ek-use-nerd-fonts
  :ensure t)

(use-package nerd-icons-dired
  :if ek-use-nerd-fonts
  :ensure t
  :hook (dired-mode . nerd-icons-dired-mode))

(use-package nerd-icons-completion
  :if ek-use-nerd-fonts
  :ensure t
  :after marginalia
  :config
  (nerd-icons-completion-mode)

  (with-eval-after-load 'marginalia
    (nerd-icons-completion-marginalia-setup)))

(use-package rainbow-delimiters
  :ensure t

  :hook
  (prog-mode . rainbow-delimiters-mode)

  :custom
  (rainbow-delimiters-max-face-count 9))

(use-package ef-themes
  :ensure t
  :init
  (load-theme 'ef-bio t))

;; ;; CalorieMate diet-bar palette; defined in lisp/caloriemate-theme.el
;; (add-to-list 'custom-theme-load-path
;;              (expand-file-name "lisp" user-emacs-directory))
;; (load-theme 'caloriemate t)

(use-package treesit-auto
  :ensure t
  :custom
  (treesit-auto-install t)
  :config
  (treesit-auto-add-to-auto-mode-alist 'all)
  (global-treesit-auto-mode t))

;; временный хак в будущем удалить его (да уж временный)
;; честно тут я чуть не бросил emacs настолько это меня вымараживает
(setq treesit-language-source-alist
      '((c   "https://github.com/tree-sitter/tree-sitter-c" "v0.23.2")
        (cpp "https://github.com/tree-sitter/tree-sitter-cpp" "v0.23.2")
        (css "https://github.com/tree-sitter/tree-sitter-css" "v0.23.2")
        (html "https://github.com/tree-sitter/tree-sitter-html" "v0.23.2")
        (javascript "https://github.com/tree-sitter/tree-sitter-javascript" "v0.20.2")))

(use-package markdown-mode
  :ensure nil
  :defer t
  :mode ("\\.md\\'" . gfm-mode)
  :init
  (setq markdown-command "multimarkdown"
        fill-column 80)
  :hook
  (gfm-mode . auto-fill-mode))

(use-package python
  :ensure nil
  :mode ("\\.py\\'" . python-ts-mode)
  :hook ((python-ts-mode . lsp-deferred)))

(use-package html-ts-mode
  :ensure nil
  :mode ("\\.html?\\'" . html-ts-mode)
  :hook
  (html-ts-mode . (lambda ()
                    (setq-local tab-width 2)
                    (setq-local standard-indent 2)
                    (electric-pair-local-mode 1)
                    (sgml-electric-tag-pair-mode 1)
                    (display-line-numbers-mode 1))))

(use-package org
  :ensure nil ;; all ready a part of emacs
  :config
  (setq-local fill-column 80)
  (auto-fill-mode 1))

(use-package org-roam
  :ensure t
  :after org
  :demand t
  :custom
  (org-roam-directory (file-truename "~/NOTES"))
  (org-roam-completion-everywhere t)
  :bind
  (("C-c n l" . org-roam-buffer-toggle)
   ("C-c n f" . org-roam-node-find)
   ("C-c n g" . org-roam-graph)
   ("C-c n i" . org-roam-node-insert))
  :config
  (org-roam-db-autosync-mode 1))

(use-package org-roam-dailies
  :ensure nil
  :straight nil
  :after org-roam
  :demand t
  :custom
  (org-roam-dailies-directory "daily/org/")
  :bind
  (("C-c n d n" . org-roam-dailies-capture-today)
   ("C-c n d d" . org-roam-dailies-goto-date)
   ("C-c n d t" . org-roam-dailies-goto-today)
   ("C-c n d y" . org-roam-dailies-goto-yesterday)
   ("C-c n d T" . org-roam-dailies-goto-tomorrow)))

(use-package c-ts-mode
  :ensure nil ;; all ready a part of emacs
  :mode
  ("\\.c\\'" . c-ts-mode)
  ("\\.h\\'" . c-or-c++-ts-mode)
  ("\\.cpp\\'" . c++-ts-mode)
  ("\\.hpp\\'" . c++-ts-mode)
  :config
  (c-ts-indent-offset 4)
  (c-ts-mode-indent-style 'linux)
  (c-ts-mode-enable-doxygen t)
  (eletric-pair-mode 1))

(use-package emacs-lisp-mode
  :ensure nil
  :config
  (setq-local indent-tabs-mode nil
              lisp-indent-offset 2)
  :hook
  ((emacs-lisp-mode . electric-pair-local-mode)
   (emacs-lisp-mode . show-paren-local-mode)
   (emacs-lisp-mode . eldoc-mode)
   (emacs-lisp-mode . prettify-symbols-mode)))

(use-package highlight-quoted
  :straight t 
  :hook
  ('emacs-lisp-mode-hook 'highlight-quoted-mode))

(use-package asm-mode
  :ensure nil
  :mode ("\\.\\(s\\|S\\|asm\\)\\'" . asm-mode)
  :hook (asm-mode . (lambda ()
                      (setq-local indent-tabs-mode nil)
                      (setq-local tab-width 8))))

(use-package rust-ts-mode
  :ensure t                  
  :mode "\\.rs\\'"
  (add-to-list 'exec-path (expand-file-name "~/.cargo/bin"))
  (setenv "PATH"
          (concat (expand-file-name "~/.cargo/bin") ":"
                  (getenv "PATH"))))

(use-package js

  :ensure nil
  :mode (("\\.js\\'"  . js-ts-mode)
         ("\\.mjs\\'" . js-ts-mode)
         ("\\.cjs\\'" . js-ts-mode))
  :init
  (setq treesit-font-lock-level 4)
  :hook
  (js-ts-mode . (lambda ()
                  (setq-local js-indent-level 2
                              tab-width 2)
                  (electric-pair-local-mode 1)
                  (lsp-deferred))))

(use-package typescript-ts-mode
  :ensure nil
  :mode (("\\.ts\\'"  . typescript-ts-mode)
         ("\\.tsx\\'" . tsx-ts-mode)))

(use-package css-mode                       ; ← реальная библиотека, а не css-ts-mode
  :ensure nil                               ; встроена в Emacs 29+
  :mode "\\.css\\'"                         ; .css → css-mode → ремап ниже
  :init
  (add-to-list 'major-mode-remap-alist
               '(css-mode . css-ts-mode))   ; ← из :config в :init
  :hook
  (css-ts-mode . (lambda ()
                   (electric-pair-local-mode 1)
                   (setq-local tab-width 2
                               css-indent-offset 2))))

(use-package lua-ts-mode
  :ensure nil
  :mode "\\.lua\\'"
  :hook
  (lua-ts-mode . (lambda ()
                   (electric-pair-local-mode 1)
                   (setq-local tab-width 2
                               lua-ts-indent-offset 2))))

(use-package java-ts-mode
  :ensure nil
  :mode "\\.java\\'"
  :init
  (setq treesit-font-lock-level 4)
  :hook
  (java-ts-mode . (lambda ()
                    (electric-pair-local-mode 1)
                    (subword-mode 1)
                    (setq-local tab-width 4
                                java-ts-indent-offset 4)
                    (lsp-deferred))))

(use-package bash-ts-mode
  :ensure nil                          ; встроен в Emacs 30+
  :mode "\\.sh\\'"                     ; .sh → sh-mode → ремап ниже
  :init
  (add-to-list 'major-mode-remap-alist
               '(sh-mode . bash-ts-mode))
  :hook
  (bash-ts-mode . (lambda ()
                    (electric-pair-local-mode 1)
                    (setq-local tab-width 2
                                sh-basic-offset 2)
                    (lsp-deferred))))

(use-package sql
  :ensure nil
  :mode (("\\.sql\\'" . sql-mode))
  :hook
  (sql-mode . (lambda ()
                (electric-pair-local-mode 1)
                (setq-local tab-width 2
                            sql-indent-offset 2)
                (lsp-deferred))))

(use-package sql-indent
  :ensure t
  :after sql)

(use-package sqlup-mode
  :ensure t
  :hook (sql-mode . sqlup-mode))

(use-package go-ts-mode
  :ensure nil                          ; встроен в Emacs 29+
  :mode "\\.go\\'"
  :init
  (setq treesit-font-lock-level 4)

  ;; 1. Добавляем пути к go (компилятор), gopls и остальным инструментам.
  ;;    ~/.go/bin   — компилятор go (GOROOT/bin)
  ;;    ~/go/bin    — gopls и прочее из GOPATH/bin
  ;;    ~/.cargo/bin, /usr/local/bin — на случай если пригодится в go-буферах
  (dolist (dir (list (expand-file-name "~/.go/bin")
                     (expand-file-name "~/go/bin")
                     (expand-file-name "~/.cargo/bin")
                     "/usr/local/bin"))
    (add-to-list 'exec-path dir)
    (setenv "PATH" (concat dir ":" (getenv "PATH"))))

  ;; 2. Явный путь к gopls (expand-file-name, а не "~")
  (setq lsp-go-gopls-server-path (expand-file-name "~/go/bin/gopls"))

  :hook
  (go-ts-mode . (lambda ()
                  (electric-pair-local-mode 1)
                  (setq-local indent-tabs-mode t)
                  (setq-local tab-width 4)
                  (lsp-deferred)))
  ;; 3. Форматирование и импорты при сохранении
  (go-ts-mode . (lambda ()
                  (add-hook 'before-save-hook #'lsp-format-buffer t t)
                  (add-hook 'before-save-hook #'lsp-organize-imports t t))))

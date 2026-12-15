;;; init.el --- Main Emacs configuration -*- lexical-binding: t; byte-compile-warnings: (not free-vars unresolved) -*-

;; ------------------------------------------------------------------
;; 0. System Warnings (Lexical Binding)
;; ------------------------------------------------------------------
(add-to-list 'warning-suppress-types '(files missing-lexbind-cookie))

;; ------------------------------------------------------------------
;; 1. Package Manager & Performance
;; ------------------------------------------------------------------
(require 'package)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)
(package-initialize)

(require 'use-package)
(setq use-package-always-ensure t
      use-package-always-defer t)

;; Ensure compatibility functions between Emacs 30 and 31
(use-package compat
  :ensure t
  :demand t)

;; Custom file
(setq custom-file (locate-user-emacs-file "custom.el"))
(when (file-exists-p custom-file)
  (load custom-file 'noerror 'nomessage))

;; GC Optimization: GCMH hides GC pauses while typing
(use-package gcmh
  :ensure t
  :demand t
  :config
  (gcmh-mode 1))

;; -- UTF-8 --
(set-language-environment "UTF-8")
(prefer-coding-system 'utf-8)
(set-default-coding-systems 'utf-8)
(set-terminal-coding-system 'utf-8)
(set-keyboard-coding-system 'utf-8)
(setq default-process-coding-system '(utf-8-unix . utf-8-unix))

;; Mark local buffers as safe 
(add-hook 'prog-mode-hook (lambda () (setq-local trusted-content :all)))
(add-hook 'LaTeX-mode-hook (lambda () (setq-local trusted-content :all)))

;; ------------------------------------------------------------------
;; 2. Emacs Core & UI Defaults
;; ------------------------------------------------------------------
(use-package emacs
  :ensure nil
  :custom
  (use-short-answers t)
  (tab-always-indent 'complete)
  (enable-recursive-minibuffers t)
  (read-extended-command-predicate #'command-completion-default-include-p)
  (text-mode-ispell-word-completion nil)
  :init
  (pixel-scroll-precision-mode 1)
  (context-menu-mode 1)
  
  ;; Font and Frame settings (set here to avoid startup lag)
  (set-face-attribute 'default nil :font "Iosevka Nerd Font-14")
  
  ;; Line numbers
  (setq display-line-numbers-type 'relative)
  (add-hook 'prog-mode-hook 'display-line-numbers-mode)
  (add-hook 'text-mode-hook 'display-line-numbers-mode)
  (add-hook 'conf-mode-hook 'display-line-numbers-mode))

;; Built-in which-key (Emacs 30+)
(which-key-mode 1)

;; Built-in completion-preview (Emacs 30+)
(use-package completion-preview
  :ensure nil
  :hook (prog-mode . completion-preview-mode)
  :bind (:map completion-preview-active-mode-map
              ("M-n" . completion-preview-next-candidate)
              ("M-p" . completion-preview-prev-candidate)
              ("TAB" . completion-preview-complete)))

;; Native Tree-sitter (Emacs 31+)
(when (boundp 'treesit-enabled-modes)
  (setopt treesit-enabled-modes t))

;; ------------------------------------------------------------------
;; 3. Themes & Modeline
;; ------------------------------------------------------------------
(load-theme 'modus-operandi-deuteranopia t)

(use-package nerd-icons
  :ensure t
  :defer t)

(use-package doom-modeline
  :ensure t
  :demand t
  :custom
  (doom-modeline-major-mode-icon t)
  (doom-modeline-buffer-file-name-style 'truncate-upto-project)
  :config
  (doom-modeline-mode 1))

;; ------------------------------------------------------------------
;; 4. Evil Mode
;; ------------------------------------------------------------------
(defvar evil-insert-state-map)

(use-package evil
  :ensure t
  :demand t
  :custom
  (evil-want-integration t)
  (evil-want-keybinding nil)
  (evil-want-C-u-scroll t)
  (evil-want-C-i-jump nil)
  (evil-undo-system 'undo-fu)
  (evil-default-state 'normal)
  :config
  (evil-mode 1)
  (define-key evil-insert-state-map (kbd "C-g") 'evil-normal-state)
  (define-key evil-insert-state-map (kbd "C-h") 'evil-delete-backward-char-and-join)
  (evil-global-set-key 'motion "j" 'evil-next-visual-line)
  (evil-global-set-key 'motion "k" 'evil-previous-visual-line))

(use-package evil-collection
  :ensure t
  :after evil
  :demand t
  :config
  (evil-collection-init))

;; Undo/Redo moderno
(use-package undo-fu
  :ensure t
  :demand t
  :config
  (global-unset-key (kbd "C-z"))
  (global-set-key (kbd "C-z") 'undo-fu-only-undo)
  (global-set-key (kbd "C-S-z") 'undo-fu-only-redo))

;; ------------------------------------------------------------------
;; 5. Session Management
;; ------------------------------------------------------------------
(use-package savehist
  :ensure nil
  :init
  (savehist-mode 1))

(use-package recentf
  :ensure nil
  :init
  (recentf-mode 1)
  :custom
  (recentf-max-saved-items 200))

(use-package saveplace
  :ensure nil
  :init
  (save-place-mode 1))

;; ------------------------------------------------------------------
;; 6. Minibuffer (Vertico, Consult, Orderless, Marginalia, Embark)
;; ------------------------------------------------------------------
(use-package vertico
  :ensure t
  :demand t
  :custom
  (vertico-cycle t)
  :init
  (vertico-mode 1))

(use-package orderless
  :ensure t
  :demand t
  :custom
  (completion-styles '(orderless basic))
  (completion-category-defaults nil)
  (completion-category-overrides '((file (styles partial-completion)))))

(use-package marginalia
  :ensure t
  :demand t
  :config
  (marginalia-mode 1))

(use-package consult
  :ensure t
  :demand t
  :bind (("C-s" . consult-line)
         ("C-x b" . consult-buffer)
         ("C-c g" . consult-ripgrep)
         ("M-g g" . consult-goto-line)
         ("M-g o" . consult-outline)
         ("M-g i" . consult-imenu)))

(use-package embark
  :ensure t
  :demand t
  :bind (("C-." . embark-act)
         ("C-;" . embark-dwim)
         ("C-h B" . embark-bindings))
  :init
  (setq prefix-help-command #'embark-prefix-help-command))

(use-package embark-consult
  :ensure t
  :after (embark consult))

;; ------------------------------------------------------------------
;; 7. LSP (Eglot) & Autocompletion (Corfu + Cape)
;; ------------------------------------------------------------------
(use-package corfu
  :ensure t
  :demand t
  :custom
  (corfu-cycle t)
  (corfu-auto t)
  (corfu-quit-no-match t)
  (corfu-preview-current nil)
  (corfu-popupinfo-delay '(0.5 . 0.5))
  :init
  (global-corfu-mode 1)
  (corfu-history-mode 1)
  (corfu-popupinfo-mode 1))

(use-package cape
  :ensure t
  :demand t
  :bind ("M-/" . cape-prefix-map)
  :init
  (add-hook 'completion-at-point-functions #'cape-dabbrev)
  (add-hook 'completion-at-point-functions #'cape-file)
  (add-hook 'completion-at-point-functions #'cape-elisp-block))

(use-package eglot
  :ensure nil
  :hook ((c-mode c++-mode python-mode LaTeX-mode) . eglot-ensure)
  :custom
  (eglot-autoshutdown t)
  (eglot-sync-connect 0)
  :config
  (fset #'jsonrpc--log-event #'ignore)
  (add-to-list 'completion-category-overrides '(eglot (styles orderless)))
  (add-to-list 'completion-category-overrides '(eglot-capf (styles orderless)))
  (add-to-list 'eglot-server-programs
	       '((tex-mode latex-mode LaTeX-mode) . ("texlab"))))

;; Integração do Consult com LSP
(use-package consult-lsp
  :ensure t
  :after (consult eglot)
  :bind (:map lsp-mode-map
              ("M-g e" . consult-lsp-diagnostics)))

;; Documentação flutuante
(use-package eldoc-box
  :ensure t
  :hook (eglot-managed-mode . eldoc-box-hover-at-point-mode))

;; ------------------------------------------------------------------
;; 8. Editing Enhancements
;; ------------------------------------------------------------------
;; Smartparens substitui elec-pair com vantagens
(use-package smartparens
  :ensure t
  :demand t
  :config
  (require 'smartparens-config)
  (smartparens-global-mode 1))

(use-package rainbow-delimiters
  :ensure t
  :hook (prog-mode . rainbow-delimiters-mode))

(use-package hl-todo
  :ensure t
  :hook (prog-mode . hl-todo-mode)
  :config
  (setq hl-todo-keyword-faces
        '(("TODO" . "#dc752f")
          ("FIXME" . "#cc9393")
          ("DEBUG" . "#dca3a3"))))

(use-package avy
  :ensure t
  :bind (("C-:" . avy-goto-char)
         ("C-'" . avy-goto-char-2)
         ("M-g w" . avy-goto-word-1)))

(use-package expand-region
  :ensure t
  :bind ("C-=" . er/expand-region))

(use-package multiple-cursors
  :ensure t
  :bind (("C-S-c C-S-c" . mc/edit-lines)
         ("C->" . mc/mark-next-like-this)
         ("C-<" . mc/mark-previous-like-this)))

(use-package ace-window
  :ensure t
  :bind ("M-o" . ace-window))

(use-package popper
  :ensure t
  :bind (("C-`" . popper-toggle)
         ("M-`" . popper-cycle))
  :init
  (setq popper-reference-buffers
        '("\\*Messages\\*"
          "Output\\*$"
          "\\*Async Shell Command\\*"
          helpful-mode
          compilation-mode))
  (popper-mode 1))

(use-package helpful
  :ensure t
  :bind (("C-h f" . helpful-callable)
         ("C-h v" . helpful-variable)
         ("C-h k" . helpful-key)))

;; ------------------------------------------------------------------
;; 9. Spell Checking
;; ------------------------------------------------------------------
(use-package ispell
  :ensure t
  :custom
  (ispell-program-name (executable-find "aspell"))
  (ispell-dictionary "pt_BR")
  (ispell-extra-args '("--sug-mode=ultra" "--run-together"))
  :config
  (add-to-list 'ispell-dictionary-alist
               '("pt_BR" "[[:alpha:]]" "[^[:alpha:]]" "[']" nil nil nil utf-8))
  (ispell-set-spellchecker-params))

(use-package flyspell-correct
  :ensure t
  :after flyspell
  :bind (:map flyspell-mode-map ("C-;" . flyspell-correct-wrapper)))

(use-package flymake
  :ensure nil
  :hook (prog-mode . flymake-mode)
  :custom
  (flymake-show-diagnostics-at-end-of-line t) 
  :config
  (setq flymake-fringe-indicator-position 'left-fringe))

(use-package guess-language
  :ensure t
  :hook ((text-mode LaTeX-mode) . guess-language-mode)
  :config
  (setq guess-language-langcodes
	'((en . ("en_US" "English" "🇬🇧" "English"))
	  (pt . ("pt_BR" "Portuguese" "🇧🇷" "Portuguese (Brazil)"))))
  :custom
  (guess-language-languages '(pt en))
  (guess-language-min-paragraph-length 35))

;; ------------------------------------------------------------------
;; 10. LaTeX (AUCTeX, RefTeX, PDF Tools, Cdlatex, Preview)
;; ------------------------------------------------------------------
(use-package tex
  :ensure auctex
  :defer t
  :mode ("\\.tex\\'" . LaTeX-mode) ;; <--- ESSENCIAL: Mapeia .tex para LaTeX-mode
  :custom
  (TeX-auto-save t)
  (TeX-parse-self t)
  (TeX-save-query nil)
  (TeX-PDF-mode t)
  (TeX-master nil)
  (TeX-source-correlate-method 'synctex)
  (TeX-source-correlate-start-server t)
  (reftex-plug-into-AUCTeX t)
  (TeX-view-program-selection '((output-pdf "PDF Tools")))
  (TeX-view-program-list '(("PDF Tools" TeX-pdf-tools-sync-view)))
  :hook ((LaTeX-mode . LaTeX-math-mode)
         (LaTeX-mode . visual-line-mode)
         (LaTeX-mode . outline-minor-mode)
         (LaTeX-mode . TeX-source-correlate-mode)
         (LaTeX-mode . flyspell-mode)
         (LaTeX-mode . LaTeX-preview-setup) 
         (LaTeX-mode . (lambda () (setq-local TeX-command-default "LaTeXMk"))))
  :config
  (add-hook 'TeX-after-compilation-finished-functions #'TeX-revert-document-buffer)
  
  (with-eval-after-load 'tex
    (unless (assoc "LaTeXMk" TeX-command-list)
      (add-to-list 'TeX-command-list
                   '("LaTeXMk" "latexmk %(latexmk-out) %(file-line-error) %(output-dir) %t"
                     TeX-run-TeX nil (latex-mode LaTeX-mode) :help "Run LaTeXMk")))))

(use-package cdlatex
  :ensure t
  :hook (LaTeX-mode . cdlatex-mode))

(use-package reftex
  :ensure nil
  :hook (LaTeX-mode . turn-on-reftex)
  :custom
  (reftex-save-parse-info t)
  (reftex-cite-prompt-optional-args t)
  (reftex-cite-format
   '((?c . "\\cite{%l}")
     (?p . "\\parencite{%l}")
     (?t . "\\textcite{%l}")
     (?f . "\\footcite{%l}")
     (?s . "\\supercite{%l}")
     (?a . "\\autocite{%l}")))
  :config
  (add-hook 'after-save-hook
            (lambda ()
              (when (eq major-mode 'LaTeX-mode)
                (ignore-errors (reftex-parse-all))))))

;; ------------------------------------------------------------------
;; 11. Dired & Git
;; ------------------------------------------------------------------
(use-package dired
  :ensure nil
  :commands (dired dired-jump)
  :bind (("C-x C-j" . dired-jump))
  :custom
  (dired-listing-switches "-agho --group-directories-first")
  (dired-kill-when-opening-new-dired-buffers t))

(use-package nerd-icons-dired
  :ensure t
  :hook (dired-mode . nerd-icons-dired-mode))

(use-package magit
  :ensure t
  :defer t)

(use-package diff-hl
  :ensure t
  :demand t 
  :hook ((dired-mode . diff-hl-dired-mode)
         (magit-pre-refresh . diff-hl-magit-pre-refresh)
         (magit-post-refresh . diff-hl-magit-post-refresh))
  :config
  (global-diff-hl-mode 1)
  (diff-hl-flydiff-mode 1) 
  (unless (display-graphic-p)
    (diff-hl-margin-mode 1)))

;; ------------------------------------------------------------------
;; 12. AI & Terminal
;; ------------------------------------------------------------------
(use-package gptel
  :ensure t
  :config
  (setq gptel-model 'gemini-3.6-flash
        gptel-backend (gptel-make-gemini "Gemini"
                        :key (lambda () (getenv "GEMINI_API_KEY"))
                        :stream t)))

(use-package vterm
  :ensure t)

(provide 'init)
;;; init.el ends here

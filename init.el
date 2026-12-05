;;; init.el --- Main Emacs configuration -*- lexical-binding: t; byte-compile-warnings: (not free-vars unresolved) -*-

;; ------------------------------------------------------------------
;; 1. Package Manager & Performance
;; ------------------------------------------------------------------
(require 'package)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)
(package-initialize)

(require 'use-package)
(setq use-package-always-ensure t
      use-package-always-defer t)

;; Custom file
(setq custom-file (locate-user-emacs-file "custom.el"))
(when (file-exists-p custom-file)
  (load custom-file 'noerror 'nomessage))

;; GC Optimization: GCMH hides GC pauses when you are typing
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

;; Built-in completion-preview (Emacs 30+) for inline suggestions
(use-package completion-preview
  :ensure nil
  :hook (prog-mode . completion-preview-mode)
  :bind (:map completion-preview-active-mode-map
              ("M-n" . completion-preview-next-candidate)
              ("M-p" . completion-preview-prev-candidate)
              ("TAB" . completion-preview-complete)))

;; ------------------------------------------------------------------
;; 3. Themes & Modeline
;; ------------------------------------------------------------------
;; (load-theme 'modus-vivendi-deuteranopia t)
(load-theme 'modus-operandi-deuteranopia t)

;; Required for doom-modeline and newer UI packages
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
  (evil-undo-system 'undo-redo)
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

;; ------------------------------------------------------------------
;; 5. Minibuffer (Vertico, Consult, Orderless, Marginalia, Embark)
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
  :bind (("C-s" . consult-line)            ;; Substitui swiper
         ("C-x b" . consult-buffer)        ;; Substitui ivy-switch-buffer
         ("C-c g" . consult-ripgrep)       ;; Substitui counsel-git-grep
         ("M-g g" . consult-goto-line)     ;; Navegação de linhas
         ("M-g o" . consult-outline)       ;; Navegação por outline
         ("M-g i" . consult-imenu)))        ;; Navegação por imenu

(use-package embark
  :ensure t
  :demand t
  :bind (("C-." . embark-act)              ;; Menu de ações contextuais
         ("C-;" . embark-dwim)             ;; Ação direta no alvo
         ("C-h B" . embark-bindings))      ;; Lista de atalhos com ações
  :init
  (setq prefix-help-command #'embark-prefix-help-command))

(use-package embark-consult
  :ensure t
  :after (embark consult)
  :hook (embark-collect-mode . consult-preview-at-point-mode))

;; ------------------------------------------------------------------
;; 6. LSP (Eglot) & Autocompletion (Corfu + Cape)
;; ------------------------------------------------------------------
(use-package corfu
  :ensure t
  :demand t
  :custom
  (corfu-cycle t)
  (corfu-auto t)
  (corfu-quit-no-match t)
  (corfu-preview-current nil)
  :init
  (global-corfu-mode 1)
  (corfu-history-mode 1)
  (corfu-popupinfo-mode 1))

(use-package cape
  :ensure t
  :demand t
  :bind ("M-/" . cape-prefix-map)
  :init
  ;; Adiciona fontes de completação extras (dabbrev, file, etc.)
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
  ;; Silencia logs excessivos do jsonrpc
  (fset #'jsonrpc--log-event #'ignore)
  ;; Garante que o Eglot use Orderless para filtrar candidatos
  (setq completion-category-overrides
        '((eglot (styles orderless))
          (eglot-capf (styles orderless))))
  (add-to-list 'eglot-server-programs
	       '((tex-mode latex-mode LaTeX-mode) . ("texlab"))))

(use-package elec-pair
  :ensure nil
  :hook (prog-mode . electric-pair-mode))

;; ------------------------------------------------------------------
;; 7. Spell Checking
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

(use-package guess-language
  :ensure t
  :hook (text-mode . guess-language-mode)
  :config
  (setq guess-language-langcodes
	'((en . ("en_US" "English" "🇬🇧" "English"))
	  (pt . ("pt_BR" "Portuguese" "🇧🇷" "Portuguese (Brazil)"))))
  :custom
  (guess-language-languages '(pt en))
  (guess-language-min-paragraph-length 35))

;; --- Flymake Visual Enhancements ---
(use-package flymake
  :ensure nil
  :hook (prog-mode . flymake-mode)
  :config
  (setq flymake-fringe-indicator-position 'left-fringe))

;; ------------------------------------------------------------------
;; 8. LaTeX (AUCTeX, RefTeX, PDF Tools)
;; ------------------------------------------------------------------
(use-package tex
  :ensure auctex
  :defer t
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
         (LaTeX-mode . (lambda () (setq-local TeX-command-default "latexmk"))))
  :config
  (add-hook 'TeX-after-compilation-finished-functions #'TeX-revert-document-buffer))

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

(use-package xenops
  :ensure t)

(use-package pdf-tools
  :ensure t
  :defer 1
  :mode ("\\.pdf\\'" . pdf-view-mode)
  :custom
  (pdf-view-display-size 'fit-width)
  :bind (:map pdf-view-mode-map ("C-s" . isearch-forward))
  :config
  (require 'pdf-tools)
  (pdf-tools-install :no-query))

(use-package markdown-mode
  :ensure t
  :mode ("README\\.md\\'" . gfm-mode)
  :init (setq markdown-command "multimarkdown")
  :bind (:map markdown-mode-map
         ("C-c C-e" . markdown-do)))

;; ------------------------------------------------------------------
;; 9. Dired & Git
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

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
  (add-to-list 'default-frame-alist '(font . "CaskaydiaCove Nerd Font-14"))
  
  ;; Line numbers
  (setq display-line-numbers-type 'relative)
  (add-hook 'prog-mode-hook 'display-line-numbers-mode)
  (add-hook 'text-mode-hook 'display-line-numbers-mode)
  (add-hook 'conf-mode-hook 'display-line-numbers-mode))

;; ------------------------------------------------------------------
;; 3. Themes & Modeline
;; ------------------------------------------------------------------
(use-package doom-themes
  :ensure t
  :demand t
  :custom
  (doom-themes-enable-bold t)
  (doom-themes-enable-italic t)
  (setq doom-solarized-dark-brighter-comments t)
  (custom-set-faces
   '(region ((t (:background "#275d7e" :foreground "#ffffff" :weight bold))))))
  :config
  (load-theme 'doom-solarized-dark-high-contrast t)
  (doom-themes-visual-bell-config)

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
;; 5. Minibuffer (Ivy, Counsel, Swiper)
;; ------------------------------------------------------------------
(use-package ivy
  :ensure t
  :demand t
  :custom
  (ivy-use-virtual-buffers t)
  (ivy-count-format "(%d/%d) ")
  (ivy-height 10)
  (ivy-initial-inputs-alist nil)
  (ivy-ignore-buffers '("\\`\\*" "\\` "))
  :config
  (ivy-mode 1))

(use-package counsel
  :ensure t
  :after ivy
  :custom
  (counsel-find-file-ignore-regexp
   "\\(?:\\`[#.]#\\|#\\'\\|~\\'||\\.(?:elc|pyc)\\'\\)")
  :config
  (counsel-mode 1))

(use-package swiper
  :ensure t
  :bind (("C-s" . swiper)))

;; ------------------------------------------------------------------
;; 6. LSP (Eglot) & Autocompletion
;; ------------------------------------------------------------------
(use-package company
  :ensure t
  :hook (prog-mode . company-mode)
  :custom
  (company-idle-delay 0.1)
  (company-minimum-prefix-length 1)
  (company-selection-wrap-around t)
  :config
  (global-company-mode 1))

(use-package eglot
  :ensure nil
  :hook ((c-mode c++-mode python-mode LaTeX-mode) . eglot-ensure)
  :custom
  (eglot-autoshutdown t)
  (eglot-sync-connect 0)
  :config
  (fset #'jsonrpc--log-event #'ignore)
  (add-to-list 'eglot-server-programs
	       '((tex-mode latex-mode LaTeX-mode) . ("texlab"))))

(use-package elec-pair
  :ensure nil
  :hook (prog-mode . electric-pair-mode))

;; ------------------------------------------------------------------
;; 7. Spell Checking
;; ------------------------------------------------------------------
(use-package ispell
  :ensure nil
  :defer t
  :custom
  (ispell-program-name (executable-find "hunspell"))
  (ispell-dictionary "pt_BR,en_US")
  :config
  (add-to-list 'ispell-dictionary-alist
               '("pt_BR" "[[:alpha:]]" "[^[:alpha:]]" "[']" nil nil nil utf-8))
  (ispell-set-spellchecker-params)
  (ispell-hunspell-add-multi-dic "pt_BR,en_US"))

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
  ;; Ensures functions are loaded before checking/installing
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

;; Matches the newer icon system used by doom-modeline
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

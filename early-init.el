;;; early-init.el --- Early initialization settings -*- lexical-binding: t; -*-

;; Increase garbage collection threshold during startup
(setq gc-cons-threshold (* 50 1000 1000))

;; Increase LSP communication buffer size
(setq read-process-output-max (* 1024 1024))

;; Suppress native compilation warnings
(setq native-comp-async-report-warnings-errors nil)
(setq site-run-file nil)

;; Disable visual UI elements before frame creation
(push '(menu-bar-lines . 0) default-frame-alist)
(push '(tool-bar-lines . 0) default-frame-alist)
(push '(vertical-scroll-bars) default-frame-alist)
(setq frame-inhibit-implied-resize t)

;; Disable startup screen
(setq inhibit-startup-screen t)

(provide 'early-init)
;;; early-init.el ends here

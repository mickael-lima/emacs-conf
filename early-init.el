;;; early-init.el --- Early initialization settings -*- lexical-binding: t; -*-

;; Increase GC threshold during startup (restored by gcmh in init.el)
(setq gc-cons-threshold most-positive-fixnum)

;; Increase LSP communication buffer size
(setq read-process-output-max (* 10 1024 1024))

;; Suppress native compilation warnings
(setq native-comp-async-report-warnings-errors 'silent)

;; Prefer newer source files over stale bytecode
(setq load-prefer-newer t)

;; Disable visual UI elements before frame creation
(push '(menu-bar-lines . 0) default-frame-alist)
(push '(tool-bar-lines . 0) default-frame-alist)
(push '(vertical-scroll-bars . nil) default-frame-alist)
(setq frame-inhibit-implied-resize t)

;; Disable startup screen
(setq inhibit-startup-screen t)

;; Speed up startup by disabling file-name-handler-alist temporarily
(defvar my/file-name-handler-alist file-name-handler-alist)
(setq file-name-handler-alist nil)
(add-hook 'emacs-startup-hook
          (lambda ()
            (setq file-name-handler-alist my/file-name-handler-alist)))

(provide 'early-init)
;;; early-init.el ends here

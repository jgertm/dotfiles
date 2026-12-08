;;; packages.el -*- lexical-binding: t; no-byte-compile: t; -*-

;; Keep non-file buffers (including Magit) on the theme's normal background.
(package! solaire-mode :disable t)

;; Doom's :os tty only declares kkp on Emacs 32+, yet loads it on older Emacs.
(when (< emacs-major-version 32)
  (package! kkp :pin "f6e9f8166995591a3ac1f62c79deebe93865ac49"))

;; The mirror contains the same commit pinned by Doom core.
(when-let* ((entry (assq 'gcmh doom-packages)))
  (setcdr entry (plist-put (cdr entry) :recipe '(:host github :repo "emacsmirror/gcmh"))))

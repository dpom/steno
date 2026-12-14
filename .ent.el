;;; .ent.el --- local ent config file -*- lexical-binding: t; -*-

;;; commentary:

;;; code:

;; project settings
(setq ent-project-home (file-name-directory (if load-file-name load-file-name buffer-file-name)))
(setq ent-project-name "steno")
(setq ent-clean-regexp "~$")
(setq ent-dirclean-regexp "__pycache__" )

(ent-load-default-tasks)

;; tasks

(task "style"
      :doc "check code"
      :action "bb style")

(task "format"
      :doc "format code"
      :action "bb format")

(task "kondo"
      :doc "lint with kondo"
      :action "bb kondo")

(task "tests"
      :doc "run tests"
      :action "bb test")

(task "corpus"
      :doc "Renormalize corpus"
      :action "bb app renormalize-corpus")

(task "ref"
      :doc "Make references"
      :action "bb app make-references")

(task "app"
      :doc "Run check application"
      :action "bb app check")

(provide '.ent)
;;; .ent.el ends here

;; local variables:
;; no-byte-compile: t
;; no-update-autoloads: t
;; end:

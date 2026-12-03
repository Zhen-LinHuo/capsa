;;; guix.scm — the environment the documentation build runs in.
;;;
;;; The lock is split in two, and each layer controls what it owns:
;;;
;;;   Guix  — the interpreter and the tool that manages the packages:
;;;           python, uv, make.  This file pins them.
;;;   uv    — the packages the build itself uses: mkdocs, the Material
;;;           theme, mike.  Those are pinned in uv.lock.
;;;
;;;   guix shell -m guix.scm -- make site        build both languages
;;;   guix shell -m guix.scm -- make site-deploy publish with mike
;;
;; UV_PYTHON_DOWNLOADS=never is set by the Makefile: uv must use the
;; interpreter Guix put on PATH, not fetch one of its own.

(specifications->manifest
 '("uv"
   "python"
   "make"))

;;; capsa/packages/sift.scm — a dialect-aware formatter and linter for Scheme
;;; Copyright © 2026 Zhen-Lin Huo <zhen-lin.huo@gmx.com>
;;;
;;; This file is part of Capsa.
;;;
;;; Capsa is free software; you can redistribute it and/or
;;; modify it under the terms of the GNU General Public License as published
;;; by the Free Software Foundation; either version 3 of the License, or (at
;;; your option) any later version.
;;;
;;; This file is distributed in the hope that it will be useful, but
;;; WITHOUT ANY WARRANTY; without even the implied warranty of
;;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU General
;;; Public License for more details.
;;;
;;; You should have received a copy of the GNU General Public License along
;;; with Capsa.  If not, see <https://www.gnu.org/licenses/>.

;;; Commentary:
;;;
;;; Why this package exists: Guix's 210 `guile-*' packages carry no Scheme
;;; linter at all, and `sift' is the only one that reads a file as a tree of
;;; forms.  It is packaged from our own fork rather than from upstream, for two
;;; reasons: the fork carries `--compiler', which is what makes `sift lint'
;;; answer a semantic question at all (see below), and upstream is a single
;;; author five weeks old, so pinning a commit we control is the difference
;;; between a package and a bet.
;;;
;;; The fork's one change: `compile-text/status' already ran the dialect's
;;; compiler for the language server, and nothing else used it.  `--compiler'
;;; puts it on `lint' and therefore on `ci', so a file with an unbound name or
;;; a wrong argument count is reported.  Off by default, because a compiler
;;; that is not installed is a deployment fact and not a finding.
;;;
;;; Full function, not the Guile corner of it.  The program probes for each
;;; dialect's compiler with `compiler-available?' and for `curl' and `tar' with
;;; `program-exists?', and skips what it cannot find.  This package therefore
;;; does NOT depend on guild, emacs, sbcl, csi or gosh: a user who installs the
;;; package and then installs SBCL gets Common Lisp diagnostics with no change
;;; here, and a user who installs neither is not made to carry them.  What the
;;; package does carry is what the program cannot start without: Guile, and a
;;; bash for the launcher's wrapper.
;;;
;;; Code:

(define-module (capsa packages sift)
  #:use-module (guix gexp)
  #:use-module (guix packages)
  #:use-module (guix build-system guile)
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module (gnu packages bash)
  #:use-module (gnu packages guile)
  #:use-module (capsa packages assets))  ; vendored-file

(define-public sift
  (package
    (name "sift")
    ;; The package's version names the fork; the program still reports `1.45.1',
    ;; which is upstream's number and travels in its VERSION file.  Two numbers,
    ;; two facts: which release of sift this is, and which revision of our patch
    ;; rides on it.  When PR #36 lands upstream this becomes the tag it lands in.
    (version "1.45.1-zlh.1")
    ;; Vendored rather than fetched, for the reason capsa/assets/sift/PROVENANCE
    ;; records: a build host had no working route to github.com, and the commit
    ;; is not in Guix's content-addressed cache, so every mirror answered 404.
    ;; The tree is our fork's — upstream v1.45.1 plus `--compiler' — minus the
    ;; CI badges, screenshots, tests and documentation that a build and a run
    ;; never read.
    (source
     (vendored-file (string-append "sift/sift-" version ".tar.gz")))
    (build-system guile-build-system)
    (arguments
     (list
      #:source-directory "src"
      #:phases
      #~(modify-phases %standard-phases
          (add-after 'install-documentation 'install-launcher
            (lambda _
              ;; The checkout's launcher adds the `src/' beside it to the load
              ;; path, which is right in a checkout and wrong in a store.  It is
              ;; installed exactly as written, and the wrapper below hands it
              ;; SIFT_LOAD_PATH, which the launcher already knows how to use —
              ;; so no substitution has to keep up with the launcher's wording.
              (let ((bin (string-append #$output "/bin")))
                (mkdir-p bin)
                (install-file "bin/sift" bin)
                (chmod (string-append bin "/sift") #o755))))
          (add-after 'patch-shebangs 'wrap-launcher
            (lambda _
              (let ((launcher (string-append #$output "/bin/sift"))
                    (site (string-append #$output "/share/guile/site/3.0"))
                    (ccache (string-append #$output
                                           "/lib/guile/3.0/site-ccache")))
                (wrap-program launcher
                              #:sh (string-append #$bash-minimal "/bin/bash")
                              ;; The launcher execs `guile', so the store's Guile
                              ;; has to be on PATH; a user's own Guile may be a
                              ;; different version than the bytecode was built
                              ;; for.
                              `("PATH" ":" prefix
                                (,(string-append #$guile-3.0 "/bin")))
                              `("SIFT_LOAD_PATH" ":" =
                                (,site))
                              ;; The compiled modules live in a directory of
                              ;; their own, so Guile has to be told: without it
                              ;; every run recompiles sift into the user's cache
                              ;; first.
                              `("GUILE_LOAD_COMPILED_PATH" ":" prefix
                                (,ccache)))))))))
    (native-inputs (list guile-3.0))
    (inputs (list bash-minimal guile-3.0))
    (home-page "https://github.com/jjba23/sift")
    (synopsis "Dialect-aware formatter and linter for Scheme, Emacs Lisp and Common Lisp")
    (description
     "sift formats and lints Scheme, Emacs Lisp and Common Lisp without losing a
byte: it reads every comment, blank line and reader prefix as a node of its
own, so formatting is reversible and idempotent, and its checkers are
documented, independently testable and aware of which dialect they are looking
at.  It speaks the shapes an editor and a pipeline need — a compile-style line,
JSON, SARIF, GitHub annotations, and a language server.

This is the project's fork, which adds @option{--compiler} to @command{sift lint}
and @command{sift ci}: the dialect's own compiler is asked what it makes of the
file, and an unbound name or a wrong argument count is reported as a finding.
Each dialect's compiler is used when it is on @env{PATH} and skipped when it is
not, so installing SBCL adds Common Lisp diagnostics without reinstalling sift.")
    (license license:expat)))

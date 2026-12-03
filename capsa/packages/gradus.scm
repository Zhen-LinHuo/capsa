;;; capsa/packages/gradus.scm — Gradus, a declarative installer for GNU Guix System.
;;; Copyright © 2026 Zhen-Lin Huo <zhen-lin.huo@gmx.com>
;;;
;;; This file is part of Capsa.

;; Gradus is a program, not a library: the package installs its tree under
;; share/gradus and a launcher whose paths are the store's, so the same output
;; works from a profile, from a live medium, and from `guix shell`.

(define-module (capsa packages gradus)
  #:use-module (guix gexp)
  #:use-module (guix packages)
  #:use-module (guix git-download)
  #:use-module (guix build-system trivial)
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module (srfi srfi-1)             ;filter-map, map
  #:use-module (srfi srfi-2)             ;and-let*
  #:use-module (srfi srfi-13)            ;string-prefix?
  #:use-module (gnu packages base)       ;coreutils
  #:use-module (gnu packages bash)
  #:use-module (gnu packages cryptsetup)
  #:use-module (gnu packages disk)       ;parted, dosfstools
  #:use-module (gnu packages guile-xyz)  ;guile-ncurses
  #:use-module (gnu packages linux)      ;e2fsprogs, xfsprogs, btrfs-progs, lvm2, util-linux, eudev
  #:use-module (gnu packages package-management))

;; The Guile that `guix' itself runs on.  Compiled bytecode (`.go') is
;; version-specific: launching gradus with any other Guile makes it reject
;; every pre-compiled module and recompile Guix's whole package registry from
;; source — minutes on the first run, and again on a medium with no writable
;; home to cache it in.
(define guix-guile
  (and-let* ((entry (assoc "guile" (package-inputs guix)))
             (pkg (and (pair? (cdr entry)) (cadr entry)))
             ((package? pkg)))
    pkg))

;; The Guile libraries whose modules `guix' imports, taken from guix's whole
;; input closure rather than written out here: a direct-inputs list silently
;; misses the transitive ones (guile-bytestructures), and the first module
;; that needs one fails to load — which surfaces much later as an unbound
;; variable in unrelated code.  The `package?' test drops the entries that
;; are sources rather than packages (the guile-2.0.9 tarball).
(define guix-guile-libs
  (filter-map (lambda (entry)
                (and (pair? (cdr entry))
                     (package? (cadr entry))
                     (let ((name (car entry)))
                       (and (or (string-prefix? "guile-" name)
                                (string=? name "disarchive"))
                            (cadr entry)))))
              (package-transitive-inputs guix)))

;; The programs the installer runs against a disk.  A live medium already has
;; them; a machine where `guix install gradus' put gradus does not, and the
;; first partitioning command would fail with "command not found" halfway
;; through writing a disk.
(define install-tools
  (list coreutils bash parted e2fsprogs dosfstools xfsprogs btrfs-progs
        cryptsetup lvm2 util-linux eudev))

(define (lib-scm pkg) (file-append pkg "/share/guile/site/3.0"))
(define (lib-cc pkg) (file-append pkg "/lib/guile/3.0/site-ccache"))
(define (bin-dir pkg) (file-append pkg "/bin"))

(define guix-lib-scms (map lib-scm guix-guile-libs))
(define guix-lib-ccs (map lib-cc guix-guile-libs))
(define install-tool-dirs (map bin-dir install-tools))
(define ncurses-scm (lib-scm guile-ncurses))
(define ncurses-cc (lib-cc guile-ncurses))
(define guix-scm (lib-scm guix))
(define guix-cc (lib-cc guix))

(define-public gradus
  (package
    (name "gradus")
    (version "0.5.0")
    (source (origin
              (method git-fetch)
              (uri (git-reference
                    (url "https://github.com/Zhen-LinHuo/gradus")
                    (commit "4fa72162e4dbc38a4f94408549802d2a39492ea4")))
              (file-name (git-file-name name version))
              (sha256 (base32
                       "0idzi9nm67qj7rsqfnis4qqzg6s222j8xf9x11py9x9w4ndwnr11"))))
    (build-system trivial-build-system)
    (arguments
     (list
      #:modules '((guix build utils))
      #:builder
      #~(begin
          (use-modules (guix build utils))
          ;; letrec*, not let*: `join' is used by the bindings below and refers
          ;; to itself, and a let* init expression cannot see its own name.
          (letrec* ((out %output)
                 (source (assoc-ref %build-inputs "source"))
                 (share (string-append out "/share/gradus"))
                 ;; Written out rather than left to string-join so the build
                 ;; does not import SRFI modules from the host.
                 (join (lambda (sep dirs)
                          (cond ((null? dirs) "")
                                ((null? (cdr dirs)) (car dirs))
                                (else (string-append (car dirs) sep
                                                     (join sep (cdr dirs)))))))
                 ;; The installer's own modules first, then the libraries guix
                 ;; needs, each with its sources and its bytecode: sources
                 ;; first so a fix ships without rebuilding the bytecode.
                 (load-path (join ":"
                                  (list share #$ncurses-scm #$guix-scm
                                        #$@guix-lib-scms)))
                 (compiled-path (join ":"
                                      (list share #$ncurses-cc #$guix-cc
                                            #$@guix-lib-ccs)))
                 (tool-path (join ":"
                                  (list (string-append #$guix "/bin")
                                        #$@install-tool-dirs))))
            (mkdir-p share)
            ;; What the installer reads at run time: its modules and web
            ;; assets, and the package-group manifests they expand.
            (for-each (lambda (item)
                        (copy-recursively (string-append source "/" item)
                                          (string-append share "/" item)))
                      (list "bin" "gradus" "manifests"))
            ;; gradus/version.scm reads VERSION beside the tree root; without
            ;; it the installer reports 0.0.0-unknown, which is the one thing
            ;; a provenance must never do.
            (copy-file (string-append source "/VERSION")
                       (string-append share "/VERSION"))
            (mkdir-p (string-append out "/bin"))
            (call-with-output-file (string-append out "/bin/gradus")
              (lambda (port)
                (display
                 (string-append
                  "#!/bin/sh\n"
                  "# Gradus launcher.  The store paths are baked in, so this\n"
                  "# works from any profile without knowing where it lives.\n"
                  "export PATH=\"" tool-path ":$PATH\"\n"
                  "export GUILE_LOAD_PATH=\"" load-path
                  "${GUILE_LOAD_PATH:+:$GUILE_LOAD_PATH}\"\n"
                  "export GUILE_LOAD_COMPILED_PATH=\"" compiled-path
                  "${GUILE_LOAD_COMPILED_PATH:+:$GUILE_LOAD_COMPILED_PATH}\"\n"
                  "export GRADUS_WEB_ROOT=\"" share "/gradus/web\"\n"
                  "exec " #$guix-guile "/bin/guile -L \"" share "\" -s \""
                  share "/gradus/script.scm\" \"$@\"\n")
                 port)))
            (chmod (string-append out "/bin/gradus") #o755)))))
    (inputs (list bash coreutils cryptsetup dosfstools e2fsprogs eudev
                  guile-ncurses guix lvm2 parted util-linux xfsprogs
                  btrfs-progs))
    (home-page "https://github.com/Zhen-LinHuo/gradus")
    (synopsis "Declarative installer for GNU Guix System")
    (description
     "Gradus drives an installation — disks, network, bootloader, users —
and produces a complete, human-readable operating-system declaration as
its artefact: the machine is installed from that file, and the file is
kept on the machine afterwards.  A web front end serves a browser over
the LAN and a console wizard is the fallback; an answer file drives it
unattended.")
    (license license:gpl3+)))

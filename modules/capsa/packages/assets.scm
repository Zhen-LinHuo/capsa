;;; capsa/packages/assets.scm — locate a file that ships with this repository
;;; Copyright © 2026 Zhen-Lin Huo <zhen-lin.huo@gmx.com>
;;;
;;; This file is part of Capsa.
;;;
;;; Shared helpers every package here leans on: the vendored-asset resolver,
;;; the GitHub mirror list used where github.com is unreachable, and the
;;; geodata lookup.  They live in one file so a package that needs two of them
;;; imports one module rather than three, and so the mirror policy has a single
;;; place to be stated.

;;; Shared helper: locate a file that ships with this repository.
;;;
;;; Assets are vendored binaries and keys.  They must be reachable from a build
;;; that has no network, which means the package definitions have to find them
;;; relative to the module tree rather than to the caller's working directory.
;;;
;;; SPDX-License-Identifier: GPL-3.0-or-later

(define-module (capsa packages assets)
  #:use-module (guix gexp)
  #:export (asset-directory
            vendored-file
            github-release
            geodata-path))

(define (module-directory relative)
  "Directory holding RELATIVE, looked up on %load-path.

current-filename is not usable here: under `guix system' it is #f inside a macro
transformer, and inside compiled code it points into the compilation cache, where
no sibling assets exist.  %load-path is the one thing the caller sets for us, so
the module is located by walking it."
  (let loop ((dirs %load-path))
    (cond ((null? dirs) (error "cannot locate module file" relative))
          ((file-exists? (string-append (car dirs) "/" relative))
           (dirname (string-append (car dirs) "/" relative)))
          (else (loop (cdr dirs))))))

(define (asset-directory)
  "Absolute path of modules/capsa/assets."
  (canonicalize-path
   (string-append (module-directory "capsa/packages/assets.scm") "/../assets")))

(define (vendored-file relative)
  "The asset at RELATIVE, as a gexp input."
  (local-file (string-append (asset-directory) "/" relative)
              (basename relative)))

;;; GitHub release asset, mirrored first.
;;;
;;; Measured from a campus network: github.com FAILED outright while
;;; gh-proxy.com answered 200 at 121 KB/s — and Guix's own http-fetch then
;;; stalled for 28 minutes at 128 KB instead of failing over by itself, so the
;;; mirror has to LEAD or the fallback is never reached.  `url-fetch' walks
;;; this list until one source succeeds, and every origin pins a sha256, so a
;;; hostile or corrupt mirror fails the build rather than shipping tampered
;;; bytes.
(define (github-release path)
  "Alternate URLs for the GitHub release asset at PATH: mirror first, upstream second."
  (list (string-append "https://gh-proxy.com/https://github.com/" path)
        (string-append "https://github.com/" path)))

;;; Vendored geodata lookup.
;;;
;;; GeoSite/GeoIP databases ship with the repository rather than being
;;; provisioned per build host.  They are data like `assets/' already is:
;;; the package version + content hash pin the derivation, and a build from a
;;; clean checkout must produce the same store path, which a host-local file
;;; cannot promise -- a fresh machine without `scripts/fetch-geodata.sh' run
;;; could not even *load* the module.  Located through %load-path like
;;; asset-directory, so the answer does not depend on the caller's working
;;; directory or on the channel being consumed from a checkout rather than from
;;; the store.
(define (geodata-directory)
  "Absolute path of modules/capsa/assets/geodata."
  (canonicalize-path
   (string-append (module-directory "capsa/packages/assets.scm") "/../assets/geodata")))

(define (geodata-path file)
  (let ((path (string-append (geodata-directory) "/" file)))
    (unless (file-exists? path)
      (error (string-append "geodata not found: " path)))
    path))

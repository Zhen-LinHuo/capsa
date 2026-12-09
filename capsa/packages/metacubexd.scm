;;; capsa/packages/metacubexd.scm — static web dashboard for a mihomo/Clash core
;;; Copyright © 2026 Zhen-Lin Huo <zhen-lin.huo@gmx.com>
;;;
;;; This file is part of Capsa.
;;;
;;; The panel the core itself serves at /ui once external-ui points at it.  It
;;; is a bundle of files with no daemon, port or unit of its own, which is why
;;; it is a package and not part of a service definition.  Fetched through the
;;; GitHub mirror list: the tarball is a static release asset, so a hostile
;;; mirror fails the sha256 rather than shipping tampered bytes.

(define-module (capsa packages metacubexd)
  #:use-module (guix download)
  #:use-module (guix gexp)
  #:use-module (guix packages)
  #:use-module (guix build-system trivial)
  #:use-module (gnu packages base)               ; tar
  #:use-module (gnu packages compression)        ; gzip
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module (capsa packages assets))

(define-public metacubexd
  (package
    (name "metacubexd")
    (version "1.278.0")
    (source
     (origin
       (method url-fetch)
       (uri (github-release
             (string-append "MetaCubeX/metacubexd/releases/download/v"
                            version "/compressed-dist.tgz")))
       (sha256
        (base32 "1a4w3mfyw137fr52c87rvlhrn53dxz79frnma1m85p1kq195kky3"))
       (file-name (string-append name "-" version ".tgz"))))
    (build-system trivial-build-system)
    (arguments
     (list
      #:modules '((guix build utils))
      #:builder
      #~(begin
          (use-modules (guix build utils))
          (let* ((out (assoc-ref %outputs "out"))
                 (src (assoc-ref %build-inputs "source"))
                 ;; Absolute path: tar's child exec of the decompressor does not
                 ;; inherit a PATH that has gzip on it, and exits 2.
                 (tar (string-append (assoc-ref %build-inputs "tar") "/bin/tar"))
                 (dest (string-append out "/share/metacubexd")))
            ;; The archive is flat and ./-prefixed (`./index.html', `./_nuxt/'),
            ;; with no single top-level directory to strip, so it is unpacked
            ;; straight into the destination instead of through `strip-store'.
            (mkdir-p dest)
            (invoke tar "xf" src "-C" dest "--use-compress-program"
                    (string-append (assoc-ref %build-inputs "gzip") "/bin/gzip"))))))
    (inputs (list tar gzip))
    (synopsis "Web dashboard for a mihomo/Clash core")
    (description
     "MetaCubeXD is a static control panel for a mihomo (Clash.Meta) core: proxy
group selection, live connections, rules, logs and traffic graphs.

It is a bundle of files, not a program.  The mihomo core serves the directory
itself when its @code{external-ui} key points at one, so the panel is reachable
only through the core's own listener — loopback by default — and no second
daemon, port or service unit is involved.")
    (home-page "https://github.com/MetaCubeX/metacubexd")
    (license license:expat)))

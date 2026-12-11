;;; capsa/packages/netbird.scm — WireGuard-based overlay network client (static release)
;;; Copyright © 2026 Zhen-Lin Huo <zhen-lin.huo@gmx.com>
;;;
;;; This file is part of Capsa.
;;;
;;; One of the three overlay transports this channel wires as P0/P1/P2
;;; (NetBird → EasyTier → ZeroTier).  Go and CGO-free, so the upstream static
;;; release is used: a source build would drag the whole Go toolchain in.
;;; Vendored so the medium builds with no route to github.com.
;;; 
;;; None of these packages carries configuration.  Overlay membership is
;;; *credentials* (setup keys, network ids, shared secrets) and belongs to the
;;; provisioning step, never to the store.

(define-module (capsa packages netbird)
  #:use-module (guix download)
  #:use-module (guix gexp)
  #:use-module (guix packages)
  #:use-module (guix build-system trivial)
  #:use-module (gnu packages base)                ; tar
  #:use-module (gnu packages compression)         ; gzip, unzip
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module (capsa packages assets))

(define-public netbird
  (package
    (name "netbird")
    (version "0.81.4")
    (source
     (vendored-file (string-append
                     "netbird/netbird_" version "_linux_amd64.tar.gz")))
    (build-system trivial-build-system)
    (arguments
     (list
      #:modules '((guix build utils))
      #:builder
      #~(begin
          (use-modules (guix build utils))
          (let* ((out  (assoc-ref %outputs "out"))
                 (src  (assoc-ref %build-inputs "source"))
                 (tar  (string-append (assoc-ref %build-inputs "tar") "/bin/tar"))
                 (gz   (string-append (assoc-ref %build-inputs "gzip") "/bin/gzip"))
                 (work (string-append out "/extract")))
            (mkdir-p work)
            (mkdir-p (string-append out "/bin"))
            (copy-file src (string-append out "/nb.tar.gz"))
            ;; tar shells out to gzip via PATH, which the build sandbox does not
            ;; provide: decompress explicitly, then untar the plain archive.
            (invoke gz "-d" (string-append out "/nb.tar.gz"))
            (invoke tar "xf" (string-append out "/nb.tar") "-C" work)
            (install-file (string-append work "/netbird")
                          (string-append out "/bin"))
            (chmod (string-append out "/bin/netbird") #o555)
            (delete-file-recursively work)
            (delete-file (string-append out "/nb.tar"))))))
    (native-inputs (list tar gzip))
    (home-page "https://netbird.io")
    (synopsis "WireGuard-based overlay network client (static release)")
    (description
     "NetBird is a peer-to-peer overlay built on WireGuard with SSO-backed
identity.  This package ships the upstream static client binary; the daemon
and its state live in the host layer.")
    (license license:agpl3)))

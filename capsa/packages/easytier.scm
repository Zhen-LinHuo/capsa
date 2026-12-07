;;; capsa/packages/easytier.scm — decentralised mesh VPN client (static build of our fork)
;;; Copyright © 2026 Zhen-Lin Huo <zhen-lin.huo@gmx.com>
;;;
;;; This file is part of Capsa.
;;;
;;; The P1 overlay.  Rust: a source build needs cargo and crates.io, neither
;;; reachable from the build sandbox, and this is OUR fork
;;; (2.7.1-alrcatraz.1) so no public mirror carries it — the bytes are
;;; vendored into assets/ for that reason as much as for the network.
;;; 
;;; Carries no configuration, for the same reason as netbird.

(define-module (capsa packages easytier)
  #:use-module (guix download)
  #:use-module (guix gexp)
  #:use-module (guix packages)
  #:use-module (guix build-system trivial)
  #:use-module (gnu packages base)                ; tar
  #:use-module (gnu packages compression)         ; gzip, unzip
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module (capsa packages assets))

(define-public easytier
  ;; Our fork, not upstream: the MagicDNS and domain handling the appliance
  ;; needs lives there (assets/easytier/PROVENANCE records the tag and patches).
  ;; Vendored as a tarball because the medium must build this where github.com
  ;; is unreachable — a fixed-output download would fail at the rack, not at
  ;; build time.
  (package
    (name "easytier")
    (version "2.7.1-alrcatraz.1")
    (source (vendored-file
             "easytier/easytier-2.7.1-alrcatraz.1-linux-x86_64.tar.gz"))
    (build-system trivial-build-system)
    (arguments
     (list
      #:modules '((guix build utils))
      #:builder
      #~(begin
          (use-modules (guix build utils))
          ;; `tar' looks for gzip on PATH, not among its inputs.
          (setenv "PATH"
                  (string-append (assoc-ref %build-inputs "gzip") "/bin:"
                                 (assoc-ref %build-inputs "tar") "/bin:"
                                 (getenv "PATH")))
          (let* ((out  (assoc-ref %outputs "out"))
                 (src  (assoc-ref %build-inputs "source"))
                 (work (string-append out "/extract")))
            (mkdir-p work)
            (mkdir-p (string-append out "/bin"))
            (invoke "tar" "xzf" src "-C" work)
            (for-each
             (lambda (b)
               (let ((f (string-append work "/" b)))
                 (when (file-exists? f)
                   (install-file f (string-append out "/bin"))
                   (chmod (string-append out "/bin/" b) #o555))))
             '("easytier-core" "easytier-cli"
               "easytier-web" "easytier-web-embed"))
            (install-file (string-append work "/PROVENANCE")
                          (string-append out "/share/doc/easytier"))
            (install-file (string-append work "/LICENSE")
                          (string-append out "/share/doc/easytier"))
            (delete-file-recursively work)))))
    (native-inputs (list tar gzip))
    (home-page "https://github.com/EasyTier/EasyTier")
    (synopsis "Decentralised mesh VPN client (static build from our fork)")
    (description
     "EasyTier builds a peer-to-peer mesh over TCP/UDP/QUIC/WebSocket with
WireGuard-based encryption.  This package ships the full four-piece set
(easytier-core, easytier-cli, easytier-web, easytier-web-embed) built from the
fork tag that carries the MagicDNS and domain-handling fixes the appliance
relies on; the tarball is vendored so the build needs no network.  The web
variants are installed for on-demand use — only easytier-core is started by
default.")
    (license license:lgpl3)))

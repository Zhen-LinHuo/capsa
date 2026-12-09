;;; capsa/packages/dnsproxy.scm — DoH/DoH3 forwarder
;;; Copyright © 2026 Zhen-Lin Huo <zhen-lin.huo@gmx.com>
;;;
;;; This file is part of Capsa.
;;;
;;; resolved and unbound speak DoT only, so encrypted DNS over DoH with HTTP/3
;;; needs a forwarder they do not provide.  Vendored: the build host has no
;;; reliable route to github.com.

(define-module (capsa packages dnsproxy)
  #:use-module (guix download)
  #:use-module (guix gexp)
  #:use-module (guix packages)
  #:use-module (guix build-system trivial)
  #:use-module (gnu packages base)               ; tar
  #:use-module (gnu packages compression)        ; gzip
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module (capsa packages assets))

(define-public dnsproxy
  (package
    (name "dnsproxy")
    (version "0.86.0")
    (source
     (vendored-file (string-append
                     "dnsproxy/dnsproxy-linux-amd64-v" version ".tar.gz")))
    (build-system trivial-build-system)
    (arguments
     (list
      #:modules '((guix build utils))
      #:builder
      #~(begin
          (use-modules (guix build utils))
          (let ((out  (assoc-ref %outputs "out"))
                (src  (assoc-ref %build-inputs "source"))
                (tar  (string-append (assoc-ref %build-inputs "tar") "/bin/tar"))
                (gzip (string-append (assoc-ref %build-inputs "gzip") "/bin/gzip")))
            ;; The archive is rooted at ./linux-amd64/ (binary, LICENSE,
            ;; README.md, config.dist.yaml), so extract and install from there
            ;; rather than assuming a flat layout.
            ;; `tar xzf` fails here: the sandbox PATH does not carry gzip, so
            ;; tar's child exec of the decompressor exits 2.  Hand tar the
            ;; absolute path instead of relying on PATH.
            (invoke tar "xf" src "--use-compress-program" gzip)
            (mkdir-p (string-append out "/bin"))
            (install-file "linux-amd64/dnsproxy" (string-append out "/bin"))
            (chmod (string-append out "/bin/dnsproxy") #o755)
            (let ((doc (string-append out "/share/doc/dnsproxy")))
              (for-each (lambda (f)
                          (when (file-exists? f)
                            (install-file f doc)))
                        '("linux-amd64/LICENSE"
                          "linux-amd64/README.md"
                          "linux-amd64/config.dist.yaml")))))))
    (inputs (list tar gzip))
    (synopsis "DNS proxy with DoH, DoH3, DoQ, DoT and DNSCrypt upstreams")
    (description
     "dnsproxy is a forwarding resolver for a single host or a LAN: it accepts
plain DNS on a local address and forwards to upstreams that speak DNS-over-HTTPS
(HTTP/2 and HTTP/3), DNS-over-QUIC, DNS-over-TLS or DNSCrypt, with response
caching.

One instance per host acts as the encrypted upstream for
systemd-resolved: resolved keeps authoritative per-link DNS for the SD-WAN
overlay zones, and every other query is forwarded here so that no plaintext or
ISP-supplied resolver is ever reached.")
    (license license:asl2.0)
    (home-page "https://github.com/AdguardTeam/dnsproxy")))

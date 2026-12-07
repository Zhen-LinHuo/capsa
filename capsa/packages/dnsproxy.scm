;;; Package layer: proxy — proxy cores, the data-plane relays we build, and the
;;; operator's window into the core.
;;;
;;; Layer policy (README/AGENTS): a package enters here only when the upstream
;;; channels (guix + nonguix) cannot supply an acceptable form of it.  None of
;;; the packages below exist in either channel.
;;;
;;; mihomo    — rule-based proxy/tunnel core with zone-based routing.
;;; dnsproxy  — DoH/DoH3 forwarder.  Needed because resolved and unbound only
;;;             speak DoT, so this deployment uses encrypted DNS over DoH with
;;;             HTTP/3 where the resolver offers it.
;;; geodata   — GeoSite/GeoIP databases (build-host local-file, see below).
;;; metacubexd(+launcher) — the static web console the core itself serves at
;;;             /ui.  It lives HERE, next to mihomo, because it is mihomo's
;;;             own UI: the service hook that consumes it (`mihomo-ui' in
;;;             templates/services/egress.scm) is in this repo, so keeping the
;;;             bundle beside its consumer is what makes that hook usable
;;;             without a second channel.  It carries no site fact — a static
;;;             bundle from a public release URL — so it is safe in the public
;;;             tier.  (It previously sat in astra-guix/my-pkgs; moved here
;;;             2026-11-30 to end the same-domain-two-repos split.)
;;;
;;; What does NOT belong here: the OS network stack (services, DNS topology,
;;; interface wiring).  That is host-layer material and lives in common/ +
;;; profiles/, per docs/design.md.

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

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

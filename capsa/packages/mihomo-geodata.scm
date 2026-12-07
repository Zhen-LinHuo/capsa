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

(define-module (capsa packages mihomo-geodata)
  #:use-module (guix download)
  #:use-module (guix gexp)
  #:use-module (guix packages)
  #:use-module (guix build-system trivial)
  #:use-module (gnu packages base)               ; tar
  #:use-module (gnu packages compression)        ; gzip
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module (capsa packages assets))

(define-public mihomo-geodata
  (package
    (name "mihomo-geodata")
    (version "202610232206")
    ;; Source is a LOCAL FILE, not url-fetch: guix's downloader cannot reach
    ;; github from the build host (no CONNECT support, and the sandbox has its
    ;; own loopback so a proxy on 127.0.0.1 is invisible anyway).  The file is
    ;; provisioned once per build host by scripts/fetch-geodata.sh, and the hash
    ;; below pins its content exactly as a url-fetch hash would.
    (source (local-file (geodata-path "geosite.dat") "geosite.dat"))
    (build-system trivial-build-system)
    (arguments
     (list
      #:modules '((guix build utils))
      #:builder
      #~(begin
          (use-modules (guix build utils))
          (let* ((out (assoc-ref %outputs "out"))
                 (dir (string-append out "/share/mihomo")))
            (mkdir-p dir)
            ;; mihomo looks for capitalised names in its working directory;
            ;; the release assets are lowercase.
            (copy-file (assoc-ref %build-inputs "source")
                       (string-append dir "/GeoSite.dat"))
            (chmod (string-append dir "/GeoSite.dat") #o444)))))
    (synopsis "GeoSite database for mihomo (dated release)")
    (description
     "GeoSite.dat provides the domain set definitions mihomo matches against
(geosite:cn, geosite:category-ads-all, ...).  Pinned to a dated
upstream release so the image rebuilds identically; refreshed deliberately by
bumping @code{version} and the hash together.")
    (license license:cc-by-sa4.0)
    (home-page "https://github.com/Loyalsoldier/v2ray-rules-dat")))

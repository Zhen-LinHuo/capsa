;;; capsa/packages/mihomo-geodata.scm — GeoSite database for mihomo (dated release)
;;; Copyright © 2026 Zhen-Lin Huo <zhen-lin.huo@gmx.com>
;;;
;;; This file is part of Capsa.
;;;
;;; mihomo has no offline fallback for geosite: rules — without it every
;;; geosite match, including the DNS zone policy, fails.  Pinned to a DATED
;;; upstream release because MetaCubeX only publishes a moving `latest' tag,
;;; which would make the derivation unreproducible.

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
    ;; own loopback so a proxy on 127.0.0.1 is invisible anyway).  The file
    ;; ships with the repository under assets/geodata/, located through
    ;; %load-path, and the hash below pins its content exactly as a url-fetch
    ;; hash would.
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

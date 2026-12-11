;;; capsa/packages/mihomo-geoip.scm — GeoIP database for mihomo (dated release)
;;; Copyright © 2026 Zhen-Lin Huo <zhen-lin.huo@gmx.com>
;;;
;;; This file is part of Capsa.
;;;
;;; What mihomo matches GEOIP rules against when geoip-mode is on, and what the
;;; DNS fallback filter consults to tell an in-zone answer from an out-of-zone
;;; one.  Dated release, for the same reproducibility reason as GeoSite.

(define-module (capsa packages mihomo-geoip)
  #:use-module (guix download)
  #:use-module (guix gexp)
  #:use-module (guix packages)
  #:use-module (guix build-system trivial)
  #:use-module (gnu packages base)               ; tar
  #:use-module (gnu packages compression)        ; gzip
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module (capsa packages assets))

(define-public mihomo-geoip
  (package
    (name "mihomo-geoip")
    (version "202610232206")
    (source (local-file (geodata-path "geoip.dat") "geoip.dat"))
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
            (copy-file (assoc-ref %build-inputs "source")
                       (string-append dir "/GeoIP.dat"))
            (chmod (string-append dir "/GeoIP.dat") #o444)))))
    (synopsis "GeoIP database for mihomo (dated release)")
    (description
     "GeoIP.dat is what mihomo matches for GEOIP rules when @code{geodata-mode}
is enabled, and what the DNS fallback filter consults to tell an in-zone answer
from an out-of-zone one.")
    (license license:cc-by-sa4.0)
    (home-page "https://github.com/Loyalsoldier/v2ray-rules-dat")))

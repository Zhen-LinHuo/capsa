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

(define-module (capsa packages metacubexd-launcher)
  #:use-module (guix download)
  #:use-module (guix gexp)
  #:use-module (guix packages)
  #:use-module (guix build-system trivial)
  #:use-module (gnu packages base)               ; tar
  #:use-module (gnu packages compression)        ; gzip
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module (capsa packages assets)
  ;; Uses `metacubexd' for version and home-page.
  #:use-module (capsa packages metacubexd))

(define-public metacubexd-launcher
  (package
    (name "metacubexd-launcher")
    (version (package-version metacubexd))
    (source #f)
    (build-system trivial-build-system)
    (arguments
     (list
      #:modules '((guix build utils))
      #:builder
      #~(begin
          (use-modules (guix build utils))
          (let* ((out  (assoc-ref %outputs "out"))
                 (apps (string-append out "/share/applications")))
            (mkdir-p apps)
            (call-with-output-file
                (string-append apps "/metacubexd.desktop")
              (lambda (port)
                (display "[Desktop Entry]
Type=Application
Name=Proxy Control
Comment=Open the mihomo web dashboard
Exec=xdg-open http://127.0.0.1:9090/ui/
Icon=network-vpn
Terminal=false
Categories=Network;
Keywords=proxy;clash;mihomo;dashboard;
" port)))))))
    (synopsis "Desktop entry that opens the mihomo dashboard")
    (description
     "A desktop entry pointing the browser at the mihomo core's @code{/ui}
dashboard.  It launches nothing itself: the core already serves the panel when
configured with @code{external-ui}, so this only saves the operator from typing
a loopback URL.")
    (home-page (package-home-page metacubexd))
    ;; The entry is data, not a derivative of the dashboard's code.
    (license license:cc0)))

;;; capsa/packages/metacubexd-launcher.scm — desktop entry that opens the mihomo dashboard
;;; Copyright © 2026 Zhen-Lin Huo <zhen-lin.huo@gmx.com>
;;;
;;; This file is part of Capsa.
;;;
;;; Kept next to the bundle it opens: a profile installing metacubexd usually
;;; wants a way to reach it that does not involve typing a loopback URL.  No
;;; wrapper script — xdg-open is in every desktop closure and the entry is a
;;; single URL, so a shell round-trip would buy nothing.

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

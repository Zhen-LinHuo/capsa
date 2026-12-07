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

(define-module (capsa packages mihomo)
  #:use-module (guix download)
  #:use-module (guix gexp)
  #:use-module (guix packages)
  #:use-module (guix build-system trivial)
  #:use-module (gnu packages base)               ; tar
  #:use-module (gnu packages compression)        ; gzip
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module (capsa packages assets))

(define-public mihomo
  (package
    (name "mihomo")
    (version "1.19.33")
    (source
     (origin
       ;; The `-v1-` asset is the baseline x86-64 build; `-compatible-` targets
       ;; CPUs older than x86-64-v1 and is slower on the appliances this targets, while
       ;; the unqualified asset is tuned to the builder's CPU and can SIGILL
       ;; elsewhere.  Declared here rather than inferred from uname.
       (method url-fetch)
       (uri (github-release
             (string-append "MetaCubeX/mihomo/releases/download/v"
                            version "/mihomo-linux-amd64-v1-v" version ".gz")))
       (sha256
        (base32 "096m5bq9b1xrianc9f23v2qchrg9wjvvlmh1l0xqasyw5xxjxjcf"))))
    (build-system trivial-build-system)
    (arguments
     (list
      #:modules '((guix build utils))
      #:builder
      #~(begin
          (use-modules (guix build utils))
          (let ((out  (assoc-ref %outputs "out"))
                (gz   (assoc-ref %build-inputs "source"))
                (gzip (string-append (assoc-ref %build-inputs "gzip") "/bin/gzip")))
            (mkdir-p (string-append out "/bin"))
            ;; gzip only decompresses files, not stdin: copy the archive under a
            ;; .gz name inside the output, expand it there, then drop the copy.
            ;; `gunzip -c > file' would need shell redirection, which `invoke'
            ;; deliberately does not provide.
            (copy-file gz (string-append out "/bin/mihomo.gz"))
            (invoke gzip "-d" (string-append out "/bin/mihomo.gz"))
            (chmod (string-append out "/bin/mihomo") #o755)))))
    (inputs (list gzip))
    (synopsis "Rule-based proxy / tunnel core (meta fork of Clash)")
    (description
     "Mihomo is a proxy core that routes traffic by rule: domain suffixes, IP
ranges, process names and geo databases feed policy groups, and the daemon
supplies a mixed HTTP/SOCKS listener plus an external controller API.  It is
the engine that performs the zone-based routing in this template.

Packaged from the upstream static release: no DNS or compiler work is required,
and the sha256 above is what pins behaviour.")
    ;; GPL-3.0-only: the mihomo source is GPLv3, unlike the MIT-licensed Clash
    ;; lineage it forked from.
    (license license:gpl3)
    (home-page "https://github.com/MetaCubeX/mihomo")))

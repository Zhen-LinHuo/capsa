;;; modules/capsa/services/substitutes.scm — where binaries come from.
;;;
;;; The appliance runs the non-libre kernel from nonguix.  If the nonguix
;;; substitute server is not listed AND its signing key is not authorised,
;;; `guix system init' finds no binary for the kernel and compiles Linux from
;;; source on the target machine — a 3 GB install dies with the OOM killer long
;;; before it finishes, and a real machine just sits there for hours.
;;;
;;; So the list and the key travel together, in one place, and every medium and
;;; every installed system uses this one definition.
;;;
;;; Site policy (an internal cache in front of these) belongs in the site layer
;;; that wraps the appliance, not here.
;;;
;;; SPDX-License-Identifier: GPL-3.0-or-later

(define-module (capsa services substitutes)
  #:use-module (guix gexp)
  ;; Vendored assets and the mirror helper now live in the capsa channel.
  #:use-module (capsa packages assets)
  #:use-module (gnu services)
  #:use-module (gnu services base)
  #:export (%public-substitute-urls
            %appliance-substitute-urls
            substitute-urls-from-env
            nonguix-signing-key
            authorised-substitute-keys))

(define %public-substitute-urls
  ;; The PUBLIC baseline every Guix machine in the fleet composes against:
  ;; domestic mirrors first (hash-keyed, so a stale mirror can only miss --
  ;; it never serves an old artifact), then nonguix (the only source of the
  ;; non-libre kernel), then the official farms as the authoritative side.
  ;; Measured 2026-10: SJTUG ~0.23 s vs ci.guix ~6.3 s, which is why the
  ;; mirrors lead.  Site-private caches and signing keys do NOT live here --
  ;; they belong to the layer that wraps this one (see the fleet channel's
  ;; `common substitute-urls').
  '(;; Domestic mirrors -- fastest measured
    "https://mirrors.sjtug.sjtu.edu.cn/guix"
    "https://mirror.sjtu.edu.cn/guix/"
    ;; nonguix: no Guix server carries these, and its signing key is not one
    ;; of the Guix keys, so omitting it means compiling Linux from source.
    "https://substitutes.nonguix.org"
    ;; Official side -- same signing keys, authoritative content
    "https://hydra-guix-129.guix.gnu.org"
    "https://bordeaux.guix.gnu.org"
    "https://ci.guix.gnu.org"
    ;; Last-resort fallback: a dead source costs only its own lookup
    "https://mirrors.sjtug.sjtu.edu.cn/guix-bordeaux"))

(define %appliance-substitute-urls
  ;; The installer boots from nonguix and nothing else carries its kernel, so
  ;; nonguix leads; everything else is the public baseline in its own order.
  (cons "https://substitutes.nonguix.org"
        (filter (lambda (url) (not (string=? url "https://substitutes.nonguix.org")))
                %public-substitute-urls)))

;; The key lives inside modules/, because that is the tree a medium copies into
;; the store; (capsa packages assets) is how the path is resolved.
(define nonguix-signing-key
  (vendored-file "nonguix-signing-key.pub"))

;; A site that runs its own cache (or sits behind a national firewall where
;; github.com release assets do not resolve) supplies its URLs at build time:
;;
;;   GUIX_TEMPLATES_SUBSTITUTE_URLS="http://cache.example/guix" \
;;     guix system image -t iso9660 -L modules media/installer-iso.scm
;;
;; They go first, the defaults stay behind them: a cache that has the item wins,
;; one that does not costs a single lookup instead of the whole install.
(define (substitute-urls-from-env)
  (let ((extra (getenv "GUIX_TEMPLATES_SUBSTITUTE_URLS")))
    (if (or (not extra) (string-null? extra))
        %appliance-substitute-urls
        (append (string-split extra #\space) %appliance-substitute-urls))))

(define (authorised-substitute-keys)
  "The Guix project's keys plus nonguix's, which is what the URLs above need."
  (cons nonguix-signing-key %default-authorized-guix-keys))

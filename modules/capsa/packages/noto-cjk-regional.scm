;;; capsa/packages/noto-cjk-regional.scm — where the per-region Noto fonts
;;; come from: the URL list and the shared recipe, in one place.
;;; Copyright © 2026 Zhen-Lin Huo <zhen-lin.huo@gmx.com>
;;;
;;; This file is part of Capsa.
;;;
;;; Google publishes Noto's CJK faces twice.  The "Noto Sans CJK <region>"
;;; super-family (one TTC covering all five regions) is what Guix's
;;; font-google-noto-{sans,serif}-cjk carry.  Google Fonts also ships one
;;; standalone variable font per region, named without the "CJK" infix:
;;; "Noto Sans SC", "Noto Sans HK", "Noto Serif HK", and so on.  Upstream
;;; Guix carries only the first set, so any application whose font list was
;;; written on another platform (Betterbird's zh-CN/zh-HK/zh-TW prefs name
;;; exactly these; so do LibreOffice and Qt defaults) asks fontconfig for a
;;; family that resolves to nothing and falls back to DejaVu Sans — a font
;;; with no CJK coverage at all.
;;;
;;; A fontconfig alias can paper over the missing name, but it is a second
;;; source of truth for the same design; the package files beside this one
;;; install the family that was actually asked for.
;;;
;;; Mirrors first, upstream second — the rule `github-release' in assets.scm
;;; states and measured: from a campus network github.com failed outright while
;;; a mirror answered, and Guix's own http-fetch stalls instead of failing over
;;; by itself.  A mirror that returns HTML or a different revision fails the
;;; sha256 and the next URL is tried, so a fallback costs latency and cannot
;;; cost correctness.
;;;
;;; SPDX-License-Identifier: AGPL-3.0-or-later

(define-module (capsa packages noto-cjk-regional)
  #:use-module (guix download)
  #:use-module (guix packages)
  #:use-module (guix build-system font)
  #:use-module ((guix licenses) #:prefix license:)
  #:export (noto-regional-font))

;; google/fonts commit the eight files were taken from.  Pinned to one commit
;; rather than to main: a rebuild of the same definition fetches the same bytes.
(define %google-fonts-commit
  "ba5b6e57f9ba58c967fbe54dafb5eaa12fcc77c9")

(define (noto-regional-uris directory filename)
  "Where to fetch FILENAME from DIRECTORY of google/fonts: the mirrors first,
then the raw GitHub URL.  One path is shared so the three URLs cannot disagree."
  (let ((path (string-append "/google/fonts/" %google-fonts-commit
                             "/ofl/" directory "/" filename)))
    (list (string-append "https://gh-proxy.com/https://raw.githubusercontent.com" path)
          (string-append "https://ghproxy.net/https://raw.githubusercontent.com" path)
          (string-append "https://raw.githubusercontent.com" path))))

(define* (noto-regional-font name directory filename sha256-hash synopsis description)
  "A per-region Noto family: the variable TTF at DIRECTORY/FILENAME in
google/fonts, verified against SHA256-HASH."
  (package
    (name name)
    (version "2026.12.18")
    (source (origin
              (method url-fetch)
              (uri (noto-regional-uris directory filename))
              (file-name (string-append name "-" version ".ttf"))
              (sha256 (base32 sha256-hash))))
    (build-system font-build-system)
    (synopsis synopsis)
    (description description)
    (home-page "https://fonts.google.com/noto")
    (license license:silofl1.1)))

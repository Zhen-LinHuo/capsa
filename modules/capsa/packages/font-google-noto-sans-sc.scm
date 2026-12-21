;;; capsa/packages/font-google-noto-sans-sc.scm — Simplified Chinese sans-serif (variable font)
;;; Copyright © 2026 Zhen-Lin Huo <zhen-lin.huo@gmx.com>
;;;
;;; This file is part of Capsa.
;;;
;;; Google Fonts publishes this family as a standalone variable font, separate
;;; from the "Noto Sans CJK <region>" super-family that Guix's
;;; font-google-noto-{sans,serif}-cjk carry.  Applications whose font list
;;; was written on another platform name this family directly, and fontconfig
;;; has nothing to resolve it to until it is installed.  See
;;; noto-cjk-regional.scm for the shared recipe and the mirror policy.
;;;
;;; SPDX-License-Identifier: AGPL-3.0-or-later

(define-module (capsa packages font-google-noto-sans-sc)
  #:use-module (capsa packages noto-cjk-regional)
  #:export (font-google-noto-sans-sc))

(define-public font-google-noto-sans-sc
  (noto-regional-font
   "font-google-noto-sans-sc" "notosanssc" "NotoSansSC[wght].ttf"
   "1nphka4hvvrjf8pl3gf544f9ai02bs03r58gwlfindlclw8ih153"
   "Noto Sans SC — Simplified Chinese sans-serif (variable font)"
   "The Simplified Chinese member of the Noto Sans family, published by Google
Fonts as a standalone variable font.  Covers the same design as the SC face of
the Noto Sans CJK super-family, under the family name applications expect."))

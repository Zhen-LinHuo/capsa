;;; capsa/packages/font-google-noto-serif-sc.scm — Simplified Chinese serif (variable font)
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

(define-module (capsa packages font-google-noto-serif-sc)
  #:use-module (capsa packages noto-cjk-regional)
  #:export (font-google-noto-serif-sc))

(define-public font-google-noto-serif-sc
  (noto-regional-font
   "font-google-noto-serif-sc" "notoserifsc" "NotoSerifSC[wght].ttf"
   "1yb61ikn2j9vaqlww4b4qcmz67mkhb2zmgs5567q11js4pcq0005"
   "Noto Serif SC — Simplified Chinese serif (variable font)"
   "The Simplified Chinese member of the Noto Serif family, published by Google
Fonts as a standalone variable font."))

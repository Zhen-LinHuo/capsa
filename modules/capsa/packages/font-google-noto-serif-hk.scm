;;; capsa/packages/font-google-noto-serif-hk.scm — Hong Kong Chinese serif (variable font)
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

(define-module (capsa packages font-google-noto-serif-hk)
  #:use-module (capsa packages noto-cjk-regional)
  #:export (font-google-noto-serif-hk))

(define-public font-google-noto-serif-hk
  (noto-regional-font
   "font-google-noto-serif-hk" "notoserifhk" "NotoSerifHK[wght].ttf"
   "0qg69813q5idng62lfdfjjfpg2s19a5l8imkghz43ai1wdh8h436"
   "Noto Serif HK — Hong Kong Chinese serif (variable font)"
   "The Hong Kong Chinese member of the Noto Serif family, published by Google
Fonts as a standalone variable font."))

;;; capsa/packages/font-google-noto-sans-hk.scm — Hong Kong Chinese sans-serif (variable font)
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

(define-module (capsa packages font-google-noto-sans-hk)
  #:use-module (capsa packages noto-cjk-regional)
  #:export (font-google-noto-sans-hk))

(define-public font-google-noto-sans-hk
  (noto-regional-font
   "font-google-noto-sans-hk" "notosanshk" "NotoSansHK[wght].ttf"
   "0jb8dk44z3q407cq0l9xnkwa5zk6yyrl41wmii7wsd62ivkqw2bn"
   "Noto Sans HK — Hong Kong Chinese sans-serif (variable font)"
   "The Hong Kong Chinese member of the Noto Sans family, published by Google
Fonts as a standalone variable font."))

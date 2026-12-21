;;; capsa/packages/font-google-noto-sans-jp.scm — Japanese sans-serif (variable font)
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

(define-module (capsa packages font-google-noto-sans-jp)
  #:use-module (capsa packages noto-cjk-regional)
  #:export (font-google-noto-sans-jp))

(define-public font-google-noto-sans-jp
  (noto-regional-font
   "font-google-noto-sans-jp" "notosansjp" "NotoSansJP[wght].ttf"
   "13y61yjknib8spncprij3inzvfgfzk8xx744sgf2s2jhcgab9wy2"
   "Noto Sans JP — Japanese sans-serif (variable font)"
   "The Japanese member of the Noto Sans family, published by Google Fonts as a
standalone variable font."))

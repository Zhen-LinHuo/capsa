;;; capsa/packages/kwin-x11.scm — the X11 half of KWin, split out upstream.
;;;
;;; Since Plasma 6.4 KWin is two projects shipped as separate tarballs from the
;;; same release directory: `kwin` (the Wayland compositor) and `kwin-x11` (the
;;; X11 window manager).  Guix packages only the first, so `startplasma-x11`
;;; asks for a `kwin_x11` binary that no package provides and the session sits
;;; on a black screen with a cursor.
;;;
;;; The recipe mirrors `kwin` in gnu/packages/kde-plasma.scm — same
;;; qt-build-system, same argument shape, same inputs — because kwin-x11 is a
;;; source-level split of that project, not a different program.

(define-module (capsa packages kwin-x11)
  #:use-module (guix packages)
  #:use-module (guix download)
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module (guix gexp)
  #:use-module (guix utils)
  #:use-module (guix build-system qt)
  #:use-module (gnu packages)
  #:use-module (gnu packages admin)
  #:use-module (gnu packages bash)
  #:use-module (gnu packages boost)
  #:use-module (gnu packages authentication)
  #:use-module (gnu packages compression)
  #:use-module (gnu packages crypto)
  #:use-module (gnu packages cups)
  #:use-module (gnu packages display-managers)
  #:use-module (gnu packages file-systems)
  #:use-module (gnu packages firmware)
  #:use-module (gnu packages fonts)
  #:use-module (gnu packages fontutils)
  #:use-module (gnu packages freedesktop)
  #:use-module (gnu packages gcc)
  #:use-module (gnu packages gettext)
  #:use-module (gnu packages ghostscript)
  #:use-module (gnu packages gnupg)
  #:use-module (gnu packages gl)
  #:use-module (gnu packages glib)
  #:use-module (gnu packages gnome)
  #:use-module (gnu packages gtk)
  #:use-module (gnu packages hardware)
  #:use-module (gnu packages ibus)
  #:use-module (gnu packages icu4c)
  #:use-module (gnu packages image-processing)
  #:use-module (gnu packages iso-codes)
  #:use-module (gnu packages kde-graphics)
  #:use-module (gnu packages kde-frameworks)
  #:use-module (gnu packages kde-internet)
  #:use-module (gnu packages kde-multimedia)
  #:use-module (gnu packages kde-pim)
  ;; aurorae, breeze, kpipewire, libplasma, plasma-activities,
  ;; plasma-wayland-protocols and knighttime all live here.
  #:use-module (gnu packages kde-plasma)
  #:use-module (gnu packages libcanberra)
  #:use-module (gnu packages linux)
  #:use-module (gnu packages libusb)
  #:use-module (gnu packages lsof)
  #:use-module (gnu packages networking)
  #:use-module (gnu packages markup)
  #:use-module (gnu packages maths)
  #:use-module (gnu packages messaging)
  #:use-module (gnu packages multiprecision)
  #:use-module (gnu packages pciutils)
  #:use-module (gnu packages pkg-config)
  #:use-module (gnu packages polkit)
  #:use-module (gnu packages pulseaudio)
  #:use-module (gnu packages python)
  #:use-module (gnu packages rdesktop)
  #:use-module (gnu packages sdl)
  #:use-module (gnu packages unicode)
  #:use-module (gnu packages video)
  #:use-module (gnu packages vpn)
  #:use-module (gnu packages vulkan)
  #:use-module (gnu packages window-management)
  #:use-module (gnu packages textutils)
  #:use-module (gnu packages qt)
  ;; `wayland' lives in freedesktop, already imported above.
  #:use-module (gnu packages xdisorg)
  #:use-module (gnu packages xml)
  #:use-module (gnu packages xorg)
  #:use-module (gnu packages base)
  #:use-module (gnu packages gps)
  #:use-module (gnu packages web)
  #:use-module (gnu packages tls)
  #:use-module (gnu packages opencl))

(define-public kwin-x11
  (package
    (name "kwin-x11")
    (version "6.5.5")
    (source (origin
              (method url-fetch)
              (uri (string-append "mirror://kde/stable/plasma/"
                                  version "/kwin-x11-" version ".tar.xz"))
              (sha256
               (base32
                "1m5ix52as47qvilp2df48yjgka6ixxxdfwmlgzlbzygn6h9d9fc9"))))
    (build-system qt-build-system)
    (arguments
     (list
      #:qtbase qtbase
      #:test-exclude
      ;; Same class of exclusion as `kwin`: a headless build machine has no
      ;; DRM, no display and no session bus of its own.
      (string-append "("
                     (string-join
                      `("kwin-testDrm"
                        "kwin-testXdgShellWindow"
                        "kwin-testXdgShellWindow-waylandonly"
                        "kwin-testSceneOpenGLES"
                        "kwin-testSceneOpenGLES-waylandonly"
                        "kwin-testScriptedEffects"
                        "kwin-testLibinputDevice"
                        "kwin-testLockScreen"
                        ;; Needs org.kde.plasma.private.sessions from
                        ;; plasma-workspace, which is not a kwin-x11 input.
                        "kwin-testPlasmaWindow"
                        "kwin-testTabBox"
                        "kwin-testKeyboardInput"
                        "kwin-testKeyboardLayout"
                        "kwin-testQuickTiling"
                        "kwin-testDbusInterface"
                        "kwin-testX11KeyRead"
                        "kwin-testGlobalShortcuts"
                        "kwin-testKWinBindings"
                        "kwin-testMinimizeAllScript"
                        "kwin-testX11Window"
                        "kwin-testXwaylandInput"
                        "kwin-testWindowRules"
                        "kwin-testXdgShellWindowRules"
                        "kwin-testStickyKeys"
                        "kwin-testFractionalRepaint"
                        "kwin-testDrmLegacy"
                        "kwin-testInputCapture"
                        "kwin-testMockDrm"
                        "kwin-testSecurityContext"
                        "kwin-testXwaylandSelection"
                        "kwin-testA11yKeyboardMonitor")
                      "|")
                     ")")
      #:phases
      #~(modify-phases %standard-phases
          (add-after 'unpack 'patch
            (lambda* (#:key inputs #:allow-other-keys)
              ;; hwdata lives in the store here, not under /usr/share.
              (substitute* '("cmake/modules/Findhwdata.cmake")
                (("/usr/share")
                 (string-append #$(this-package-input "hwdata") "/share")))))
          (replace 'check
            (lambda* (#:key tests? (test-exclude "") #:allow-other-keys)
              (when tests?
                (setenv "XDG_RUNTIME_DIR" (getcwd))
                (setenv "HOME" (getcwd))
                (setenv "XDG_DATA_DIRS"
                        (string-append #$output "/share:"
                                       (getenv "XDG_DATA_DIRS")))
                (setenv "QT_PLUGIN_PATH"
                        (string-append #$output
                                       "/lib/qt6/plugins:"
                                       (getenv "QT_PLUGIN_PATH")))
                (setenv "DISPLAY" ":1")
                (system "Xvfb :1 &")
                (sleep 5)
                (invoke "dbus-launch" "ctest" "-E" test-exclude)))))))
    ;; As required by KWinConfig.cmake.  `wayland' is here because
    ;; FindWayland.cmake needs wayland-scanner and wayland.xml, without which
    ;; Qt6WaylandClient refuses to configure and the whole Qt6 find_package
    ;; fails.
    (propagated-inputs (list kconfig
                             kcoreaddons
                             kwindowsystem
                             libepoxy
                             wayland))
    (native-inputs (list extra-cmake-modules
                         dbus
                         kdoctools
                         mesa-utils
                         pkg-config
                         qttools
                         wayland-protocols
                         xorg-server-for-tests
                         python-minimal
                         qtwayland))
    (inputs (list aurorae
                  breeze
                  eudev
                  fontconfig
                  freetype
                  hwdata
                  kauth
                  kcmutils
                  kcompletion
                  kcrash
                  kdbusaddons
                  kdeclarative
                  kdecoration
                  kglobalaccel
                  kglobalacceld
                  kguiaddons
                  ki18n
                  kiconthemes
                  kidletime
                  kio
                  kirigami
                  knewstuff
                  knighttime
                  knotifications
                  kpackage
                  kpipewire
                  krunner
                  kscreenlocker
                  ktextwidgets
                  kwayland
                  kxmlgui
                  ksvg
                  lcms
                  libcanberra
                  libcap
                  libdisplay-info
                  libei
                  libinput
                  libplasma
                  libqaccessibilityclient
                  libxkbcommon
                  pipewire
                  plasma-activities
                  plasma-wayland-protocols
                  qt5compat
                  qtdeclarative
                  qtmultimedia
                  qtwayland
                  qtsensors
                  qtsvg
                  xcb-util
                  xcb-util-cursor
                  xcb-util-keysyms
                  xcb-util-wm
                  xcmsdb
                  xinput
                  xorg-server-xwayland
                  zlib))
    (home-page "https://invent.kde.org/plasma/kwin-x11")
    (synopsis "X11 window manager for KDE Plasma")
    (description
     "KWin's X11 backend, split out of the main KWin project with Plasma 6.4.
This is the compositor that startplasma-x11 launches; without it the X11
session starts and then sits on a black screen with a cursor because no window
manager is running.  The Wayland compositor lives in the separate kwin
package.")
    (license license:gpl2+)))

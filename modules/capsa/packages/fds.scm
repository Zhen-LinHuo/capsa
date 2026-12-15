;;; capsa/packages/fds.scm — NIST Fire Dynamics Simulator (FDS)
;;; Copyright © 2026 Zhen-Lin Huo <zhen-lin.huo@gmx.com>
;;;
;;; This file is part of Capsa.
;;;
;;; Capsa is free software; you can redistribute it and/or modify it
;;; under the terms of the GNU General Public License as published by
;;; the Free Software Foundation; either version 3 of the License, or (at
;;; your option) any later version.
;;;
;;; This file is distributed in the hope that it will be useful, but
;;; WITHOUT ANY WARRANTY; without even the implied warranty of
;;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
;;; General Public License for more details.
;;;
;;; You should have received a copy of the GNU General Public License
;;; along with Capsa.  If not, see <https://www.gnu.org/licenses/>.
;;;
;;; Commentary:
;;;
;;; FDS is the LES fire/smoke solver our evacuation simulator takes its hazard
;;; field from.  Upstream Guix carries no FDS and upstream NIST ships only
;;; self-extracting installers, so the build is our own: the 6.11.2 release
;;; tarball built with gfortran + Open MPI (the `ompi_gnu_linux' target).
;;;
;;; HYPRE is linked from Guix's `hypre' rather than built from the copy FDS
;;; fetches, so the pressure solver it enables is the packaged one.  SUNDIALS
;;; is not linked: the target is built with `--no-libs', which skips both
;;; third-party downloads (a build has no network), and only HYPRE is wired
;;; back in through HYPRE_HOME.
;;;
;;; The build script demands /bin/bash as make's SHELL and that does not exist
;;; in a Guix build container; SHELL is set to the packaged bash explicitly.
;;; The makefile also reads its version from git, which the release tarball
;;; has no .git for: it falls back to "-" without failing.
;;;
;;; SPDX-License-Identifier: GPL-3.0-or-later

(define-module (capsa packages fds)
  #:use-module (guix gexp)
  #:use-module (guix packages)
  #:use-module (guix download)
  #:use-module (guix git-download)               ; git-file-name
  #:use-module (guix build-system trivial)
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module (gnu packages base)               ; coreutils, tar, make
  #:use-module (gnu packages bash)
  #:use-module (gnu packages compression)        ; gzip
  #:use-module (gnu packages commencement)       ;gfortran-toolchain
  #:use-module (gnu packages maths)              ; hypre
  #:use-module (gnu packages mpi)                ; openmpi
  #:use-module (gnu packages version-control)    ; git (makefile version probe)
  #:use-module (capsa packages assets))          ; github-release

;;; The FDS tarball is fetched from GitHub.  A release tarball is what NIST
;;; publishes and what the makefile expects (Build/ + Source/ at the top of
;;; the extracted tree); a clone would additionally carry .git, which the
;;; build does not need.
(define-public fds
  (package
    (name "fds")
    (version "6.11.2")
    (source
     (origin
       (method url-fetch)
       (file-name (git-file-name name version))
       ;; The GitHub archive path, mirror first: the build host cannot reach
       ;; github.com and url-fetch does not fail over on its own.  Every URL
       ;; pins the same sha256, so a bad mirror cannot pass.
       (uri (github-release (string-append
                             "firemodels/fds/archive/refs/tags/FDS-"
                             version ".tar.gz")))
       (sha256
        (base32 "1zxkkij39sya8mjcsld25mlln1z1gc7kbw0s1i3jnfqrpqddal79"))))
    (build-system trivial-build-system)
    (arguments
     (list
      #:modules '((guix build utils))
      #:builder
      #~(begin
          (use-modules (guix build utils))
          (let* ((out #$output)
                 (src (assoc-ref %build-inputs "source"))
                 (tar #$(file-append tar "/bin/tar"))
                 (bash #$(file-append bash-minimal "/bin/bash"))
                 (gfortran #$(file-append gfortran-toolchain "/bin/gfortran"))
                 (openmpi #$(file-append openmpi "/bin"))
                 (hypre #$(file-append hypre ""))
                 (target "ompi_gnu_linux")
                 (builddir "fds-FDS-6.11.2/Build/ompi_gnu_linux"))
            ;; Every tool the makefile calls is named by its store path.
            (setenv "PATH"
                    (string-append out "/bin:"
                                   openmpi ":"
                                   (dirname gfortran) ":"
                                   #$(file-append gnu-make "/bin") ":"
                                   #$(file-append coreutils-minimal "/bin") ":"
                                   #$(file-append gzip "/bin") ":"
                                   #$(file-append git "/bin") ":"
                                   (getenv "PATH")))
            (setenv "FDS_BUILD_TARGET" target)
            (setenv "COMP_CC" "mpicc")
            (setenv "COMP_CXX" "mpicxx")
            (setenv "COMP_FC" "mpifort")
            (setenv "HYPRE_HOME" hypre)
            (invoke tar "xzf" src)
            ;; make_fds.sh and every script it sources hard-code #!/bin/bash.
            (for-each (lambda (file)
                        (substitute* file
                          (("^#!/bin/bash") (string-append "#!" bash))))
                      (find-files "fds-FDS-6.11.2/Build/Scripts" "\\.sh$"))
            (substitute* "fds-FDS-6.11.2/Build/ompi_gnu_linux/make_fds.sh"
              (("^#!/bin/bash") (string-append "#!" bash)))
            (chdir builddir)
            ;; --no-libs skips the HYPRE/SUNDIALS download step (no network in
            ;; a build); HYPRE is linked back in through HYPRE_HOME above.
            (invoke bash "-c"
                    (string-append
                     "source ../Scripts/build_thirdparty_libs.sh --no-libs && "
                     ;; --no-libs unsets HYPRE_HOME; set it again so the
                     ;; makefile links the packaged HYPRE.
                     "export HYPRE_HOME=" hypre " && "
                     "make SHELL=" bash " -j" (number->string (parallel-job-count))
                     " 'VPATH=../../Source' -f ../makefile " target))
            (mkdir-p (string-append out "/bin"))
            (install-file (string-append "fds_" target)
                          (string-append out "/bin"))
            (rename-file (string-append out "/bin/fds_" target)
                         (string-append out "/bin/fds"))
            ;; FDS loads libHYPRE at run time; a wrapper keeps the store path
            ;; on LD_LIBRARY_PATH so a profile install finds it.
            (let ((fds-bin (string-append out "/bin/fds")))
              (rename-file fds-bin (string-append out "/bin/fds-real"))
              (call-with-output-file fds-bin
                (lambda (port)
                  (display
                   (string-append
                    "#!/bin/sh\n"
                    "export LD_LIBRARY_PATH=\"" hypre
                    "/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}\"\n"
                    "export PATH=\"" openmpi ":"
                    (dirname gfortran)
                    ":${PATH}\"\n"
                    "exec \"" out "/bin/fds-real\" \"$@\"\n")
                   port)))
              (chmod fds-bin #o755))))))
    (native-inputs (list gfortran-toolchain git gzip tar gnu-make coreutils-minimal))
    (inputs (list openmpi hypre))
    (synopsis "Fire Dynamics Simulator (LES fire and smoke solver)")
    (description
     "FDS is a large-eddy simulation code for low-speed flows, with an
emphasis on smoke and heat transport from fires.  Built with GNU Fortran and
Open MPI, with the HYPRE pressure solver linked from Guix.")
    (home-page "https://pages.nist.gov/fds-smv/")
    (license license:public-domain)))

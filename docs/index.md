# Capsa

Capsa is a **Guix channel** — a Git repository of package definitions that
`guix pull` reads, so a package can be installed with `guix install` instead of
cloned by hand.

Everything in the channel is built from source on your machine. There are no
binaries to trust: what you authenticate is the channel's commits, and the
channel's introduction names the commit and key that start that chain.

## Using the channel

```scheme
;; ~/.config/guix/channels.scm
(list %default-guix-channel
      (channel
        (name 'capsa)
        (url "https://github.com/Zhen-LinHuo/capsa")
        (introduction
         (make-channel-introduction
          "a35d5ddf0b14149a3f61a93347de3901d0600bb4"
          (openpgp-fingerprint
           "B0F3 115E 1443 6730 10CE 9164 7C40 3CA2 E7B6 861C")))))
```

```sh
guix pull
guix install gradus
```

**Check the fingerprint above against this page before you use it.** The
introduction is the root of your trust in everything the channel provides: it
names the first signed commit and the key that signed it, and Guix refuses a
history that does not match.

The first `guix pull` warns that the channel is *not trusted*. That is Guix
confirming a channel you have just introduced — it appears once, and later
pulls are silent.

## Packages

| Package | What it is |
|:--|:--|
| [`gradus`](https://github.com/Zhen-LinHuo/gradus) | A declarative installer for GNU Guix System — the output is a `config.scm` |
| [`sift`](https://github.com/jjba23/sift) | A formatter and linter for Scheme, Emacs Lisp and Common Lisp. Packaged from our fork, which adds `--compiler` |

**`sift` is packaged from a fork, and the fork is the point.** `compile-text/status`
already ran a dialect's compiler for the language server and nothing else used it,
so `sift lint` and `sift ci` could not report an unbound name or a wrong argument
count. The fork puts it on both, behind `--compiler`. The patch is
[upstream PR #36](https://github.com/jjba23/sift/pull/36); when it lands, the
package's source returns to upstream and this note goes away.

The package carries the program's full function, not the Guile corner of it. Each
dialect's compiler and the `curl`/`tar` a source download needs are probed at run
time and skipped when absent, so installing SBCL adds Common Lisp diagnostics with
no change here — and a user who installs neither is not made to carry them.

## Repository layout

The channel is deliberately small: package definitions, and the two files that
make it a channel.

```text
.guix-channel       channel metadata — the keyring branch to authenticate against
.guix-authorizations
capsa/packages/     one module per package
LICENSE
README.md
```

## Development

A package pins a source repository at a commit. Change what a package builds by
changing that pin, in its own commit:

```sh
guix build -L. gradus sift     # build the channel as it stands
guix lint -L. gradus sift      # style and metadata checks
```

`-L.` adds the checkout to Guile's load path, which is how `guix build` finds
`(capsa packages gradus)`.

# Capsa

[![License](https://img.shields.io/badge/license-GPL--3.0--or--later-blue.svg)](LICENSE)
[![GitHub stars](https://img.shields.io/github/stars/Zhen-LinHuo/capsa)](https://github.com/Zhen-LinHuo/capsa)
[![GitHub last commit](https://img.shields.io/github/last-commit/Zhen-LinHuo/capsa)](https://github.com/Zhen-LinHuo/capsa)
[![Star history](https://api.star-history.com/svg?repos=Zhen-LinHuo/capsa&type=Date)](https://star-history.com/#Zhen-LinHuo/capsa&Date)

A Guix channel: the Guix-related tools this project publishes, as packages you
can install with `guix install`.

A channel is a Git repository of package definitions that `guix pull` reads.
Everything in it is built from source on your machine — there are no binaries
to trust, only the channel's commits to authenticate.

## Quick start

Add Capsa to `~/.config/guix/channels.scm`. The introduction names the
channel's first signed commit and the key that signed it; **check the
fingerprint against this page before you use it**, since that pair is the root
of your trust in everything the channel provides:

```scheme
(list %default-guix-channel
      (channel
        (name 'capsa)
        (url "https://github.com/Zhen-LinHuo/capsa")
        (branch "main")
        (introduction
         (make-channel-introduction
          "a35d5ddf0b14149a3f61a93347de3901d0600bb4"
          (openpgp-fingerprint
           "B0F3 115E 1443 6730 10CE 9164 7C40 3CA2 E7B6 861C")))))
```

Then:

```sh
guix pull
guix install gradus
```

The first `guix pull` after adding Capsa warns that the channel is *not
trusted*. That is Guix confirming a channel you have just introduced: it
compares the introduction against the channels you already use, and a new one
is not among them yet. It appears once — after that pull Capsa is part of the
set, and later pulls are silent. `~/.config/guix/trusted-channels.scm` records
the channels you trust explicitly if you would rather say so up front.

## Packages

| Package | What it is |
|:--|:--|
| [`gradus`](https://github.com/Zhen-LinHuo/gradus) | A declarative installer for GNU Guix System — the output is a `config.scm` |

## Development

A package pins a source repository at a commit. To change what a package
builds, change that pin in its own commit:

```sh
guix build -L. gradus          # build the channel as it stands
guix lint -L. gradus           # style and metadata checks
```

`-L.` adds this checkout to Guile's load path, which is how `guix build`
finds `(capsa packages gradus)`.

## Licence

GPL-3.0-or-later — see [LICENSE](LICENSE).

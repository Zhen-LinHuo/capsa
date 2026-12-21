# Capsa

[![License](https://img.shields.io/badge/license-GPL--3.0--or--later-blue.svg)](LICENSE)
[![GitHub stars](https://img.shields.io/github/stars/Zhen-LinHuo/capsa)](https://github.com/Zhen-LinHuo/capsa)
[![GitHub last commit](https://img.shields.io/github/last-commit/Zhen-LinHuo/capsa)](https://github.com/Zhen-LinHuo/capsa)
[![Star history](https://api.star-history.com/svg?repos=Zhen-LinHuo/capsa&type=Date)](https://star-history.com/#Zhen-LinHuo/capsa&Date)

A Guix channel: the Guix-related tools this project publishes, as packages you
can install with `guix install`.

A channel is a Git repository of package definitions that `guix pull` reads.
Most of what it provides is built from source on your machine — there are no
binaries to trust, only the channel's commits to authenticate.  A minority is
vendored (see Packages below); those arrive as ordinary files whose integrity
the package's sha256 decides, so the commits remain the only thing to
authenticate.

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
| `mihomo` | Rule-based proxy / tunnel core (meta fork of Clash) |
| `dnsproxy` | DNS proxy with DoH, DoH3, DoQ, DoT and DNSCrypt upstreams |
| `mihomo-geodata` | GeoSite database for mihomo (dated release) |
| `mihomo-geoip` | GeoIP database for mihomo (dated release) |
| `metacubexd` | Web dashboard for a mihomo/Clash core |
| `metacubexd-launcher` | Desktop entry that opens the mihomo dashboard |
| `netbird` | WireGuard-based overlay network client (static release) |
| `easytier` | Decentralised mesh VPN client (static build from our fork) |
| `floorp` | Web browser based on Firefox (official prebuilt binary) |
| `quota` | Tools for the Linux disk quota subsystem |
| `glibc-getent` | Query the name service switch, without glibc on PATH |
| `sift` | Formatter and linter for Scheme, Emacs Lisp and Common Lisp, from our fork |
| `fds` | NIST Fire Dynamics Simulator — LES fire and smoke solver, built from source with gfortran + Open MPI and HYPRE |
| `font-google-noto-{sans,serif}-{sc,hk,jp,kr}` | The per-region Noto Sans/Serif families Google Fonts publishes as standalone variable fonts (8 packages) |

Packages come from two places.  `gradus`, `floorp` and `metacubexd` are pinned
to a public release URL, so the channel itself carries no bytes for them — the
sha256 in each origin is what decides the derivation.  `mihomo-geodata`,
`mihomo-geoip`, `dnsproxy`, `netbird`, `easytier`, `quota` and
`sift` are **vendored** under `modules/capsa/assets/`: their build hosts cannot
reach the upstream reliably, `easytier` is a self-built release that no public
mirror carries at all, and `sift`'s commit is in neither Guix's cache nor any
content-addressed mirror, so a `git-fetch` origin failed outright.  The two
geodata databases additionally have to be present at *load* time — the package
builds from a `local-file`, so a build host without them could not even load
the module, let alone build from it.  Those are
ordinary files in this repository — verify them by the hash in the package, not
by where they came from.

**`sift` comes from our fork.** `compile-text/status` already ran a dialect's
compiler for the language server and nothing else used it, so `sift lint` and
`sift ci` could not report an unbound name or a wrong argument count.  The fork
puts it on both, behind `--compiler`; the patch is
[upstream PR #36](https://github.com/jjba23/sift/pull/36).  When that lands the
source returns to upstream.

## Development

A package pins a source repository at a commit. To change what a package
builds, change that pin in its own commit:

```sh
guix build -L. gradus sift     # build the channel as it stands
guix lint -L. gradus sift      # style and metadata checks
```

`-L.` adds this checkout to Guile's load path, which is how `guix build`
finds `(capsa packages gradus)`.

## 中文摘要

**Capsa 是一个 Guix 通道（channel）**，用来发布这个项目产出的 Guix 工具，
可以用 `guix install` 直接安装。

通道就是一个 Git 仓库，里面是包定义，由 `guix pull` 读取。所有内容都在你自己的
机器上从源码构建——没有二进制需要信任，需要认证的只有通道的提交。

在 `~/.config/guix/channels.scm` 里加入 Capsa，然后 `guix pull` 与
`guix install gradus`。通道的 introduction 写明了它的**第一个签名提交**和
**签名密钥指纹**；使用之前请先核对指纹——那一对是你信任该通道一切内容的根基。

通道里有十三件：网络覆盖（`easytier`、`netbird`），代理栈（`mihomo`、
`metacubexd`、`mihomo-geodata`、`mihomo-geoip`、`dnsproxy`），系统与桌面
（[`gradus`](https://github.com/Zhen-LinHuo/gradus)、`floorp`、`quota`、
`glibc-getent`），以及开发工具（`sift`）。上面的 Packages 一节是完整的表，
每件的用途写在那里。

`sift` 来自我们的 fork：它给 `sift lint` 与 `sift ci` 加上了 `--compiler`，
于是未绑定的名字和错误的参数数量会被报出来——`compile-text/status` 本来就为语言
服务器跑过编译器，除此之外没有别人用它。补丁是
[上游 PR #36](https://github.com/jjba23/sift/pull/36)。

---

## Licence

GPL-3.0-or-later — see [LICENSE](LICENSE).

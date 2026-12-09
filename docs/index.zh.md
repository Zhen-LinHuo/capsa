# Capsa

Capsa 是一个 **Guix 通道（channel）**——一个由包定义组成的 Git 仓库，`guix pull`
会读取它，于是包可以直接 `guix install` 安装，而不必手工克隆。

通道里的所有内容都在你自己的机器上从源码构建。没有二进制需要信任：你需要认证的是
通道的提交，而通道的 introduction 指明了这条信任链的起点提交与签名密钥。

## 使用通道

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

**使用前请先核对上面的指纹是否与本页一致。** introduction 是你信任该通道一切内容
的根基：它指明了第一个签名提交和签名它的密钥，而 Guix 会拒绝任何与之不符的历史。

第一次 `guix pull` 会警告该通道「不受信任」。这是 Guix 在确认你刚刚引入的通道——
它只出现一次，之后的 pull 不再提示。

## 包

| 包 | 是什么 |
|:--|:--|
| [`gradus`](https://github.com/Zhen-LinHuo/gradus) | 用于 GNU Guix System 的声明式安装器——输出是一份 `config.scm` |
| [`sift`](https://github.com/jjba23/sift) | Scheme、Emacs Lisp 与 Common Lisp 的格式化器与 linter。从我们的 fork 打包，该 fork 加了 `--compiler` |

**`sift` 从 fork 打包，而那个 fork 就是要害。** `compile-text/status` 本来就为语言服务器跑过某个
dialect 的编译器，除此之外没有别人用它，所以 `sift lint` 与 `sift ci` 报不出未绑定的名字或错误的
参数数量。fork 把它接到这两条命令上，藏在 `--compiler` 后面。补丁是
[上游 PR #36](https://github.com/jjba23/sift/pull/36)；合并之后，包的源会回到上游，这段说明也就
可以删掉。

这个包提供程序的全功能，不是只给 Guile 那一角。每个 dialect 的编译器、以及源码下载所需的
`curl`/`tar`，都在运行期探测、找不到就跳过——所以装上 SBCL 就多出 Common Lisp 诊断，这里一个字
都不用改；而两样都不装的人也不会被迫背负它们。

## 仓库结构

通道被刻意保持很小：包定义，以及两个使它成为通道的文件。

```text
.guix-channel       通道元数据——要认证的 keyring 分支
.guix-authorizations
capsa/packages/     每个包一个模块
LICENSE
README.md
```

## 开发

一个包把某个源仓库固定在某个提交上。要改变包构建的内容，就在它自己的提交里
改变这个固定点：

```sh
guix build -L. gradus          # 按当前通道构建
guix lint -L. gradus           # 风格与元数据检查
```

`-L.` 把这个检出加入 Guile 的加载路径——`guix build` 正是靠它找到
`(capsa packages gradus)`。

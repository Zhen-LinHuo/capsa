# Agent Instructions

## Scope

The agent maintains this channel: package definitions, the authentication
material, and the documents in this repository. It may decide alone how a
package is defined and pinned. It may not change the licence, the signing
identity, or the channel introduction.

## Working style

Concise, present-tense, forward-looking. State rules, not history.

## Principles

- One package per file under `modules/capsa/packages/`; the module name is the file
  path, so the namespace cannot drift from the layout.
- A package pins a source at a commit. Bump the pin in its own commit, never
  inside an unrelated change.
- Every commit is signed. The identity and signing key are pinned in this
  repository's own git configuration (`git config --local`), never inherited
  from a global config, so a silent global change cannot re-attribute history.
- `master` takes **fast-forward merges only** — never a forge "merge commit".
  `guix pull` verifies a signature on *every* commit between the channel
  introduction and the pin, and an unsigned merge commit inside that range
  aborts the pull with `commit <sha> lacks a signature`. One already exists
  here (the PR #2 merge), which is why the introduction is anchored after it
  rather than at the repository's first commit. Feature branches are rebased
  onto `master` and merged with `git merge --ff-only`; the pin must name a
  signed commit, and the introduction a signed commit that carries
  `.guix-authorizations` with no unsigned commit between them.
- **Pull requests are not used as a merge gate.** The forge's merge button
  produces a merge commit signed by the forge (not an authorized key), and
  its rebase / squash options produce an unsigned commit — every path breaks
  `guix pull`'s signature check. Review happens before the merge, by the
  agent (or a person) on the branch itself; the branch is then rebased and
  pushed with a fast-forward. A PR, if opened at all, is a discussion record
  and is never merged through the UI.
- Every push goes to **both** copies: this repository is published on GitHub
  and mirrored privately with the same history, so `git push origin master` and
  `git push mirror master` are one operation in two places — a push that reaches
  only one of them leaves the pair divergent, which the pure-mirror model
  cannot tolerate. The mirror's URL lives in the local layer, not here.
- Nothing private enters this repository: no internal hostnames, no private
  forge brands, no machine names. This repository has a public projection and
  a private mirror of the *same* history, so the whole tree is public by
  construction — there is no clipping step to rely on.
- The branch is `master`, never `main`. `guix pull` looks for `master` unless
  a channel spec says otherwise, so renaming it would cost every user a
  `(branch ...)` line and hand them an error naming a branch they never wrote.
  Guix's own repositories are on `master`; a forge's default is not a reason
  to contradict the tool that consumes this repository.
- Every commit is signed, and the keyring carries the keys that sign them:
  `.guix-authorizations` on `master` lists the fingerprints, and the `keyring`
  branch holds the matching `.key` files. Adding a committer means adding both
  — a fingerprint without its key leaves `guix pull` unable to verify anything
  after the introduction, and a key without a fingerprint authorises nobody.
- Before adding a package, consider whether it belongs in Guix proper instead.

## Identity

Commits are signed by `Zhen-Lin Huo <zhen-lin.huo@gmx.com>` with key
`B0F3115E1443673010CE91647C403CA2E7B6861C`, pinned in this repository's own
git configuration (`git config --local`), never inherited from a global one.

It is written here rather than in a gitignored local layer because the
identity and the key are this channel's *published* authentication material:
`.guix-authorizations` carries the same fingerprint and `guix pull` checks
every commit against it. Nothing about it is private, and everything about it
needs to be findable by the next person or agent who reads this repository.

There is no local layer at all. The channel is published as a public copy and
mirrored privately with the *same* history, so anything committed here reaches
both — `AGENTS.local.md` is gitignored for that reason, not because its
contents would be sensitive somewhere else.

## Documentation

`README.md` is the whole of it. This channel is a list of packages; a wiki or
a documentation site would say less than the package definitions themselves
say. The one rule that follows: when a package is added, the table in the
README grows with it.

## Verification

Run the change, do not describe it: `guix build -L. <package>`, then exercise
the result (for a program, run its entry point and check `--version`).

## Completion discipline

Before declaring work done: check the blast radius — does the change affect
other packages in this channel? — and update every affected document: README,
this file, and the package's own comment header.

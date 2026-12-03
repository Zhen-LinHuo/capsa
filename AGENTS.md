# Agent Instructions

## Scope

The agent maintains this channel: package definitions, the authentication
material, and the documents in this repository. It may decide alone how a
package is defined and pinned. It may not change the licence, the signing
identity, or the channel introduction.

## Working style

Concise, present-tense, forward-looking. State rules, not history.

## Principles

- One package per file under `capsa/packages/`; the module name is the file
  path, so the namespace cannot drift from the layout.
- A package pins a source at a commit. Bump the pin in its own commit, never
  inside an unrelated change.
- Every commit is signed. The identity and signing key are pinned in this
  repository's own git configuration (`git config --local`), never inherited
  from a global config, so a silent global change cannot re-attribute history.
- Nothing private enters this repository: no internal hostnames, no private
  forge brands, no machine names. This repository has a public projection and
  a private mirror of the *same* history, so the whole tree is public by
  construction — there is no clipping step to rely on.
- Before adding a package, consider whether it belongs in Guix proper instead.

## Verification

Run the change, do not describe it: `guix build -L. <package>`, then exercise
the result (for a program, run its entry point and check `--version`).

## Completion discipline

Before declaring work done: check the blast radius — does the change affect
other packages in this channel? — and update every affected document: README,
this file, and the package's own comment header.

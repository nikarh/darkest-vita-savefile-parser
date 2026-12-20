# Releasing

## How a release happens

1. Set the new version in `Cargo.toml` (and `Cargo.lock`, with `cargo check`) on `main`.
2. Tag that commit with the bare version and push the tag: `git tag 0.2.0 && git push origin 0.2.0`.
3. The **Publish** workflow checks that the tag's commit is on `main` and that the tag is the version in
   `Cargo.toml`, then builds the executable for each platform with cargo-auditable, which embeds the list of crates in
   it. It packs each into a flat archive with `README.md` and `LICENSE`, writes each archive's SBOM next to it, signs
   GitHub attestations of the provenance and the SBOM of each archive, writes `SHA256SUMS` and its GPG signature,
   creates the GitHub release (notes generated from the pull requests) and uploads the files to it. Last, it downloads
   them again and checks the signature, the checksums and the attestations.

To publish a tag again (after a failed run, say): Actions → Publish → Run workflow, with the tag. It replaces the
files of the same names.

CI builds the same files on every pull request and push to `main` (the `release files` check), so a release is known
to build on every platform before it is tagged.

Asset names never change, so `https://github.com/nikarh/darkest-vita-savefile-parser/releases/latest/download/<name>`
always points at the newest file:

| Asset | Contents |
| --- | --- |
| `darkest-vita-savefile-x86_64-linux-musl.tar.gz` | Linux, x86_64: the static executable (musl) |
| `darkest-vita-savefile-x86_64-windows-msvc.zip` | Windows, x86_64 |
| `darkest-vita-savefile-x86_64-apple-darwin.tar.gz` | macOS, Intel |
| `darkest-vita-savefile-aarch64-apple-darwin.tar.gz` | macOS, Apple silicon |
| `<archive>.spdx.json` | The SBOM of each archive (SPDX 2.3 JSON, by Syft): the crates its executable is built from |
| `SHA256SUMS`, `SHA256SUMS.asc` | Checksums of all of the above and their detached GPG signature |

## How the workflows are split

A job holds one credential at most, and the tools of the build (cargo and its build scripts, mise, syft) never run
next to one: the builds (`build.yml`) have a read-only token and no secrets; `attest` only GitHub's OIDC token and
`actions/attest`; `sign` only the GPG key (no token at all) and runs only coreutils and gpg
(`scripts/sign-release.sh`); `upload` only `contents: write` and runs only `gh`. Every action is pinned to a commit
and allowed by `.github/allowed-actions.txt` (`scripts/check-actions.sh`, run by CI).

## One-time setup

### The `release` environment

The `release` environment (Settings → Environments) allows only the `main` branch and tags matching
`[0-9]*.[0-9]*.[0-9]*`, and holds the only secrets:

| Secret | Value |
| --- | --- |
| `GPG_PRIVATE_KEY` | ASCII armored private key that signs `SHA256SUMS` |
| `GPG_PASSPHRASE` | Its passphrase |

### GPG signing key

"darkest-vita-savefile-parser releases" (`CE2686641619E4ECEA63400DD6CDE46227D680B0`, ed25519, until 2029-12-19) is in
the maintainer's GPG keyring, its passphrase in the desktop keyring
(`secret-tool lookup service darkest-vita-savefile-parser-release-gpg`). The public key is
[`signing-key.asc`](signing-key.asc). To set the secrets again:

```sh
secret-tool lookup service darkest-vita-savefile-parser-release-gpg \
  | gh secret set GPG_PASSPHRASE --env release --repo nikarh/darkest-vita-savefile-parser
secret-tool lookup service darkest-vita-savefile-parser-release-gpg \
  | gpg --batch --pinentry-mode loopback --passphrase-fd 0 --armor \
    --export-secret-keys CE2686641619E4ECEA63400DD6CDE46227D680B0 \
  | gh secret set GPG_PRIVATE_KEY --env release --repo nikarh/darkest-vita-savefile-parser
```

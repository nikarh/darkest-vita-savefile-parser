# darkest-vita-savefile

A tool to convert [Darkest Dungeon](https://store.steampowered.com/app/262060/) save files from Sone PlayStation Vita format to the one used on other platforms.

## Why

Imagine you want to [edit your save files](https://github.com/robojumper/DarkestDungeonSaveEditor) or continue playing the game on a PC without losing the progress you have made on Vita.

Even if you have a hacked Vita and can decrypt and download save files, unlike on other platforms, where Darkest Dungeon saves are stored as a bunch of files with a `.json` extension (even though they are not Json), on Vita saves are stored in a single `profile_N.z` file, which is a homebrew format that stores all of the "files" in the same file (much like a TLV) using zlib as compression for the contents.

This tool allows easily converting this `.z` file to a folder with Json and vice versa.

## Download

Each [release](https://github.com/nikarh/darkest-vita-savefile-parser/releases/latest) has the executable for Linux
(x86_64, static), Windows (x86_64) and macOS (Intel and Apple silicon), each in an archive with this README and the
license:

```sh
base=https://github.com/nikarh/darkest-vita-savefile-parser/releases/latest/download
curl -fL "$base/darkest-vita-savefile-x86_64-linux-musl.tar.gz" | tar xz darkest-vita-savefile
```

Or build it with `cargo install --git https://github.com/nikarh/darkest-vita-savefile-parser`.

### Verifying a download

`SHA256SUMS.asc` signs the checksums of the files:

```sh
base=https://github.com/nikarh/darkest-vita-savefile-parser/releases/latest/download
curl -fL -O "$base/darkest-vita-savefile-x86_64-linux-musl.tar.gz" -O "$base/SHA256SUMS" -O "$base/SHA256SUMS.asc"
curl -fL https://raw.githubusercontent.com/nikarh/darkest-vita-savefile-parser/main/docs/signing-key.asc | gpg --import
gpg --verify SHA256SUMS.asc SHA256SUMS
sha256sum --check --ignore-missing SHA256SUMS
```

The signing key is "darkest-vita-savefile-parser releases", `CE2686641619E4ECEA63400DD6CDE46227D680B0`.

Every archive is built by the Publish workflow, which signs a
[provenance attestation](https://docs.github.com/en/actions/concepts/security/artifact-attestations) of it (which
workflow built it, from which commit) and one of its SBOM (`<archive>.spdx.json`, the crates the executable is built
from). The GitHub CLI checks them:

```sh
gh attestation verify darkest-vita-savefile-x86_64-linux-musl.tar.gz --repo nikarh/darkest-vita-savefile-parser
gh attestation verify darkest-vita-savefile-x86_64-linux-musl.tar.gz --repo nikarh/darkest-vita-savefile-parser \
  --predicate-type https://spdx.dev/Document/v2.3
```

The executable itself lists the crates it is built from
([cargo-auditable](https://github.com/rust-secure-code/cargo-auditable)), for `cargo audit bin` and other scanners.
How releases are made: [docs/releasing.md](docs/releasing.md).

## Usage

All of the CLI flags are explained in the help

```
darkest-vita-savefile --help
darkest-vita-savefile encode --help
darkest-vita-savefile decode --help
```

## Example

```
darkest-vita-savefile decode --input-file ./profile_0.z --output-dir ./out
darkest-vita-savefile encode --input-dir ./out/profile_0 --output-file ./profile_0.z
```

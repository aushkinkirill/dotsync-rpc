# dotsync-rpc

`dotsync` copies a small, explicit whitelist of dotfiles between machines.
It reads a YAML config, compares source and target trees, and only touches
paths listed in `whitelist`. RPC endpoint profiles are plain labels, so the
same whitelist works on a laptop, a workstation, or a test box.
## Quick start

```sh
git clone https://github.com/aushkinkirill/dotsync-rpc.git
cd dotsync-rpc
bin/dotsync list
bin/dotsync status --source "$HOME" --target /tmp/dotsync-preview
bin/dotsync apply --source "$HOME" --target /tmp/dotsync-preview --dry-run
```

Sample status output:

```text
profile: laptop
source: /home/me
target: /tmp/dotsync-preview
changed: 2
  .bashrc
  .config/dotsync/profiles.yml
missing: 1
  .gitconfig
```

## How it works

1. `lib/whitelist.sh` reads `config/dotsync.yml` with a small line parser.
2. `bin/dotsync` walks the whitelist and compares file hashes.
3. `status` reports changed and missing paths; `apply` copies and backs up.
The script does not use the network and does not install packages. It is
meant to be reviewed before you run `apply` against a real home directory.

## Commands

| Command | Purpose |
| --- | --- |
| `list` | Print whitelisted paths and the default profile |
| `status` | Compare source and target trees |
| `apply` | Copy changed whitelisted files into the target |
| `profile` | Print the endpoint label for a named profile |

| Option | Default | Meaning |
| --- | --- | --- |
| `--config PATH` | `config/dotsync.yml` | Config file to read |
| `--source PATH` | `$HOME` | Source root |
| `--target PATH` | `$HOME` | Target root |
| `--profile NAME` | config default | Profile to print or apply |
| `--dry-run` | off | Show copy actions without writing |

## Configuration

`config/dotsync.yml` is intentionally flat:

```yaml
version: 1
default_profile: laptop
whitelist:
  - .bashrc
  - .gitconfig
  - .config/dotsync/profiles.yml
profiles:
  laptop: local-devnet
  workstation: staging-rpc
```
Only paths under `whitelist` are considered. A missing source file is reported
as missing and is never created. Directories are created in the target when a
whitelisted file needs them.

## Project layout

```text
bin/dotsync             command entry point
lib/whitelist.sh        config reader and path checks
config/dotsync.yml      whitelist and profile labels
tests/run_tests.sh      temporary-directory test suite
```

## Development and tests

```sh
bash -n bin/dotsync lib/whitelist.sh tests/run_tests.sh
shellcheck -S error bin/dotsync lib/whitelist.sh tests/run_tests.sh
tests/run_tests.sh
```

The tests create two temporary roots, copy a few files, and check `status`
and `apply` output. They do not read or write your real home directory.

## Limitations

- The YAML reader supports only the flat shape shown above.
- Symlinks are copied as regular files; ownership is not preserved.

MIT licensed. See `LICENSE`.

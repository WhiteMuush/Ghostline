# Ghostline rework: design

Issue #5. Pilot for the WhiteMuush toolkit standard: what works here becomes `STANDARD.md` in RedZone, then applies to FeedYourSpider, Kraken, sandevistan and Nuke.

## Goals

- **Clean**: one clear place for each thing, no copied helpers.
- **Safe**: a failure is reported as a failure, input is validated, secrets are not logged.
- **Readable**: a new contributor finds the code for a menu entry in seconds.
- **Lite**: bash and the tools only, fewer lines than today (1.3k), small image.
- **Same tools as today.** Adding or removing a tool is the maintainer's call, made outside this rework.

## Layout

```
ghostline.sh          entry point: a command runs it, no argument opens the menu
lib/
├── base.sh           log, die, ask, need, validation (about 60 lines, same file in every toolkit)
├── menu.sh           banner and menus; each entry only calls a command
└── cmd/
    ├── config.sh     target, domain, user, output folder
    ├── passive.sh    no credentials
    ├── active.sh     with credentials
    └── special.sh    workflow, SMB checks, results viewer
install.sh            native install, reads box.conf
box.conf              the single list of tools, every one pinned
tests/                one bats file per command group
```

`lib/installer.sh` and `lib/core.sh` disappear: their useful parts move to `base.sh`, the rest (in-script installs, pip, git clone) is removed.

## Commands

```
ghostline                                   menu
ghostline passive nmap --target 10.0.0.5
ghostline active bloodhound --target dc01 --domain corp.local --user alice
```

- Options: `--target`, `--domain`, `--user`, `--out`. The password is asked without echo, or read from `GHOSTLINE_PASSWORD`.
- The menu sets the same variables, then calls the same functions. No logic lives in `menu.sh`.
- Exit code: 0 on success, the tool's code on failure, 2 on bad usage.

## Code rules

1. `set -euo pipefail` in the entry point. A command that may fail is checked explicitly.
2. A success message is printed only when the tool returned 0. With `| tee`, `pipefail` carries the tool's status.
3. No install at run time. A missing tool prints: `<tool> is missing: add it to box.conf` and returns 1.
4. Input is validated before use: target (IPv4 or hostname), domain (dotted labels), user (no spaces or shell characters), output folder (relative, no `..`).
5. Secrets are never printed, logged or put in a file name. Most wrapped tools only take a password as an argument: that is a documented limit, visible only inside the box.
6. Comments only for a non-obvious why. Functions are short and named `<group>_<action>`.

## Install

- `box.conf` lists every tool: Debian packages in `packages=`, Python tools in `pipx=` (pinned, RedZone #35), nothing else.
- `install.sh` reads box.conf for a native install: apt for packages, pipx with the same pins for Python tools. A failure stops with the tool's name.
- CrackMapExec entries call `nxc` (NetExec), the maintained fork already supported by the code.

## Tests

- A fake tool on `PATH` records its arguments. Each command is tested for: the arguments passed, the output file, a failure reported as a failure, a missing tool reported with the box.conf hint.
- Validation is tested with bad values (shell characters, `..`, empty).
- No test against a real domain controller.
- CI stays shellcheck plus bats.

## Wiki

The GitHub wiki is rewritten in the same delivery: install through RedZone or `install.sh`, the commands, the menu. Pages that describe removed behaviour (`sudo ./install.sh` installing everything, pip hints) are updated or removed.

## Out of scope

- New tools (maintainer's decision, separate issue).
- Shared library across toolkits: each toolkit keeps its own copy of `base.sh`.

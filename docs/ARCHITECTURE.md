# Architecture

Ghostline wraps Active Directory enumeration tools behind one predictable
interface. Every action is a command; the menu is a thin layer that calls those
commands. This keeps the logic testable and the menu free of tool details.

## File layout

```
ghostline.sh          entry point: argv dispatch, else the menu
install.sh            native install, reads box.conf
box.conf              the single list of tools (packages + pipx)
lib/
├── base.sh           colors, logging, prompts, tool checks, input validation
├── menu.sh           ASCII art, banners, the interactive menu
└── cmd/
    ├── common.sh     option parsing, required inputs, the nmap wrapper
    ├── passive.sh    no credentials: nmap, enum4linux, rpc, ldap, dns
    ├── active.sh     with credentials: bloodhound, cme, adidns, getnpusers, ridenum
    └── special.sh    workflow, smbvulns, secretsdump, results
```

## Two ways in, one path

```
./ghostline.sh                      -> menu_loop (lib/menu.sh)
./ghostline.sh passive nmap --target X  -> cmd_passive -> passive_nmap
```

`ghostline.sh` dispatches the first argument to `cmd_passive`, `cmd_active` or
`cmd_special`. With no argument it opens the menu. The menu's config submenu
fills the shared context (`GL_TARGET`, `GL_DOMAIN`, `GL_USER`, `GL_OUT`,
`GHOSTLINE_PASSWORD`), then each menu entry calls the same action function the
command line would. No tool logic lives in `menu.sh`.

## Rules the code follows

- `set -euo pipefail` in `ghostline.sh`; libraries are source-only and guarded.
- A success line prints only after a return code of 0. Piped commands run under
  a function-local `set -o pipefail`, so the tool's status is what counts.
- No install at run time: a missing tool prints `<tool> is missing: add it to
  box.conf` and the action returns 1.
- Every value is validated before use (`valid_target`, `valid_domain`,
  `valid_user`, `valid_out`). Shell metacharacters and `..` are rejected.
- The password is never printed, logged or used in a file name. Most wrapped
  tools accept it only as an argument, so it is visible in `ps` inside the box:
  a documented limit, not a leak Ghostline adds.

## Colors

`lib/base.sh` defines the palette only when stdout is a TTY and `tput` is
available. Piped or redirected, every color is the empty string.

## Install

`install.sh` reads `box.conf`: `packages=` go through apt, `pipx=` specs are
each validated as pinned (`name==version` or `git+https://host/repo@ref`) then
installed in their own virtual environment. A failure stops with the tool named.
The same `box.conf` drives the RedZone box, so both installs match.

## CI

Three jobs on every push and PR:

1. `shellcheck`, severity warning, `-e SC1091 -e SC2034 -e SC2154`.
2. `bash -n` on every `.sh`.
3. Smoke test: sources `base.sh`, `cmd/*.sh` and `menu.sh`, asserts every public
   function is defined, and checks `./ghostline.sh --help`.
4. `bats tests/` runs the unit suite.

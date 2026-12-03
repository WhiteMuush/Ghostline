# Ghostline rework implementation plan

> **For agentic workers:** executed inline in-session, one issue = one branch = one PR. TDD per task. Steps use checkbox (`- [ ]`) syntax.

**Goal:** rewrite Ghostline so each menu entry is also a command, with one small shared base, validated input, no run-time installs, and the tool list pinned in box.conf.

**Architecture:** `ghostline.sh` parses argv: no arg opens the menu, otherwise it dispatches to a command. `lib/base.sh` holds log/die/ask/need/validation. `lib/menu.sh` only renders and calls commands. `lib/cmd/*.sh` hold the real work, one file per menu group.

**Tech Stack:** bash, bats, shellcheck. Tools from box.conf (apt packages + pipx, RedZone #35).

## Global Constraints

- `set -euo pipefail` in `ghostline.sh`. Every library is source-only and guarded.
- A success line prints only after a return code of 0. With `| tee`, rely on `pipefail`.
- No install at run time. A missing tool: `<tool> is missing: add it to box.conf`, return 1.
- Input validated before use: target (IPv4 or hostname), domain (dotted labels), user (no space/shell chars), out (relative, no `..`).
- Secrets never printed, logged or used in a file name.
- No em dash in any text. Comments only for a non-obvious why.
- Same tools as today. `nxc` replaces the crackmapexec/cme lookup.
- Each toolkit keeps its own copy of base.sh; no cross-repo library.

---

### Task 1: lib/base.sh (shared primitives + validation)

**Files:**
- Create: `lib/base.sh`
- Test: `tests/base.bats`

**Interfaces:**
- Produces: `log_step/info/warn/error/success`, `die <msg>` (stderr + exit 1), `ask <label> [default]`, `ask_secret <label>`, `need <tool>` (present? else hint+return 1), `valid_target`, `valid_domain`, `valid_user`, `valid_out`.

- [ ] Step 1: write `tests/base.bats`: valid/invalid cases for each `valid_*` (good: `10.0.0.5`, `dc01`, `corp.local`, `alice`, `out_ad`; bad: `10.0.0.5; id`, `..`, `a b`, empty, `$(id)`, `a/../b`). `need` returns 1 and prints the box.conf hint for a missing tool, 0 for `bash`.
- [ ] Step 2: run `bats tests/base.bats`, expect FAIL (file not found).
- [ ] Step 3: write `lib/base.sh`. Guard `GHOSTLINE_BASE_LOADED`. Colors TTY-aware (reuse core.sh block). `valid_*` use `[[ =~ ]]` anchored, reject on `..`. `need` checks `command -v`, else `log_warn "$1 is missing: add it to box.conf"; return 1`.
- [ ] Step 4: run `bats tests/base.bats`, expect PASS. `shellcheck lib/base.sh`.
- [ ] Step 5: commit `feat: lib/base.sh with validation (#5)`.

### Task 2: command layer, config + passive

**Files:**
- Create: `lib/cmd/config.sh`, `lib/cmd/passive.sh`
- Modify: `ghostline.sh` (argv dispatch)
- Test: `tests/passive.bats`

**Interfaces:**
- Consumes: Task 1.
- Produces: `cmd_passive <sub> [opts]` with subs `nmap rpc ldap dns enum4linux`. Shared option parse sets `GL_TARGET GL_DOMAIN GL_USER GL_OUT`. Each sub calls `need`, builds the real command, tees to `$GL_OUT/<name>.txt`, prints success only on 0.

- [ ] Step 1: write `tests/passive.bats` with a fake tool on PATH recording argv to a file. Assert nmap sub passes the AD ports and `-oA`, ldap sub builds the base DN, a sub with a missing tool returns 1 with the box.conf hint, a bad `--target` returns 2.
- [ ] Step 2: run `bats tests/passive.bats`, expect FAIL.
- [ ] Step 3: implement option parsing in `lib/cmd/passive.sh`, port the 5 passive actions from `lib/modules/passive.sh` (keep `safe_nmap`, `domain_to_basedn` moved into base.sh or passive.sh), wire `ghostline.sh` dispatch (`passive` -> `cmd_passive`), usage on unknown -> exit 2.
- [ ] Step 4: run `bats tests/passive.bats`, expect PASS. shellcheck.
- [ ] Step 5: commit `feat: passive commands + argv dispatch (#5)`.

### Task 3: active + special commands

**Files:**
- Create: `lib/cmd/active.sh`, `lib/cmd/special.sh`
- Modify: `ghostline.sh`
- Test: `tests/active.bats`, `tests/special.bats`

**Interfaces:**
- Consumes: Tasks 1-2.
- Produces: `cmd_active <sub>` (`bloodhound cme adidns getnpusers ridenum`, `cme`->`nxc`), `cmd_special <sub>` (`workflow smbvulns secretsdump results`). Password via `ask_secret` or `$GHOSTLINE_PASSWORD`.

- [ ] Step 1: write the two bats files: fake tool records argv (never asserts on the password value), each sub requires its inputs and reports a missing tool, `results` lists the out dir.
- [ ] Step 2: run both, expect FAIL.
- [ ] Step 3: port actions from `lib/modules/active.sh` and `special.sh`; `cme` sub resolves `nxc`; wire dispatch.
- [ ] Step 4: run both, expect PASS. shellcheck.
- [ ] Step 5: commit `feat: active + special commands (#5)`.

### Task 4: menu calls commands only

**Files:**
- Modify: `lib/menu.sh` (renamed from `lib/ui.sh`), `ghostline.sh`
- Remove: `lib/core.sh`, `lib/installer.sh`, `lib/modules/*`
- Test: `tests/menu.bats`

**Interfaces:**
- Consumes: Tasks 1-3.
- Produces: menu entries that set `GL_*` then call `cmd_*`. No tool logic in menu.sh.

- [ ] Step 1: write `tests/menu.bats`: banner renders for each menu type, a choice dispatches to the matching `cmd_*` (stub the cmd, assert it was called).
- [ ] Step 2: run, expect FAIL.
- [ ] Step 3: rename ui.sh to menu.sh, keep banners/ascii, replace the `handle_*` bodies with calls to `cmd_*`; delete core.sh, installer.sh, modules/. Move any kept helper into base.sh. Update old tests (helpers.bats, netcaps.bats) to load base.sh.
- [ ] Step 4: run full `bats tests/`, expect PASS. shellcheck every file. `bash -n`.
- [ ] Step 5: commit `refactor: menu calls commands, drop old libs (#5)`.

### Task 5: install.sh reads box.conf, pinned

**Files:**
- Modify: `box.conf`, `install.sh`
- Test: `tests/install.bats`

**Interfaces:**
- Consumes: box.conf keys `packages=`, `pipx=`.
- Produces: `install.sh` reads box.conf, apt-installs `packages`, pipx-installs each `pipx` spec, stops on first failure naming the tool. No git clone, no pip, no `--break-system-packages`, no broken-repo hacks.

- [ ] Step 1: write `tests/install.bats`: a parse function returns the package list and the pipx list from a sample box.conf; an unpinned pipx spec is rejected; a failing install exits non-zero with the tool name (fake apt/pipx on PATH).
- [ ] Step 2: run, expect FAIL.
- [ ] Step 3: add `pipx=` to box.conf with pinned specs (impacket==0.13.1, bloodhound==1.9.0, adidnsdump==1.5.0, ldapdomaindump==0.10.0, git+https://github.com/Pennyw0rth/NetExec@v1.5.1, git+https://github.com/cddmp/enum4linux-ng@v1.3.9, git+https://github.com/trustedsec/ridenum@<tag>); rewrite install.sh to the box.conf-driven flow.
- [ ] Step 4: run, expect PASS. shellcheck.
- [ ] Step 5: commit `feat: install.sh driven by box.conf, pinned (#5)`.

### Task 6: CI, docs, wiki

**Files:**
- Modify: `.github/workflows/ci.yml`, `docs/ARCHITECTURE.md`, `docs/ADDING_A_TOOL.md`, `README.md`
- Wiki: all pages

**Interfaces:**
- Consumes: the new layout.

- [ ] Step 1: update CI smoke test to source `lib/base.sh` + `lib/menu.sh` and run a command in `--help`/dry form; keep shellcheck + bash -n + `bats tests/`.
- [ ] Step 2: run `bats tests/` and shellcheck locally, expect PASS.
- [ ] Step 3: rewrite ARCHITECTURE.md (new tree, boot via argv), ADDING_A_TOOL.md (add to box.conf + a cmd sub), README quick start; rewrite the wiki pages (install via RedZone or install.sh, the commands, the menu), drop `sudo ./install.sh installs everything` and pip hints.
- [ ] Step 4: push wiki, confirm links resolve.
- [ ] Step 5: commit `docs: rework architecture, contributing, wiki (#5)`.

## Notes

- ridenum has no release tag: pin to a commit SHA (`git+https://github.com/trustedsec/ridenum@<sha>`), chosen at Task 5 from `git ls-remote`.
- Tasks ship as one PR against Ghostline `main` (small repo); label the issue Doing then Review. CI must be green before merge.

# Adding a tool to Ghostline

Adding a tool is two edits: install it through `box.conf`, and wire one action
function into a command group.

## 1. Declare the tool in `box.conf`

- A Debian package: add it to `packages=`.
- A Python tool: add it to `pipx=`, pinned. Either `name==version` from PyPI, or
  `git+https://host/repo@tag` (a tag or a commit). Unpinned specs are refused.

```ini
packages=nmap dnsrecon ldap-utils samba-common-bin smbclient my-pkg
pipx=impacket==0.13.1 git+https://github.com/owner/mytool@v1.2.3
```

`install.sh` and the RedZone box both read this file, so nothing else is needed
to install the tool.

## 2. Add the action function

Pick the group and open `lib/cmd/<group>.sh` (`passive`, `active` or `special`).
Every action follows the same shape:

```bash
passive_mytool() {
    require_target
    # require_domain / require_user / require_password as needed
    need mytool || return 1
    out_dir
    log_step "Running mytool..."
    local -; set -o pipefail
    if mytool "${GL_TARGET}" | tee "${GL_OUT}/mytool.txt"; then
        log_success "Results in ${GL_OUT}/mytool.txt"
    else
        log_error "mytool failed"; return 1
    fi
}
```

Then add the sub-command to the group's `cmd_<group>` case:

```bash
case "${sub}" in
    nmap)   passive_nmap ;;
    mytool) passive_mytool ;;
    ...
esac
```

## 3. Wire it into the menu (optional)

If it should appear in the interactive menu, add one line to the group's
`generate_<group>_menu` array in `lib/menu.sh`, and one case in `menu_dispatch`:

```bash
passive:6) passive_mytool ;;
```

The menu holds no tool logic: it only calls the action.

## 4. Add a test

Add a case to `tests/<group>.bats`. Use the fake-tool pattern already there: a
stub on `PATH` records its argv, so you assert the flags without running the
tool.

## Checklist before the PR

- [ ] Tool declared in `box.conf`, pinned if it is a `pipx` entry.
- [ ] Presence checked with `need`, which points at `box.conf` when missing.
- [ ] Input goes through `ask` / `ask_secret` and a `valid_*` check, never raw `read`.
- [ ] A success line prints only on a zero exit; piped commands use `set -o pipefail`.
- [ ] A bats test covers the new sub-command.
- [ ] `shellcheck -x` and `bats tests/` pass locally.
- [ ] English everywhere, no em dash.

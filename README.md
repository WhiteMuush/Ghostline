![Ghostline](https://github.com/user-attachments/assets/d71682ce-9cd3-4151-9f36-0a7b29d5985f)

<p align="center">
  <a href="LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/License-MIT-yellow.svg"></a>
  <a href=".github/workflows/ci.yml"><img alt="CI" src="https://github.com/WhiteMuush/Ghostline/actions/workflows/ci.yml/badge.svg"></a>
  <a href="docs/CONTRIBUTING.md"><img alt="PRs welcome" src="https://img.shields.io/badge/PRs-welcome-brightgreen.svg"></a>
  <a href="https://github.com/koalaman/shellcheck"><img alt="Shellcheck" src="https://img.shields.io/badge/lint-shellcheck-blue.svg"></a>
</p>

**Ghostline** drives a full Active Directory enumeration from one bash menu, or
from the command line. Set a target once, then run passive recon with no
credentials or authenticated enumeration when you have them, and every tool
writes to the same timestamped folder.

## Quick start

```bash
git clone https://github.com/WhiteMuush/Ghostline.git
cd Ghostline && chmod +x ghostline.sh
sudo ./install.sh   # Debian / Ubuntu / Kali: installs the tools from box.conf
./ghostline.sh      # open the menu
```

Every menu entry is also a command:

```bash
./ghostline.sh passive nmap --target 10.0.0.5 --out run1
./ghostline.sh active bloodhound --target dc01 --domain corp.local --user alice
```

Options: `--target`, `--domain`, `--user`, `--out`. The password comes from
`GHOSTLINE_PASSWORD` or is asked without echo. Run `./ghostline.sh --help` for
the full list.

On a Debian/Kali host Ghostline runs natively. Without a raw socket
(unprivileged user), nmap falls back to a connect scan automatically. On another
distro, run it through [RedZone](#redzone).

<img width="1533" height="813" alt="Ghostline menu" src="https://github.com/user-attachments/assets/18893b4d-298e-4551-88fc-75314cfc9d21" />

## What it runs

Set your target, domain and (optional) credentials once in the Configuration
menu; they show in every header and drive the tools below.

| Phase | Tools |
|---|---|
| **Passive** (no creds) | Nmap, enum4linux-ng, rpcclient, ldapsearch, dnsrecon |
| **Active** (creds) | BloodHound (bloodhound-python), NetExec (nxc), adidnsdump, Impacket (GetNPUsers), RID brute force (nxc) |
| **Special** | Automated full workflow, SMB vuln scan, domain secrets dump (secretsdump), results viewer |

Empty output from an anonymous module usually means the DC is hardened, a valid
finding, not a bug. Retry with credentials via Active Enumeration.

## Output

Every run writes to a timestamped folder (`ad_enum_YYYYMMDD_HHMMSS/`): Nmap in
all three formats, SMB/RPC/LDAP/DNS enumeration, CrackMapExec shares and users,
AD-integrated DNS, AS-REP roastable accounts, SMB vuln scan, domain secrets and
BloodHound `.json` files ready to upload.

## Project layout

```
ghostline.sh          entry point: argv dispatch, else the menu
install.sh            installs the tools listed in box.conf
box.conf              the single list of tools (packages + pipx)
lib/
├── base.sh           colors, logging, prompts, tool checks, input validation
├── menu.sh           ASCII art, banners, the interactive menu
└── cmd/              one file per group: common, passive, active, special
docs/                 ARCHITECTURE, ADDING_A_TOOL, CONTRIBUTING, SECURITY
```

See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) for the internals.

## Contributing

PRs welcome, see [docs/CONTRIBUTING.md](docs/CONTRIBUTING.md) for setup and the
checklist, and [docs/ADDING_A_TOOL.md](docs/ADDING_A_TOOL.md) to plug in a new
tool in under a page. Bug reports and tool requests use the
[issue templates](.github/ISSUE_TEMPLATE/); security issues go private via
[docs/SECURITY.md](docs/SECURITY.md).

## License

[MIT](LICENSE). Use only against systems you own or have explicit written
permission to test.

## RedZone

[RedZone](https://github.com/WhiteMuush/RedZone) runs any toolkit or script in a fresh, hardened Debian box, on any Linux distro. It is optional and installed separately: Ghostline never installs it and never asks for it.

- **Without RedZone**, `./ghostline.sh` runs directly on your machine, as described above.
- **With RedZone**, Ghostline runs isolated in a disposable container: non-root user, read-only system, no extra rights unless [`box.conf`](box.conf) declares them. Outputs stay on your machine in `~/.local/share/redzone/ghostline/`.

[`box.conf`](box.conf) declares what the box needs (packages, tools, rights). Once [RedZone is installed](https://github.com/WhiteMuush/RedZone#quick-start-local-build):

```bash
cd /path/to/Ghostline && redzone run .   # the first run registers the toolkit
redzone ghostline                          # afterwards, from any folder
```

The box installs exactly what [`box.conf`](box.conf) lists: Debian packages (nmap, dnsrecon, ldapsearch, rpcclient, smbclient) and pinned, pipx-isolated Python tools (Impacket, bloodhound-python, adidnsdump, NetExec, enum4linux-ng). No Kali repository: each Python tool lives in its own virtual environment at a pinned version. The box uses a private network and no added rights: AD enumeration only needs TCP and UDP. Results go to `~/.local/share/redzone/ghostline/`.

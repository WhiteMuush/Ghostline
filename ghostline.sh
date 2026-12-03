#!/usr/bin/env bash
# Ghostline - Active Directory enumeration toolkit.
# No argument opens the interactive menu; otherwise a command group runs.

set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
readonly SCRIPT_DIR

# shellcheck source=lib/base.sh
source "${SCRIPT_DIR}/lib/base.sh"
# shellcheck source=lib/cmd/common.sh
source "${SCRIPT_DIR}/lib/cmd/common.sh"
# shellcheck source=lib/cmd/passive.sh
source "${SCRIPT_DIR}/lib/cmd/passive.sh"
# shellcheck source=lib/cmd/active.sh
source "${SCRIPT_DIR}/lib/cmd/active.sh"
# shellcheck source=lib/cmd/special.sh
source "${SCRIPT_DIR}/lib/cmd/special.sh"
# shellcheck source=lib/menu.sh
source "${SCRIPT_DIR}/lib/menu.sh"

usage() {
    cat <<'USAGE'
Ghostline - Active Directory enumeration

  ghostline                      open the interactive menu
  ghostline passive <cmd> [opts] nmap | enum4linux | rpc | ldap | dns
  ghostline active  <cmd> [opts] bloodhound | cme | adidns | getnpusers | ridenum
  ghostline special <cmd> [opts] workflow | smbvulns | secretsdump | results

Options: --target <ip|host>  --domain <dom>  --user <name>  --out <folder>
The password is read from GHOSTLINE_PASSWORD or asked without echo.
Authorized targets only.
USAGE
}

main() {
    local group="${1:-}"
    case "${group}" in
        "")              menu_loop ;;
        passive)         shift; cmd_passive "$@" ;;
        active)          shift; cmd_active "$@" ;;
        special)         shift; cmd_special "$@" ;;
        -h|--help|help)  usage ;;
        *)               usage; usage_err "unknown command: ${group}" ;;
    esac
}

main "$@"

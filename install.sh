#!/usr/bin/env bash
# install.sh - native install for Ghostline, driven by box.conf. The same tool
# list feeds the RedZone box, so both installs match. Pinned only, fail loud.

set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
readonly SCRIPT_DIR
# shellcheck source=lib/base.sh
source "${SCRIPT_DIR}/lib/base.sh"

readonly BOX_CONF="${SCRIPT_DIR}/box.conf"
DRY_RUN=0

# box_value <file> <key>: the value of the first "key=..." line, or empty.
box_value() {
    local file="$1" key="$2" line
    while IFS= read -r line || [[ -n "${line}" ]]; do
        line="${line%%#*}"
        if [[ "${line}" =~ ^${key}=(.*)$ ]]; then
            printf '%s' "${BASH_REMATCH[1]}"
            return 0
        fi
    done < "${file}"
}

# pinned_pipx <spec>: 0 if name==version or git+https://host/repo@ref.
pinned_pipx() {
    local pypi='^[A-Za-z0-9][A-Za-z0-9._-]*==[A-Za-z0-9][A-Za-z0-9.+-]*$'
    local git='^git\+https://[A-Za-z0-9.-]+(/[A-Za-z0-9_.-]+)+@[A-Za-z0-9][A-Za-z0-9._/-]*$'
    [[ "$1" != *..* ]] || return 1
    [[ "$1" =~ ${pypi} || "$1" =~ ${git} ]]
}

# run_cmd <cmd...>: execute, or just print under --dry-run.
run_cmd() {
    if (( DRY_RUN )); then
        log_info "would run: $*"
    else
        "$@"
    fi
}

install_packages() {
    local pkgs; pkgs="$(box_value "${BOX_CONF}" packages)"
    [[ -n "${pkgs}" ]] || return 0
    log_step "Installing Debian packages: ${pkgs}"
    run_cmd apt-get update
    # shellcheck disable=SC2086  # the package list is a deliberate word split
    run_cmd env DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends ${pkgs} \
        || die "apt-get failed for: ${pkgs}"
}

install_pipx_tools() {
    local conf="${1:-${BOX_CONF}}" specs spec
    specs="$(box_value "${conf}" pipx)"
    [[ -n "${specs}" ]] || return 0
    # Validate every spec is pinned before touching the system.
    for spec in ${specs}; do
        pinned_pipx "${spec}" || die "not a pinned pipx spec: ${spec} (use name==version or git+https://host/repo@ref)"
    done
    command -v pipx >/dev/null 2>&1 || die "pipx is not installed: apt-get install pipx"
    for spec in ${specs}; do
        log_step "pipx install ${spec}"
        run_cmd pipx install "${spec}" || die "pipx install failed: ${spec}"
    done
}

main() {
    [[ "${1:-}" != --dry-run ]] || DRY_RUN=1
    if (( ! DRY_RUN )) && [[ "${EUID}" -ne 0 ]]; then
        die "run as root for the Debian packages (sudo ./install.sh), or use --dry-run"
    fi
    install_packages
    install_pipx_tools
    log_success "Ghostline tools installed. Run: ./ghostline.sh"
}

# Sourced by the test suite: run main only when executed directly.
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi

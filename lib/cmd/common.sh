#!/usr/bin/env bash
# lib/cmd/common.sh - option parsing, required inputs and the nmap wrapper,
# shared by every command group. Source-only, after lib/base.sh.

if [[ -n "${GHOSTLINE_CMD_COMMON_LOADED:-}" ]]; then
    return 0
fi
GHOSTLINE_CMD_COMMON_LOADED=1

GL_TARGET="" GL_DOMAIN="" GL_USER="" GL_OUT=""

# usage_err <msg>: a wrong invocation. Code 2 tells a caller it was misused.
usage_err() { log_error "$*"; exit 2; }

# parse_opts [--target v] [--domain v] [--user v] [--out v]: fill GL_*.
# Each value is validated here, so no command gets a tainted argument.
parse_opts() {
    GL_TARGET="" GL_DOMAIN="" GL_USER="" GL_OUT=""
    while (( $# )); do
        case "$1" in
            --target) GL_TARGET="${2:-}"; shift 2 || usage_err "--target needs a value" ;;
            --domain) GL_DOMAIN="${2:-}"; shift 2 || usage_err "--domain needs a value" ;;
            --user)   GL_USER="${2:-}";   shift 2 || usage_err "--user needs a value" ;;
            --out)    GL_OUT="${2:-}";    shift 2 || usage_err "--out needs a value" ;;
            *) usage_err "unknown option: $1" ;;
        esac
    done
    [[ -z "${GL_TARGET}" ]] || valid_target "${GL_TARGET}" || usage_err "invalid target: ${GL_TARGET}"
    [[ -z "${GL_DOMAIN}" ]] || valid_domain "${GL_DOMAIN}" || usage_err "invalid domain: ${GL_DOMAIN}"
    [[ -z "${GL_USER}" ]]   || valid_user "${GL_USER}"     || usage_err "invalid user: ${GL_USER}"
    [[ -z "${GL_OUT}" ]]    || valid_out "${GL_OUT}"       || usage_err "invalid out: ${GL_OUT}"
}

# require_target / require_domain / require_user: prompt when unset, then validate.
require_target() {
    [[ -n "${GL_TARGET}" ]] || GL_TARGET="$(ask 'Target IP or hostname')"
    valid_target "${GL_TARGET}" || die "invalid target: ${GL_TARGET}"
}
require_domain() {
    [[ -n "${GL_DOMAIN}" ]] || GL_DOMAIN="$(ask 'Domain, e.g. corp.local')"
    valid_domain "${GL_DOMAIN}" || die "invalid domain: ${GL_DOMAIN}"
}
require_user() {
    [[ -n "${GL_USER}" ]] || GL_USER="$(ask 'Username')"
    valid_user "${GL_USER}" || die "invalid user: ${GL_USER}"
}

# require_password: GHOSTLINE_PASSWORD if set, else asked without echo.
# Kept out of GL_* so it is never printed by a usage or debug line.
require_password() {
    if [[ -z "${GHOSTLINE_PASSWORD:-}" ]]; then
        GHOSTLINE_PASSWORD="$(ask_secret 'Password')"
    fi
    [[ -n "${GHOSTLINE_PASSWORD}" ]] || die "a password is required"
}

# out_dir: default the output folder and create it. Prints nothing on stdout.
out_dir() {
    [[ -n "${GL_OUT}" ]] || GL_OUT="ad_enum_$(date +%Y%m%d_%H%M%S)"
    mkdir -p "${GL_OUT}"
}

# One raw-socket probe decides whether nmap must run unprivileged.
has_raw_socket() {
    case "${_GHOSTLINE_RAW_SOCKET:-}" in
        yes) return 0 ;;
        no)  return 1 ;;
    esac
    local rc=1
    if command -v python3 >/dev/null 2>&1; then
        python3 - <<'PY' 2>/dev/null
import socket, sys
try:
    socket.socket(socket.AF_INET, socket.SOCK_RAW, socket.IPPROTO_TCP).close()
except OSError:
    sys.exit(1)
PY
        rc=$?
    fi
    if (( rc == 0 )); then _GHOSTLINE_RAW_SOCKET=yes; else _GHOSTLINE_RAW_SOCKET=no; fi
    return "${rc}"
}

# safe_nmap <args>: add --unprivileged when no raw socket is available.
safe_nmap() {
    local -a priv=()
    if ! has_raw_socket; then
        priv+=(--unprivileged)
        if [[ -z "${_GHOSTLINE_NMAP_NOTICE:-}" ]]; then
            log_warn "No raw socket; nmap runs an unprivileged TCP connect scan."
            _GHOSTLINE_NMAP_NOTICE=1
        fi
    fi
    nmap "${priv[@]}" "$@"
}

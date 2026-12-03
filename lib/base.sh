#!/usr/bin/env bash
# lib/base.sh - shared primitives for Ghostline: colors, logging, prompts,
# tool checks and input validation. Sourced by the entry point and commands.

if [[ -n "${GHOSTLINE_BASE_LOADED:-}" ]]; then
    return 0
fi
GHOSTLINE_BASE_LOADED=1

if [[ -t 1 ]] && command -v tput >/dev/null 2>&1 \
        && [[ -n "${TERM:-}" && "${TERM}" != dumb ]]; then
    RESET="$(tput sgr0)"; BOLD="$(tput bold)"; DIM="$(tput dim)"
    RED="$(tput setaf 1)"; GREEN="$(tput setaf 2)"; YELLOW="$(tput setaf 3)"
    BLUE="$(tput setaf 4)"; CYAN="$(tput setaf 6)"; MAGENTA="$(tput setaf 13)"
else
    RESET=""; BOLD=""; DIM=""; RED=""; GREEN=""; YELLOW=""; BLUE=""; CYAN=""; MAGENTA=""
fi
# shellcheck disable=SC2034  # BOLD, DIM, MAGENTA are used by lib/menu.sh
readonly RESET BOLD DIM RED GREEN YELLOW BLUE CYAN MAGENTA

# Diagnostics always go to stderr: callers capture a command's stdout for data.
log_step()    { printf '%b[*]%b %s\n' "${BLUE}"   "${RESET}" "$*" >&2; }
log_info()    { printf '%b[i]%b %s\n' "${CYAN}"   "${RESET}" "$*" >&2; }
log_warn()    { printf '%b[!]%b %s\n' "${YELLOW}" "${RESET}" "$*" >&2; }
log_error()   { printf '%b[-]%b %s\n' "${RED}"    "${RESET}" "$*" >&2; }
log_success() { printf '%b[+]%b %s\n' "${GREEN}"  "${RESET}" "$*" >&2; }

# die <msg>: report and stop the whole run.
die() { log_error "$*"; exit 1; }

# ask <label> [default]: one visible value. read's prompt goes to stderr,
# so only the value reaches a capturing caller on stdout.
ask() {
    local label="$1" default="${2:-}" reply
    if [[ -n "${default}" ]]; then
        read -rp "${label} [${default}]: " reply
        printf '%s' "${reply:-$default}"
    else
        read -rp "${label}: " reply
        printf '%s' "${reply}"
    fi
}

# ask_secret <label>: one value without echo. The value is never logged.
ask_secret() {
    local reply
    read -rsp "$1: " reply
    printf '\n' >&2
    printf '%s' "${reply}"
}

# need <tool>: 0 if callable, else a message pointing at box.conf and 1.
need() {
    command -v "$1" >/dev/null 2>&1 && return 0
    log_warn "$1 is missing: add it to box.conf"
    return 1
}

# A target is an IPv4 or a hostname label chain. No shell metacharacters pass.
valid_target() { [[ "$1" =~ ^[A-Za-z0-9]([A-Za-z0-9.-]*[A-Za-z0-9])?$ ]]; }

# A domain is dotted labels, letters, digits and dashes only.
valid_domain() { [[ "$1" =~ ^[A-Za-z0-9]([A-Za-z0-9-]*[A-Za-z0-9])?(\.[A-Za-z0-9]([A-Za-z0-9-]*[A-Za-z0-9])?)*$ ]]; }

# A username, optionally DOMAIN-prefixed. No spaces, no shell metacharacters.
valid_user() { [[ "$1" =~ ^[A-Za-z0-9._-]+(\\[A-Za-z0-9._-]+)?$ ]]; }

# An output folder: a relative name, no slash, no traversal.
valid_out() { [[ "$1" =~ ^[A-Za-z0-9._-]+$ && "$1" != .. ]]; }

# Convert corp.local into dc=corp,dc=local for an LDAP base DN.
domain_to_basedn() { printf 'dc=%s' "${1//./,dc=}"; }

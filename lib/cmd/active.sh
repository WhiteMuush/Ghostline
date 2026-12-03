#!/usr/bin/env bash
# lib/cmd/active.sh - authenticated enumeration (credentials required).
# Source-only, after lib/base.sh and lib/cmd/common.sh.

if [[ -n "${GHOSTLINE_CMD_ACTIVE_LOADED:-}" ]]; then
    return 0
fi
GHOSTLINE_CMD_ACTIVE_LOADED=1

active_bloodhound() {
    require_target; require_domain; require_user; require_password
    need bloodhound-python || return 1
    out_dir
    log_step "Collecting BloodHound data..."
    if bloodhound-python -u "${GL_USER}" -p "${GHOSTLINE_PASSWORD}" \
            -d "${GL_DOMAIN}" -ns "${GL_TARGET}" -c all --zip -o "${GL_OUT}"; then
        log_success "JSON files in ${GL_OUT}"
    else
        log_error "bloodhound-python failed"; return 1
    fi
}

active_cme() {
    require_target; require_user; require_password
    need nxc || return 1
    out_dir
    log_step "Running nxc SMB enumeration..."
    local -; set -o pipefail
    nxc smb "${GL_TARGET}" -u "${GL_USER}" -p "${GHOSTLINE_PASSWORD}" --shares \
        | tee "${GL_OUT}/nxc_shares.txt" || { log_error "nxc failed"; return 1; }
    nxc smb "${GL_TARGET}" -u "${GL_USER}" -p "${GHOSTLINE_PASSWORD}" --users \
        | tee "${GL_OUT}/nxc_users.txt" || { log_error "nxc failed"; return 1; }
    log_success "Results in ${GL_OUT}"
}

active_adidns() {
    require_target; require_domain; require_user; require_password
    need adidnsdump || return 1
    out_dir
    log_step "Dumping DNS records..."
    if adidnsdump -u "${GL_DOMAIN}\\${GL_USER}" -p "${GHOSTLINE_PASSWORD}" \
            "${GL_TARGET}" -r --output "${GL_OUT}/dns.csv"; then
        log_success "DNS records in ${GL_OUT}/dns.csv"
    else
        log_error "adidnsdump failed"; return 1
    fi
}

active_getnpusers() {
    require_target; require_domain
    need impacket-GetNPUsers || return 1
    out_dir
    log_step "Searching for AS-REP roastable accounts..."
    local -; set -o pipefail
    if impacket-GetNPUsers "${GL_DOMAIN}/" -dc-ip "${GL_TARGET}" -no-pass \
            | tee "${GL_OUT}/asreproast.txt"; then
        log_success "Results in ${GL_OUT}/asreproast.txt"
    else
        log_error "impacket-GetNPUsers failed"; return 1
    fi
}

# RID brute force through NetExec, which replaces the unpackageable ridenum.
active_ridenum() {
    require_target; require_user; require_password
    need nxc || return 1
    out_dir
    log_step "Brute-forcing RIDs with nxc..."
    local -; set -o pipefail
    if nxc smb "${GL_TARGET}" -u "${GL_USER}" -p "${GHOSTLINE_PASSWORD}" --rid-brute \
            | tee "${GL_OUT}/rids.txt"; then
        log_success "Results in ${GL_OUT}/rids.txt"
    else
        log_error "nxc failed"; return 1
    fi
}

# cmd_active <sub> [options]: entry point for the active group.
cmd_active() {
    local sub="${1:-}"; shift || true
    parse_opts "$@"
    case "${sub}" in
        bloodhound) active_bloodhound ;;
        cme)        active_cme ;;
        adidns)     active_adidns ;;
        getnpusers) active_getnpusers ;;
        ridenum)    active_ridenum ;;
        *)          usage_err "unknown active command: ${sub:-<none>}" ;;
    esac
}

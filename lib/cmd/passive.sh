#!/usr/bin/env bash
# lib/cmd/passive.sh - unauthenticated reconnaissance. Source-only, after
# lib/base.sh and lib/cmd/common.sh.

if [[ -n "${GHOSTLINE_CMD_PASSIVE_LOADED:-}" ]]; then
    return 0
fi
GHOSTLINE_CMD_PASSIVE_LOADED=1

passive_nmap() {
    require_target
    need nmap || return 1
    out_dir
    log_step "Scanning AD ports on ${GL_TARGET}..."
    if safe_nmap -p 88,135,139,389,445,464,636,3268,3269,5985 -sV -sC \
            -oA "${GL_OUT}/nmap_ad" "${GL_TARGET}"; then
        log_success "Results in ${GL_OUT}/nmap_ad.*"
    else
        log_error "nmap failed"; return 1
    fi
}

passive_enum4linux() {
    require_target
    need enum4linux-ng || return 1
    out_dir
    log_step "Running enum4linux-ng..."
    local -; set -o pipefail
    if enum4linux-ng -A "${GL_TARGET}" | tee "${GL_OUT}/enum4linux-ng.txt"; then
        log_success "Results in ${GL_OUT}/enum4linux-ng.txt"
    else
        log_error "enum4linux-ng failed"; return 1
    fi
}

passive_rpc() {
    require_target
    need rpcclient || return 1
    out_dir
    log_step "Attempting an RPC null session..."
    local -; set -o pipefail
    if printf '%s\n' srvinfo enumdomusers enumdomgroups exit \
            | rpcclient -U "" "${GL_TARGET}" -N | tee "${GL_OUT}/rpcclient.txt"; then
        log_success "Results in ${GL_OUT}/rpcclient.txt"
    else
        log_error "rpcclient failed"; return 1
    fi
}

passive_ldap() {
    require_target
    require_domain
    need ldapsearch || return 1
    out_dir
    local base_dn
    base_dn="$(domain_to_basedn "${GL_DOMAIN}")"
    log_step "Querying LDAP (base ${base_dn})..."
    local -; set -o pipefail
    if ldapsearch -x -H "ldap://${GL_TARGET}" -b "${base_dn}" "(objectclass=*)" \
            | tee "${GL_OUT}/ldap.txt"; then
        log_success "Results in ${GL_OUT}/ldap.txt"
    else
        log_error "ldapsearch failed"; return 1
    fi
}

passive_dns() {
    require_target
    require_domain
    need dnsrecon || return 1
    out_dir
    log_step "Running dnsrecon..."
    local -; set -o pipefail
    if dnsrecon -d "${GL_DOMAIN}" -n "${GL_TARGET}" | tee "${GL_OUT}/dnsrecon.txt"; then
        log_success "Results in ${GL_OUT}/dnsrecon.txt"
    else
        log_error "dnsrecon failed"; return 1
    fi
}

# cmd_passive <sub> [options]: entry point for the passive group.
cmd_passive() {
    local sub="${1:-}"; shift || true
    parse_opts "$@"
    case "${sub}" in
        nmap)       passive_nmap ;;
        enum4linux) passive_enum4linux ;;
        rpc)        passive_rpc ;;
        ldap)       passive_ldap ;;
        dns)        passive_dns ;;
        *)          usage_err "unknown passive command: ${sub:-<none>}" ;;
    esac
}

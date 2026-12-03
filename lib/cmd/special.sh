#!/usr/bin/env bash
# lib/cmd/special.sh - automated workflow, SMB checks, secrets dump and the
# results viewer. Source-only, after lib/base.sh and lib/cmd/common.sh.

if [[ -n "${GHOSTLINE_CMD_SPECIAL_LOADED:-}" ]]; then
    return 0
fi
GHOSTLINE_CMD_SPECIAL_LOADED=1

# One unauthenticated sweep. A missing tool is skipped, not fatal.
special_workflow() {
    require_target
    out_dir
    log_step "Automated enumeration workflow..."
    if need nmap; then
        log_step "Phase 1: network scan"
        safe_nmap -p 88,135,139,389,445 -sV -oA "${GL_OUT}/nmap" "${GL_TARGET}" || true
    fi
    if need enum4linux-ng; then
        log_step "Phase 2: SMB enumeration"
        enum4linux-ng -A "${GL_TARGET}" > "${GL_OUT}/enum4linux.txt" || true
    fi
    if need rpcclient; then
        log_step "Phase 3: RPC enumeration"
        printf '%s\n' enumdomusers exit \
            | rpcclient -U "" "${GL_TARGET}" -N > "${GL_OUT}/rpc.txt" || true
    fi
    log_success "Workflow complete. Results in ${GL_OUT}"
}

special_smbvulns() {
    require_target
    need nmap || return 1
    out_dir
    log_step "Scanning for SMB vulnerabilities..."
    if safe_nmap -p 445 --script 'smb-vuln*' -oA "${GL_OUT}/smb_vulns" "${GL_TARGET}"; then
        log_success "Results in ${GL_OUT}/smb_vulns.*"
    else
        log_error "nmap failed"; return 1
    fi
}

special_secretsdump() {
    require_target; require_domain; require_user; require_password
    need impacket-secretsdump || return 1
    out_dir
    log_warn "This needs elevated privileges on the target."
    log_step "Dumping secrets..."
    local -; set -o pipefail
    if impacket-secretsdump \
            "${GL_DOMAIN}/${GL_USER}:${GHOSTLINE_PASSWORD}@${GL_TARGET}" \
            | tee "${GL_OUT}/secrets.txt"; then
        log_success "Results in ${GL_OUT}/secrets.txt"
    else
        log_error "impacket-secretsdump failed"; return 1
    fi
}

special_results() {
    [[ -n "${GL_OUT}" ]] || GL_OUT="ad_enum_$(date +%Y%m%d_%H%M%S)"
    if [[ -d "${GL_OUT}" ]]; then
        log_info "Files in ${GL_OUT}:"
        ls -lh "${GL_OUT}"
    else
        log_warn "No results folder at ${GL_OUT}"
    fi
}

# cmd_special <sub> [options]: entry point for the special group.
cmd_special() {
    local sub="${1:-}"; shift || true
    parse_opts "$@"
    case "${sub}" in
        workflow)    special_workflow ;;
        smbvulns)    special_smbvulns ;;
        secretsdump) special_secretsdump ;;
        results)     special_results ;;
        *)           usage_err "unknown special command: ${sub:-<none>}" ;;
    esac
}

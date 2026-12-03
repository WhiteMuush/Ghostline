#!/usr/bin/env bats
# tests/passive.bats - passive commands. A fake tool on PATH records its argv;
# no real scan or query ever runs.

setup() {
    GHOSTLINE_ROOT="$(cd "$(dirname "${BATS_TEST_FILENAME}")/.." && pwd -P)"
    export TERM="${TERM:-xterm}"
    source "${GHOSTLINE_ROOT}/lib/base.sh"
    source "${GHOSTLINE_ROOT}/lib/cmd/common.sh"
    source "${GHOSTLINE_ROOT}/lib/cmd/passive.sh"

    BIN="${BATS_TEST_TMPDIR}/bin"
    REC="${BATS_TEST_TMPDIR}/argv"
    mkdir -p "${BIN}"
    cd "${BATS_TEST_TMPDIR}"
    # has_raw_socket is probed once; force the unprivileged-free path.
    _GHOSTLINE_RAW_SOCKET=yes
}

# fake <name>: a stub that appends "name <args>" to REC and exits 0.
fake() {
    cat > "${BIN}/$1" <<EOF
#!/usr/bin/env bash
printf '%s %s\n' "$1" "\$*" >> "${REC}"
EOF
    chmod +x "${BIN}/$1"
    PATH="${BIN}:${PATH}"
}

@test "nmap: scans the AD ports and writes with -oA" {
    fake nmap
    run cmd_passive nmap --target 10.0.0.5 --out scan
    [ "$status" -eq 0 ]
    [[ "$(cat "${REC}")" == *"-p 88,135,139,389,445,464,636,3268,3269,5985"* ]]
    [[ "$(cat "${REC}")" == *"-oA scan/nmap_ad 10.0.0.5"* ]]
}

@test "ldap: queries with the base DN built from the domain" {
    fake ldapsearch
    run cmd_passive ldap --target dc01 --domain corp.local --out scan
    [ "$status" -eq 0 ]
    [[ "$(cat "${REC}")" == *"-b dc=corp,dc=local"* ]]
}

@test "a missing tool returns non-zero and points at box.conf" {
    run cmd_passive dns --target dc01 --domain corp.local --out scan
    [ "$status" -ne 0 ]
    [[ "$output" == *"box.conf"* ]]
}

@test "a bad target is refused with usage code 2" {
    run cmd_passive nmap --target '10.0.0.5; id' --out scan
    [ "$status" -eq 2 ]
}

@test "an unknown passive sub-command is usage code 2" {
    run cmd_passive nope --target dc01
    [ "$status" -eq 2 ]
}

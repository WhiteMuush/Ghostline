#!/usr/bin/env bats
# tests/special.bats - workflow, SMB checks, secrets dump, results viewer.

setup() {
    GHOSTLINE_ROOT="$(cd "$(dirname "${BATS_TEST_FILENAME}")/.." && pwd -P)"
    export TERM="${TERM:-xterm}"
    source "${GHOSTLINE_ROOT}/lib/base.sh"
    source "${GHOSTLINE_ROOT}/lib/cmd/common.sh"
    source "${GHOSTLINE_ROOT}/lib/cmd/special.sh"

    BIN="${BATS_TEST_TMPDIR}/bin"
    REC="${BATS_TEST_TMPDIR}/argv"
    mkdir -p "${BIN}"
    cd "${BATS_TEST_TMPDIR}"
    _GHOSTLINE_RAW_SOCKET=yes
    export GHOSTLINE_PASSWORD="s3cret"
}

fake() {
    cat > "${BIN}/$1" <<EOF
#!/usr/bin/env bash
printf '%s %s\n' "$1" "\$*" >> "${REC}"
EOF
    chmod +x "${BIN}/$1"
    PATH="${BIN}:${PATH}"
}

@test "smbvulns runs the nmap smb-vuln scripts on port 445" {
    fake nmap
    run cmd_special smbvulns --target 10.0.0.5 --out scan
    [ "$status" -eq 0 ]
    [[ "$(cat "${REC}")" == *"-p 445"* ]]
    [[ "$(cat "${REC}")" == *"smb-vuln*"* ]]
}

@test "results lists the output folder" {
    mkdir -p scan
    : > scan/nmap_ad.nmap
    run cmd_special results --out scan
    [ "$status" -eq 0 ]
    [[ "$output" == *"nmap_ad.nmap"* ]]
}

@test "an unknown special sub-command is usage code 2" {
    run cmd_special nope --target dc01
    [ "$status" -eq 2 ]
}

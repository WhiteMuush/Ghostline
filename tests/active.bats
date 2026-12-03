#!/usr/bin/env bats
# tests/active.bats - authenticated commands. A fake tool records its argv.
# The password value is never asserted on, only that the tool ran.

setup() {
    GHOSTLINE_ROOT="$(cd "$(dirname "${BATS_TEST_FILENAME}")/.." && pwd -P)"
    export TERM="${TERM:-xterm}"
    source "${GHOSTLINE_ROOT}/lib/base.sh"
    source "${GHOSTLINE_ROOT}/lib/cmd/common.sh"
    source "${GHOSTLINE_ROOT}/lib/cmd/active.sh"

    BIN="${BATS_TEST_TMPDIR}/bin"
    REC="${BATS_TEST_TMPDIR}/argv"
    mkdir -p "${BIN}"
    cd "${BATS_TEST_TMPDIR}"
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

@test "bloodhound: collects all with the given domain and nameserver" {
    fake bloodhound-python
    run cmd_active bloodhound --target dc01 --domain corp.local --user alice --out scan
    [ "$status" -eq 0 ]
    [[ "$(cat "${REC}")" == *"-d corp.local"* ]]
    [[ "$(cat "${REC}")" == *"-ns dc01"* ]]
    [[ "$(cat "${REC}")" == *"-c all"* ]]
}

@test "cme maps to nxc smb with the shares and users flags" {
    fake nxc
    run cmd_active cme --target 10.0.0.5 --user alice --out scan
    [ "$status" -eq 0 ]
    [[ "$(cat "${REC}")" == *"smb 10.0.0.5"* ]]
    [[ "$(cat "${REC}")" == *"--shares"* ]]
    [[ "$(cat "${REC}")" == *"--users"* ]]
}

@test "a missing tool returns non-zero and points at box.conf" {
    run cmd_active adidns --target dc01 --domain corp.local --user alice --out scan
    [ "$status" -ne 0 ]
    [[ "$output" == *"box.conf"* ]]
}

@test "ridenum maps to nxc --rid-brute" {
    fake nxc
    run cmd_active ridenum --target dc01 --user alice --out scan
    [ "$status" -eq 0 ]
    [[ "$(cat "${REC}")" == *"--rid-brute"* ]]
}

@test "an unknown active sub-command is usage code 2" {
    run cmd_active nope --target dc01
    [ "$status" -eq 2 ]
}

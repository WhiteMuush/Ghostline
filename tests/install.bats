#!/usr/bin/env bats
# tests/install.bats - install.sh reads box.conf and installs pinned tools.
# apt and pipx are faked; nothing is really installed.

setup() {
    GHOSTLINE_ROOT="$(cd "$(dirname "${BATS_TEST_FILENAME}")/.." && pwd -P)"
    export TERM="${TERM:-xterm}"
    # Source the script for its functions only; main must not run.
    source "${GHOSTLINE_ROOT}/install.sh"

    BIN="${BATS_TEST_TMPDIR}/bin"
    CONF="${BATS_TEST_TMPDIR}/box.conf"
    mkdir -p "${BIN}"
    cd "${BATS_TEST_TMPDIR}"
    cat > "${CONF}" <<'EOF'
name=demo
entry=run.sh
packages=nmap ldap-utils
pipx=impacket==0.13.1 git+https://github.com/x/y@v1.0
EOF
}

@test "box_value reads a key and is empty for an absent one" {
    [ "$(box_value "${CONF}" packages)" = "nmap ldap-utils" ]
    [ "$(box_value "${CONF}" caps)" = "" ]
}

@test "pinned_pipx accepts a version pin and a git ref" {
    pinned_pipx 'impacket==0.13.1'
    pinned_pipx 'git+https://github.com/x/y@v1.0'
}

@test "pinned_pipx rejects an unpinned spec" {
    run pinned_pipx 'impacket'
    [ "$status" -ne 0 ]
    run pinned_pipx 'git+https://github.com/x/y'
    [ "$status" -ne 0 ]
}

@test "install_pipx_tools installs each pinned spec" {
    cat > "${BIN}/pipx" <<EOF
#!/usr/bin/env bash
printf '%s\n' "\$*" >> "${BATS_TEST_TMPDIR}/pipx.log"
EOF
    chmod +x "${BIN}/pipx"
    PATH="${BIN}:${PATH}"
    run install_pipx_tools "${CONF}"
    [ "$status" -eq 0 ]
    [[ "$(cat "${BATS_TEST_TMPDIR}/pipx.log")" == *"install impacket==0.13.1"* ]]
    [[ "$(cat "${BATS_TEST_TMPDIR}/pipx.log")" == *"install git+https://github.com/x/y@v1.0"* ]]
}

@test "install_pipx_tools stops with the tool name when pipx fails" {
    cat > "${BIN}/pipx" <<'EOF'
#!/usr/bin/env bash
exit 1
EOF
    chmod +x "${BIN}/pipx"
    PATH="${BIN}:${PATH}"
    run install_pipx_tools "${CONF}"
    [ "$status" -ne 0 ]
    [[ "$output" == *"impacket==0.13.1"* ]]
}

@test "install_pipx_tools refuses an unpinned box.conf spec" {
    printf 'name=d\nentry=r.sh\npipx=impacket\n' > "${CONF}"
    run install_pipx_tools "${CONF}"
    [ "$status" -ne 0 ]
    [[ "$output" == *"pinned"* ]]
}

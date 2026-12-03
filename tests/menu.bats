#!/usr/bin/env bats
# tests/menu.bats - the menu only renders and dispatches; it holds no tool logic.

setup() {
    GHOSTLINE_ROOT="$(cd "$(dirname "${BATS_TEST_FILENAME}")/.." && pwd -P)"
    export TERM="${TERM:-xterm}"
    source "${GHOSTLINE_ROOT}/lib/base.sh"
    source "${GHOSTLINE_ROOT}/lib/cmd/common.sh"
    source "${GHOSTLINE_ROOT}/lib/cmd/passive.sh"
    source "${GHOSTLINE_ROOT}/lib/cmd/active.sh"
    source "${GHOSTLINE_ROOT}/lib/cmd/special.sh"
    source "${GHOSTLINE_ROOT}/lib/menu.sh"
}

@test "the main banner renders and shows the configuration block" {
    run display_banner_with_menu main
    [ "$status" -eq 0 ]
    [[ "$output" == *"Configuration"* ]]
}

@test "an unknown menu type is refused" {
    run display_banner_with_menu bogus
    [ "$status" -ne 0 ]
}

@test "menu_dispatch calls the matching action" {
    passive_nmap() { echo CALLED_NMAP; }
    active_cme()   { echo CALLED_CME; }
    run menu_dispatch passive 1
    [ "$status" -eq 0 ]
    [ "$output" = CALLED_NMAP ]
    run menu_dispatch active 2
    [ "$output" = CALLED_CME ]
}

@test "menu_dispatch returns non-zero for an unknown choice" {
    run menu_dispatch passive 9
    [ "$status" -ne 0 ]
}

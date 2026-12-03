#!/usr/bin/env bats
# tests/base.bats - shared primitives and input validation in lib/base.sh.

setup() {
    GHOSTLINE_ROOT="$(cd "$(dirname "${BATS_TEST_FILENAME}")/.." && pwd -P)"
    export TERM="${TERM:-xterm}"
    # shellcheck source=../lib/base.sh
    source "${GHOSTLINE_ROOT}/lib/base.sh"
}

# --- valid_target -----------------------------------------------------------

@test "valid_target: accepts an IPv4 and a hostname" {
    valid_target 10.0.0.5
    valid_target dc01
    valid_target dc01.corp.local
}

@test "valid_target: rejects shell characters and empties" {
    run valid_target '10.0.0.5; id'
    [ "$status" -ne 0 ]
    run valid_target '$(id)'
    [ "$status" -ne 0 ]
    run valid_target ''
    [ "$status" -ne 0 ]
}

# --- valid_domain -----------------------------------------------------------

@test "valid_domain: accepts dotted labels" {
    valid_domain corp.local
    valid_domain ad.corp.example.com
}

@test "valid_domain: rejects spaces and shell characters" {
    run valid_domain 'corp local'
    [ "$status" -ne 0 ]
    run valid_domain 'corp.local|id'
    [ "$status" -ne 0 ]
}

# --- valid_user -------------------------------------------------------------

@test "valid_user: accepts a plain username" {
    valid_user alice
    valid_user 'CORP\alice'
}

@test "valid_user: rejects spaces and shell characters" {
    run valid_user 'a b'
    [ "$status" -ne 0 ]
    run valid_user 'alice;id'
    [ "$status" -ne 0 ]
    run valid_user ''
    [ "$status" -ne 0 ]
}

# --- valid_out --------------------------------------------------------------

@test "valid_out: accepts a relative folder name" {
    valid_out out_ad
    valid_out ad_enum_20261203
}

@test "valid_out: rejects traversal and absolute paths" {
    run valid_out '..'
    [ "$status" -ne 0 ]
    run valid_out 'a/../b'
    [ "$status" -ne 0 ]
    run valid_out '/etc/passwd'
    [ "$status" -ne 0 ]
}

# --- need -------------------------------------------------------------------

@test "need: succeeds for a present tool" {
    run need bash
    [ "$status" -eq 0 ]
}

@test "need: fails for a missing tool with the box.conf hint" {
    run need definitely-not-here-42
    [ "$status" -ne 0 ]
    [[ "$output" == *"box.conf"* ]]
}

# --- domain_to_basedn -------------------------------------------------------

@test "domain_to_basedn: converts a dotted domain" {
    [ "$(domain_to_basedn corp.local)" = "dc=corp,dc=local" ]
}

#!/usr/bin/env bash
# lib/menu.sh - ASCII art, banners and the interactive menu. Each entry only
# sets the shared context then calls a command action; no tool logic lives here.

if [[ -n "${GHOSTLINE_MENU_LOADED:-}" ]]; then
    return 0
fi
GHOSTLINE_MENU_LOADED=1

# ---------------------------------------------------------------------------
# Decorative ASCII raven displayed alongside each menu.
# ---------------------------------------------------------------------------
GHOSTLINE_ASCII_ART=$(cat <<'ASCII'
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢀⣠⢖⣠⣄⡀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣀⣤⣾⣿⣿⠎⠀⠀⠹⡀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢀⣤⣾⣿⣿⣿⣿⢿⣤⠴⠒⢦⡇⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢀⣠⣾⣿⣿⣿⣿⠿⠛⠁⠸⡇⠀⠀⠀⡇⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣀⣴⣿⣿⣿⣿⠿⠋⠁⠀⠀⠀⠀⣧⠀⠀⠀⡇⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢀⣤⣶⣶⠂⠾⠿⣿⣿⡿⠛⠁⠀⠀⠀⠀⠀⠀⠀⣿⠀⠀⠀⢠⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣴⣿⣿⣿⣿⣿⣷⣤⡀⠈⠉⠑⠒⠤⢀⡀⠀⠀⠀⠀⣿⠀⠀⠀⣼⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢀⣾⣿⣿⣿⠟⠿⠿⢿⣿⣿⣆⠀⠀⠀⠀⠀⠈⠑⢄⠀⠀⣿⠀⠀⠀⡏⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣾⣿⣿⣿⡏⡄⠀⠀⠀⠈⠻⣿⣧⠀⠀⠀⠀⠀⠀⠀⢳⠀⣿⠀⠀⠀⡇⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢸⣿⣿⣿⣿⡀⣷⠄⠀⠀⠀⠀⠙⢿⣇⡀⠀⠀⠀⠀⠀⠀⣷⡇⠀⠀⢸⡇⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢀⣾⣿⣿⣿⡿⠐⣁⣀⣀⢀⣾⣤⢤⣶⣿⣿⣦⡀⠀⠀⠀⠀⢸⠇⠀⠀⡾⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣠⣿⣿⣿⣿⣿⣇⣾⣿⣿⣿⡇⠀⠻⣽⣿⣿⣿⡿⠿⣦⠀⠀⠀⡟⠀⠀⢰⠇⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⣼⣿⣿⣿⣿⣿⣿⡟⣌⡻⠛⠁⢰⠸⡔⣤⣉⡩⠐⠁⠀⢸⡇⠀⢰⠃⠀⠀⡎⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⣾⣿⣿⣿⣿⣿⣿⣿⣇⠀⠉⠀⠀⠀⠀⠀⠈⠙⠻⣶⢶⣶⣾⠇⢀⡏⠀⠀⠰⢣⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⣼⣿⣿⢋⣿⣿⣿⣿⣿⣿⣿⣷⠀⠤⠒⠒⠓⠘⠀⢴⢏⡟⠈⣿⠀⡞⠀⠀⢀⡇⠀⠣⡀⠀
⠀⠀⠀⠀⠀⠀⣼⣿⡿⠁⣸⣿⣿⣿⣿⣿⣿⣿⣿⠀⡰⠞⠛⠛⠛⠳⠶⠿⠁⣰⣿⣼⠃⠀⠀⡼⢿⣶⡀⡇⠀
⠀⠀⠀⠀⠀⣼⣿⠟⠀⠀⣿⣿⣿⣿⣿⣿⣿⣿⣿⣄⣿⠟⠋⠉⠉⠁⠀⠀⢠⣿⣿⠃⠀⠀⠰⠁⠘⢿⠔⢀⣠
⠀⠀⠀⠀⣰⣿⡟⠀⠀⠀⠸⣿⣿⣿⣿⣿⣿⣿⣿⣏⠻⠖⠂⠈⠒⠂⢀⣠⣿⣿⠏⠀⠀⢀⣧⣶⡶⢖⣿⠇⡿
⠀⠀⠀⢠⣿⡟⠀⠀⠀⠀⠀⢻⣿⣿⣿⣿⣿⣿⣿⣿⣷⣶⣿⣏⠩⠭⣼⣿⣿⠏⠀⠀⠀⡼⠛⢉⣴⣿⠏⣸⡇
⠀⠀⢀⣾⡟⠀⠀⠀⠀⠀⠀⠀⠻⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣶⣿⣿⣿⠏⠀⠀⠀⡼⢁⣴⣿⡿⠁⣰⣿⠁
⠀⠀⣸⡟⠀⠀⠀⠀⠀⠀⠀⠀⠀⠈⠛⠿⠿⠿⠛⢛⣿⣿⣿⣿⣿⣿⣿⠏⠀⠀⠀⣰⣿⣿⡿⠋⠀⣰⣿⡟⢠
⠀⠀⡿⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢀⣾⣿⣿⣿⣿⣿⣿⠏⠀⠀⠀⢠⣿⡿⠛⠁⠀⣼⣿⣿⣧⣿
⠀⢸⠃⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣸⣿⣿⡿⠟⢻⠐⠉⠑⠤⣀⢠⣿⣿⠀⠀⢀⣾⣿⣿⣿⣿⣿
⠀⡏⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣰⣿⣿⣿⢱⠹⠉⢉⠉⠓⠶⠤⠍⠛⢻⡄⣠⣿⣿⣿⣿⣿⣿⣿
⢸⠀⠀⠀⠀⠀⠀⢀⣤⣴⡖⠤⣀⠀⠀⠀⣼⣿⣿⣿⠉⠉⠑⠛⠛⠛⠳⢄⣀⠈⢹⠤⣿⣿⣿⣿⣿⣿⣿⣿⣿
ASCII
)

# ---------------------------------------------------------------------------
# Title screens for each menu.
# ---------------------------------------------------------------------------
generate_main_menu() {
    local -a menu_lines=(
        "${RED}  ▄██████▄     ▄█    █▄     ▄██████▄     ▄████████     ███      ▄█        ▄█  ███▄▄▄▄      ▄████████${RESET}"
        "${RED}  ███    ███   ███    ███   ███    ███   ███    ███ ▀█████████▄ ███       ███  ███▀▀▀██▄   ███    ███${RESET}"
        "${RED}  ███    █▀    ███    ███   ███    ███   ███    █▀     ▀███▀▀██ ███       ███▌ ███   ███   ███    █▀${RESET}"
        "${RED} ▄███         ▄███▄▄▄▄███▄▄ ███    ███   ███            ███   ▀ ███       ███▌ ███   ███  ▄███▄▄▄${RESET}"
        "${RED}▀▀███ ████▄  ▀▀███▀▀▀▀███▀  ███    ███ ▀███████████     ███     ███       ███▌ ███   ███ ▀▀███▀▀▀${RESET}"
        "${RED}  ███    ███   ███    ███   ███    ███          ███     ███     ███       ███  ███   ███   ███    █▄${RESET}"
        "${RED}  ███    ███   ███    ███   ███    ███    ▄█    ███     ███     ███▌    ▄ ███  ███   ███   ███    ███${RESET}"
        "${RED}  ████████▀    ███    █▀     ▀██████▀   ▄████████▀     ▄████▀   █████▄▄██ █▀    ▀█   █▀    ██████████${RESET}"
        " "
        "${RED}█"
        "${BOLD}${RED}█${RESET}"
        "${BOLD}${RED}█${RESET}    ${MAGENTA}Configuration:${RESET}"
        "${BOLD}${RED}█${RESET}    Target: ${MAGENTA}${GL_TARGET:-Not set}${RESET}"
        "${BOLD}${RED}█${RESET}    Domain: ${MAGENTA}${GL_DOMAIN:-Not set}${RESET}"
        "${BOLD}${RED}█${RESET}    User:   ${MAGENTA}${GL_USER:-Not set}${RESET}"
        "${BOLD}${RED}█${RESET}"
        "${BOLD}${RED}█${RESET}    ${MAGENTA}Hunt for Active Directory intelligence:${RESET}"
        "${BOLD}${RED}█${RESET}"
        "${BOLD}${RED}█${RESET}    ${RED}[1]${RESET}  Configuration Menu"
        "${BOLD}${RED}█${RESET}    ${RED}[2]${RESET}  Passive Enumeration"
        "${BOLD}${RED}█${RESET}    ${RED}[3]${RESET}  Active Enumeration"
        "${BOLD}${RED}█${RESET}    ${RED}[4]${RESET}  Special Actions"
        "${BOLD}${RED}█${RESET}"
        "${BOLD}${RED}█${RESET}    ${RED}[0]${RESET}  Exit"
        "${BOLD}${RED}█${RESET}"
    )
    printf '%s\n' "${menu_lines[@]}"
}

generate_config_menu() {
    local -a menu_lines=(
        "${RED}  ▄████████  ▄██████▄  ███▄▄▄▄      ▄████████  ▄█     ▄██████▄  ${RESET}"
        "${RED}  ███    ███ ███    ███ ███▀▀▀██▄   ███    ███ ███    ███    ███ ${RESET}"
        "${RED}  ███    █▀  ███    ███ ███   ███   ███    █▀  ███▌   ███    █▀  ${RESET}"
        "${RED}  ███        ███    ███ ███   ███  ▄███▄▄▄     ███▌  ▄███        ${RESET}"
        "${RED}  ███        ███    ███ ███   ███ ▀▀███▀▀▀     ███▌ ▀▀███ ████▄  ${RESET}"
        "${RED}  ███    █▄  ███    ███ ███   ███   ███        ███    ███    ███ ${RESET}"
        "${RED}  ███    ███ ███    ███ ███   ███   ███        ███    ███    ███ ${RESET}"
        "${RED}  ████████▀   ▀██████▀   ▀█   █▀    ███        █▀     ████████▀  ${RESET}"
        " "
        "${MAGENTA}Configure your hunting parameters${RESET}"
        " "
        "${BOLD}${RED}█${RESET}    Current Configuration:"
        "${BOLD}${RED}█${RESET}    Target: ${MAGENTA}${GL_TARGET:-Not set}${RESET}"
        "${BOLD}${RED}█${RESET}    Domain: ${MAGENTA}${GL_DOMAIN:-Not set}${RESET}"
        "${BOLD}${RED}█${RESET}    User:   ${MAGENTA}${GL_USER:-Not set}${RESET}"
        "${BOLD}${RED}█${RESET}    Output: ${MAGENTA}${GL_OUT:-auto}${RESET}"
        "${BOLD}${RED}█${RESET}"
        "${BOLD}${RED}█${RESET}    ${RED}[1]${RESET}  Set Target (IP/Hostname)"
        "${BOLD}${RED}█${RESET}    ${RED}[2]${RESET}  Set Domain"
        "${BOLD}${RED}█${RESET}    ${RED}[3]${RESET}  Set Credentials"
        "${BOLD}${RED}█${RESET}    ${RED}[4]${RESET}  Set Output Directory"
        "${BOLD}${RED}█${RESET}"
        "${BOLD}${RED}█${RESET}    ${RED}[0]${RESET}  Back to Main Menu"
        "${BOLD}${RED}█${RESET}"
        "${BOLD}${RED}█${RESET}"
    )
    printf '%s\n' "${menu_lines[@]}"
}

generate_passive_menu() {
    local -a menu_lines=(
        "${RED}  ▄███████▄    ▄████████    ▄████████    ▄████████  ▄█    ███   ▄█    █▄     ▄████████${RESET}"
        "${RED}  ███    ███   ███    ███   ███    ███   ███    ███ ███  ▀█████████▄ ███    ███   ███    ███${RESET}"
        "${RED}  ███    ███   ███    ███   ███    █▀    ███    █▀  ███▌    ▀███▀▀██ ███    ███   ███    █▀ ${RESET}"
        "${RED}  ███    ███   ███    ███   ███          ███        ███▌     ███   ▀ ███    ███  ▄███▄▄▄    ${RESET}"
        "${RED}▀█████████▀  ▀███████████ ▀███████████ ▀███████████ ███▌     ███     ███    ███ ▀▀███▀▀▀    ${RESET}"
        "${RED}  ███          ███    ███          ███          ███ ███      ███     ███    ███   ███    █▄ ${RESET}"
        "${RED}  ███          ███    ███    ▄█    ███    ▄█    ███ ███      ███     ███    ███   ███    ███${RESET}"
        "${RED} ▄████▀        ███    █▀   ▄████████▀   ▄████████▀  █▀      ▄████▀    ▀██████▀    ██████████${RESET}"
        " "
        "${MAGENTA}Silent reconnaissance without credentials${RESET}"
        " "
        "${BOLD}${RED}█${RESET}    Target: ${MAGENTA}${GL_TARGET:-Not set}${RESET}"
        "${BOLD}${RED}█${RESET}"
        "${BOLD}${RED}█${RESET}    ${RED}[1]${RESET}  Nmap Scan (Port Discovery)"
        "${BOLD}${RED}█${RESET}    ${RED}[2]${RESET}  Enum4linux-ng (SMB Enumeration)"
        "${BOLD}${RED}█${RESET}    ${RED}[3]${RESET}  RPC Client (Null Session)"
        "${BOLD}${RED}█${RESET}    ${RED}[4]${RESET}  LDAP Search (Anonymous)"
        "${BOLD}${RED}█${RESET}    ${RED}[5]${RESET}  DNS Enumeration"
        "${BOLD}${RED}█${RESET}"
        "${BOLD}${RED}█${RESET}    ${RED}[0]${RESET}  Back to Main Menu"
        "${BOLD}${RED}█${RESET}"
        "${BOLD}${RED}█${RESET}"
        "${BOLD}${RED}█${RESET}"
        "${BOLD}${RED}█${RESET}"
        "${BOLD}${RED}█${RESET}"
    )
    printf '%s\n' "${menu_lines[@]}"
}

generate_active_menu() {
    local -a menu_lines=(
        "${RED}    ▄████████  ▄████████     ███      ▄█    ███   ▄█    █▄     ▄████████${RESET}"
        "${RED}   ███    ███ ███    ███ ▀█████████▄ ███  ▀█████████▄ ███    ███   ███    ███${RESET}"
        "${RED}   ███    ███ ███    █▀     ▀███▀▀██ ███▌    ▀███▀▀██ ███    ███   ███    █▀ ${RESET}"
        "${RED}   ███    ███ ███            ███   ▀ ███▌     ███   ▀ ███    ███  ▄███▄▄▄    ${RESET}"
        "${RED} ▀███████████ ███            ███     ███▌     ███     ███    ███ ▀▀███▀▀▀    ${RESET}"
        "${RED}   ███    ███ ███    █▄      ███     ███      ███     ███    ███   ███    █▄ ${RESET}"
        "${RED}   ███    ███ ███    ███     ███     ███      ███     ███    ███   ███    ███${RESET}"
        "${RED}   ███    █▀  ████████▀     ▄████▀   █▀      ▄████▀    ▀██████▀    ██████████${RESET}"
        " "
        "${MAGENTA}Authenticated enumeration with credentials${RESET}"
        " "
        "${BOLD}${RED}█${RESET}    Credentials: ${MAGENTA}${GL_USER:-Not set}${RESET}"
        "${BOLD}${RED}█${RESET}"
        "${BOLD}${RED}█${RESET}    ${RED}[1]${RESET}  BloodHound Collection"
        "${BOLD}${RED}█${RESET}    ${RED}[2]${RESET}  CrackMapExec (Full Enum)"
        "${BOLD}${RED}█${RESET}    ${RED}[3]${RESET}  AD DNS Dump"
        "${BOLD}${RED}█${RESET}    ${RED}[4]${RESET}  GetNPUsers (ASREPRoast)"
        "${BOLD}${RED}█${RESET}    ${RED}[5]${RESET}  RID Enumeration"
        "${BOLD}${RED}█${RESET}"
        "${BOLD}${RED}█${RESET}    ${RED}[0]${RESET}  Back to Main Menu"
        "${BOLD}${RED}█${RESET}"
        "${BOLD}${RED}█${RESET}"
        "${BOLD}${RED}█${RESET}"
        "${BOLD}${RED}█${RESET}"
        "${BOLD}${RED}█${RESET}"
    )
    printf '%s\n' "${menu_lines[@]}"
}

generate_special_menu() {
    local -a menu_lines=(
        "${RED}  ▄████████    ▄███████▄    ▄████████  ▄████████  ▄█     ▄████████  ▄█       ${RESET}"
        "${RED}  ███    ███   ███    ███   ███    ███ ███    ███ ███    ███    ███ ███       ${RESET}"
        "${RED}  ███    █▀    ███    ███   ███    █▀  ███    █▀  ███▌   ███    ███ ███       ${RESET}"
        "${RED}  ███          ███    ███  ▄███▄▄▄     ███        ███▌   ███    ███ ███       ${RESET}"
        "${RED}▀███████████ ▀█████████▀  ▀▀███▀▀▀     ███        ███▌ ▀███████████ ███       ${RESET}"
        "${RED}         ███   ███          ███    █▄  ███    █▄  ███    ███    ███ ███       ${RESET}"
        "${RED}   ▄█    ███   ███          ███    ███ ███    ███ ███    ███    ███ ███▌    ▄ ${RESET}"
        "${RED} ▄████████▀   ▄████▀        ██████████ ████████▀  █▀     ███    █▀  █████▄▄██ ${RESET}"
        " "
        "${MAGENTA}Advanced operations and automated workflows${RESET}"
        " "
        "${BOLD}${RED}█${RESET}    ${RED}[1]${RESET}  Auto Workflow (Full Scan)"
        "${BOLD}${RED}█${RESET}    ${RED}[2]${RESET}  SMB Vulnerabilities Scan"
        "${BOLD}${RED}█${RESET}    ${RED}[3]${RESET}  Secrets Dump (Requires Admin)"
        "${BOLD}${RED}█${RESET}    ${RED}[4]${RESET}  View Results"
        "${BOLD}${RED}█${RESET}"
        "${BOLD}${RED}█${RESET}    ${RED}[0]${RESET}  Back to Main Menu"
        "${BOLD}${RED}█${RESET}"
        "${BOLD}${RED}█${RESET}"
        "${BOLD}${RED}█${RESET}"
        "${BOLD}${RED}█${RESET}"
        "${BOLD}${RED}█${RESET}"
        "${BOLD}${RED}█${RESET}"
        "${BOLD}${RED}█${RESET}"
        "${BOLD}${RED}█${RESET}"
    )
    printf '%s\n' "${menu_lines[@]}"
}

# ---------------------------------------------------------------------------
# Splash screen displayed when the toolkit boots.
# ---------------------------------------------------------------------------
GHOSTLINE_INFO_PANEL=(
    "${RED}  ▄██████▄     ▄█    █▄     ▄██████▄     ▄████████     ███      ▄█        ▄█  ███▄▄▄▄      ▄████████${RESET}"
    "${RED}  ███    ███   ███    ███   ███    ███   ███    ███ ▀█████████▄ ███       ███  ███▀▀▀██▄   ███    ███${RESET}"
    "${RED}  ███    █▀    ███    ███   ███    ███   ███    █▀     ▀███▀▀██ ███       ███▌ ███   ███   ███    █▀${RESET}"
    "${RED} ▄███         ▄███▄▄▄▄███▄▄ ███    ███   ███            ███   ▀ ███       ███▌ ███   ███  ▄███▄▄▄${RESET}"
    "${RED}▀▀███ ████▄  ▀▀███▀▀▀▀███▀  ███    ███ ▀███████████     ███     ███       ███▌ ███   ███ ▀▀███▀▀▀${RESET}"
    "${RED}  ███    ███   ███    ███   ███    ███          ███     ███     ███       ███  ███   ███   ███    █▄${RESET}"
    "${RED}  ███    ███   ███    ███   ███    ███    ▄█    ███     ███     ███▌    ▄ ███  ███   ███   ███    ███${RESET}"
    "${RED}  ████████▀    ███    █▀     ▀██████▀   ▄████████▀     ▄████▀   █████▄▄██ █▀    ▀█   █▀    ██████████${RESET}"
    ""
    "${MAGENTA}${BOLD}Active Directory OSINT Toolkit${RESET}"
    "${DIM}by Melvin PETIT${RESET}"
)

_strip_ansi() {
    sed -E 's/\x1B\[[0-9;?]*[ -/]*[@-~]//g; s/\x1B\][^\a]*\a//g'
}

display_title_middle_screen() {
    local cols rows
    cols=$(tput cols 2>/dev/null || echo 80)
    rows=$(tput lines 2>/dev/null || echo 24)

    local -a lines=( "${GHOSTLINE_INFO_PANEL[@]}" )
    local h=${#lines[@]}

    local max_w=0 raw visible_len line
    for line in "${lines[@]}"; do
        raw=$(printf "%s" "$line" | _strip_ansi)
        visible_len=${#raw}
        (( visible_len > max_w )) && max_w=$visible_len
    done

    local top=$(( (rows - h) / 2 ))
    (( top < 0 )) && top=0
    local left=$(( (cols - max_w) / 2 ))
    (( left < 0 )) && left=0

    printf "\033c"
    local i
    for ((i=0; i<top; i++)); do
        printf "\n"
    done

    for line in "${lines[@]}"; do
        printf "%*s%s\n" "$left" "" "$line"
    done
}

# ---------------------------------------------------------------------------
# Side-by-side rendering of the raven ASCII art and the active menu.
# ---------------------------------------------------------------------------
display_banner_with_menu() {
    local menu_type="$1"
    local -a ascii_lines menu_lines

    mapfile -t ascii_lines <<< "$GHOSTLINE_ASCII_ART"

    case "$menu_type" in
        main)    mapfile -t menu_lines < <(generate_main_menu) ;;
        config)  mapfile -t menu_lines < <(generate_config_menu) ;;
        passive) mapfile -t menu_lines < <(generate_passive_menu) ;;
        active)  mapfile -t menu_lines < <(generate_active_menu) ;;
        special) mapfile -t menu_lines < <(generate_special_menu) ;;
        *)
            log_error "Unknown menu type: ${menu_type}"
            return 1
            ;;
    esac

    local ascii_count=${#ascii_lines[@]}
    local menu_count=${#menu_lines[@]}
    local max_lines=$(( ascii_count > menu_count ? ascii_count : menu_count ))

    local max_ascii_width=0 line
    for line in "${ascii_lines[@]}"; do
        (( ${#line} > max_ascii_width )) && max_ascii_width=${#line}
    done

    local spacing="    "
    local i
    for ((i=0; i<max_lines; i++)); do
        local ascii_line="${ascii_lines[i]:-}"
        local menu_line="${menu_lines[i]:-}"

        local colored_ascii="${RED}${ascii_line}${RESET}"
        local pad=$(( max_ascii_width - ${#ascii_line} ))
        (( pad < 0 )) && pad=0

        printf "   %b%*s%s%b\n" \
            "$colored_ascii" \
            "$pad" "" \
            "$spacing" \
            "$menu_line"
    done
    echo ""
    printf "  %bCreator: \e]8;;https://github.com/WhiteMuush\aMelvin PETIT\e]8;;\a   %b%bAuthorized targets only%b\n" \
        "${RED}" \
        "${RED}" "${BOLD}" "${RESET}"
    echo ""
}

# Prompt rendered under each submenu. Hardcoded indent matches the menu layout.
prompt_menu_choice() {
    local label="$1"
    echo -ne "                                                 ${BOLD}${RED}▪ ${label} : ${RESET}"
}

# menu_dispatch <group> <choice>: run the action for a menu entry. The shared
# context (GL_*) is set by the config submenu; actions re-validate and prompt
# for anything still missing. Returns 1 for an unknown choice.
menu_dispatch() {
    case "$1:$2" in
        passive:1) passive_nmap ;;
        passive:2) passive_enum4linux ;;
        passive:3) passive_rpc ;;
        passive:4) passive_ldap ;;
        passive:5) passive_dns ;;
        active:1)  active_bloodhound ;;
        active:2)  active_cme ;;
        active:3)  active_adidns ;;
        active:4)  active_getnpusers ;;
        active:5)  active_ridenum ;;
        special:1) special_workflow ;;
        special:2) special_smbvulns ;;
        special:3) special_secretsdump ;;
        special:4) special_results ;;
        *) return 1 ;;
    esac
}

_pause() { read -rsp 'Press Enter to continue...' _ </dev/tty 2>/dev/null || true; printf '\n'; }

# config_set_*: fill the shared context from the terminal, with validation.
config_set_target() {
    local v; v="$(ask 'Target IP or hostname')"
    if valid_target "$v"; then GL_TARGET="$v"; else log_warn 'invalid target, unchanged'; fi
}
config_set_domain() {
    local v; v="$(ask 'Domain, e.g. corp.local')"
    if valid_domain "$v"; then GL_DOMAIN="$v"; else log_warn 'invalid domain, unchanged'; fi
}
config_set_user() {
    local v; v="$(ask 'Username')"
    if valid_user "$v"; then GL_USER="$v"; else log_warn 'invalid user, unchanged'; fi
    GHOSTLINE_PASSWORD="$(ask_secret 'Password')"; export GHOSTLINE_PASSWORD
}
config_set_out() {
    local v; v="$(ask 'Output folder')"
    if valid_out "$v"; then GL_OUT="$v"; else log_warn 'invalid folder, unchanged'; fi
}

config_menu() {
    local choice
    while true; do
        clear
        display_banner_with_menu config
        prompt_menu_choice Configure
        read -r choice
        case "$choice" in
            1) config_set_target ;;
            2) config_set_domain ;;
            3) config_set_user ;;
            4) config_set_out ;;
            0) return ;;
            *) log_warn 'Invalid choice'; sleep 1 ;;
        esac
    done
}

# submenu <group> <banner> <label>: a group's interactive loop.
submenu() {
    local group="$1" banner="$2" label="$3" choice
    while true; do
        clear
        display_banner_with_menu "$banner"
        prompt_menu_choice "$label"
        read -r choice
        [[ "$choice" == 0 ]] && return
        if menu_dispatch "$group" "$choice"; then
            _pause
        else
            log_warn 'Invalid choice'; sleep 1
        fi
    done
}

menu_loop() {
    local choice
    display_title_middle_screen
    sleep 2
    while true; do
        clear
        display_banner_with_menu main
        printf '%b▪ Choose your line, sir: %b' "${BOLD}${RED}" "${RESET}"
        read -r choice
        case "$choice" in
            1) config_menu ;;
            2) submenu passive passive 'Passive Recon' ;;
            3) submenu active active 'Active Enum' ;;
            4) submenu special special 'Special Ops' ;;
            0) printf '\n%bExiting Ghostline...%b\n' "${MAGENTA}" "${RESET}"; return 0 ;;
            *) log_warn 'Invalid choice'; sleep 1 ;;
        esac
    done
}

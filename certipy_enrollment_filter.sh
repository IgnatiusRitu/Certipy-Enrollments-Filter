#!/usr/bin/env bash
#
# ============================================================================
# Name        : certipy-enrollment-filter.sh
# Description : Enumerate abnormal enrollment rights from a Certipy JSON file.
# Author      : Natius
# Version     : 1.0
# ============================================================================
#
# Usage:
#   ./certipy-enrollment-filter.sh
#   ./certipy-enrollment-filter.sh -f certipy.json
#   ./certipy-enrollment-filter.sh -h
#
# ============================================================================


#######################################
# Version
#######################################
readonly VERSION="1.0"

#######################################
# Colors
#######################################
RED='\033[1;31m'
GREEN='\033[1;32m'
YELLOW='\033[1;33m'
BLUE='\033[1;34m'
MAGENTA='\033[1;35m'
CYAN='\033[1;36m'
WHITE='\033[1;37m'
BOLD='\033[1m'
NC='\033[0m'

#######################################
# Globals
#######################################
JSON_FILE=""
TEMPLATES_FOUND=0

#######################################
# Default Enrollment Groups
#######################################
DEFAULT_GROUP_REGEX="(Domain Admins|Enterprise Admins|Domain Controllers|Enterprise Domain Controllers|Enterprise Read-only Domain Controllers|RAS and IAS Servers|Domain Computers)$"

#######################################
# Banner
#######################################
banner() {
echo -e "${WHITE}Certipy Enrollment Filter${NC}" 
echo -e "${WHITE}Version:${NC} ${VERSION}"
echo -e "${WHITE}Author :${NC} Natius"
echo
}

#######################################
# Usage
#######################################
usage() {

    echo
    echo -e "${BOLD}Usage:${NC}"
    echo
    echo "  $(basename "$0") [OPTIONS]"
    echo
    echo -e "${BOLD}Options:${NC}"
    echo
    echo "  -f <file>     Specify the Certipy JSON file."
    echo "  -h            Display this help menu."
    echo "  -v            Display version."
    echo
    echo -e "${BOLD}Description:${NC}"
    echo
    echo "  Enumerates certificate templates containing"
    echo "  abnormal enrollment rights from a Certipy JSON export."
    echo
    echo -e "${BOLD}Examples:${NC}"
    echo
    echo "  $(basename "$0")"
    echo "  $(basename "$0") -f certipy.json"
    echo "  $(basename "$0") -h"
    echo
}

#######################################
# Logging
#######################################
info() {
    echo -e "${BLUE}[*]${NC} $1"
}

success() {
    echo -e "${GREEN}[+]${NC} $1"
}

warning() {
    echo -e "${YELLOW}[!]${NC} $1"
}

error() {
    echo -e "${RED}[-]${NC} $1"
}

#######################################
# Dependencies
#######################################
check_dependencies() {

    info "Checking dependencies..."

    if ! command -v jq >/dev/null 2>&1; then
        error "jq is not installed."
        echo
        echo "Install it using:"
        echo "  sudo apt install jq"
        exit 1
    fi

    success "jq found."
}

#######################################
# Parse arguments
#######################################
parse_arguments() {

    while getopts ":hf:v" opt; do
        case "${opt}" in
            h)
                banner
                usage
                exit 0
                ;;
            f)
                JSON_FILE="$OPTARG"
                ;;
            v)
                echo "Version ${VERSION}"
                exit 0
                ;;
            :)
                error "Option -${OPTARG} requires an argument."
                exit 1
                ;;
            \?)
                error "Unknown option: -${OPTARG}"
                echo
                usage
                exit 1
                ;;
        esac
    done
}

#######################################
# Validate JSON
#######################################
get_json_file() {

    if [[ -z "${JSON_FILE}" ]]; then
        read -rp "Enter the path to the Certipy JSON file: " JSON_FILE
    fi

    if [[ ! -f "${JSON_FILE}" ]]; then
        error "File not found: ${JSON_FILE}"
        exit 1
    fi

    if ! jq empty "${JSON_FILE}" >/dev/null 2>&1; then
        error "Invalid JSON file."
        exit 1
    fi

    success "Loaded: ${JSON_FILE}"
}

#######################################
# Enumeration
#######################################
enumerate_templates() {

    info "Enumerating abnormal enrollment rights..."
    echo

    local results

    results=$(jq -r --arg regex "$DEFAULT_GROUP_REGEX" '

    ."Certificate Templates"
    | to_entries[]
    | .value as $template
    | ($template.Permissions?["Enrollment Permissions"]?["Enrollment Rights"] // []) as $rights
    | ($rights
        | map(select(test($regex) | not))
      ) as $abnormal
    | select($abnormal | length > 0)

    | "============================================================",
      "Template Name: \($template["Template Name"])",
      "",
      "Enrollment Rights:",
      ($rights[] | "  • \(.)"),
      "",
      "Abnormal Enrollment Rights:",
      ($abnormal[] | "  • \(.)"),
      "",
      "END_TEMPLATE"

    ' "$JSON_FILE")

    if [[ -z "$results" ]]; then
        warning "No abnormal enrollment rights were found."
        return
    fi

    while IFS= read -r line; do

        case "$line" in

            "============================================================")
                echo -e "${YELLOW}${line}${NC}"
                ;;

            "Template Name:"*)
                ((TEMPLATES_FOUND++))
                echo -e "${CYAN}${line}${NC}"
                ;;

            "Enrollment Rights:")
                echo -e "${GREEN}${line}${NC}"
                ;;

            "Abnormal Enrollment Rights:")
                echo -e "${RED}${line}${NC}"
                ;;

            END_TEMPLATE)
                echo
                ;;

            *)
                echo "$line"
                ;;

        esac

    done <<< "$results"
}

#######################################
# Summary
#######################################
summary() {

    echo
    echo -e "${MAGENTA}============================================================${NC}"
    echo -e "${BOLD}Enumeration Summary${NC}"
    echo -e "${MAGENTA}============================================================${NC}"

    echo -e "${WHITE}Interesting Templates :${NC} ${GREEN}${TEMPLATES_FOUND}${NC}"

    if [[ "${TEMPLATES_FOUND}" -eq 0 ]]; then
        warning "No abnormal enrollment rights detected."
    else
        success "Enumeration completed successfully."
    fi

    echo
}

#######################################
# Main
#######################################
main() {
	parse_arguments "$@"

    banner

    check_dependencies
    get_json_file
    enumerate_templates
    summary
}

main "$@"

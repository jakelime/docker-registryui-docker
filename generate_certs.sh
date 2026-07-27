#!/usr/bin/env bash
#
# generate_certs.sh - Generate a self-signed TLS certificate for the Docker
# Registry UI.
#
# Description:
#   Generates a self-signed RSA certificate and private key for local/dev use
#   with the Docker Registry UI's nginx front end (CN=localhost, no SANs
#   required).
#
#   Output is written to ./certs/fullchain.pem and ./certs/privkey.pem.
#
# Prerequisites:
#   - openssl installed and on PATH.
#
# Usage:
#   ./generate_certs.sh
#   ./generate_certs.sh --help
#
# Exit codes:
#   0   Certificate generated successfully
#   1   Script failed, invalid argument, or openssl unavailable

set -Eeuo pipefail

#######################################
# Static constants.
#######################################
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly SCRIPT_DIR
readonly CERTS_DIR="${SCRIPT_DIR}/certs"
readonly CERT_DAYS=3650
readonly KEY_BITS=2048

readonly CERT_COUNTRY='SG'
readonly CERT_STATE='Singapore'
readonly CERT_LOCALITY='Singapore'
readonly CERT_ORG='LocalDev'
readonly CERT_ORG_UNIT='Dev'
readonly CERT_COMMON_NAME='localhost'
readonly CERT_SUBJ="/C=${CERT_COUNTRY}/ST=${CERT_STATE}/L=${CERT_LOCALITY}/O=${CERT_ORG}/OU=${CERT_ORG_UNIT}/CN=${CERT_COMMON_NAME}"

trap 'log_error "Error on line ${LINENO}: ${BASH_COMMAND}"' ERR

#######################################
# Print timestamped log messages.
#
# Arguments:
#   $@ - Message to print.
#
# Outputs:
#   Timestamped message to stdout.
#######################################
log() {
  echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*"
}

#######################################
# Print timestamped error messages.
#
# Arguments:
#   $@ - Error message to print.
#
# Outputs:
#   Timestamped message to stderr.
#######################################
log_error() {
  echo "[$(date '+%Y-%m-%d %H:%M:%S')] ❌ $*" >&2
}

#######################################
# Print script usage information.
#
# Outputs:
#   Usage information to stdout.
#######################################
usage() {
  cat <<EOF
Usage:
  ./generate_certs.sh
  ./generate_certs.sh --help

Description:
  Generate a self-signed TLS certificate and key for the Docker Registry UI.

Subject:
  ${CERT_SUBJ}

Output:
  ${CERTS_DIR}/fullchain.pem
  ${CERTS_DIR}/privkey.pem

Examples:
  ./generate_certs.sh
EOF
}

#######################################
# Validate script arguments.
#
# Arguments:
#   $1 - Optional script argument.
#
# Outputs:
#   Error message to stderr if argument is invalid.
#######################################
validate_args() {
  case "${1:-}" in
  "") ;;
  "-h" | "--help")
    usage
    exit 0
    ;;
  *)
    log_error "Invalid argument: ${1}"
    usage >&2
    exit 1
    ;;
  esac
}

#######################################
# Ensure openssl is available.
#
# Outputs:
#   Error message if openssl is not installed.
#
# Returns:
#   Exits 1 if openssl is not found.
#######################################
ensure_openssl_available() {
  if ! command -v openssl >/dev/null 2>&1; then
    log_error "openssl not found. Is it installed and on PATH?"
    exit 1
  fi
}

#######################################
# Generate the self-signed certificate and key.
#
# Globals:
#   CERTS_DIR
#   CERT_DAYS
#   KEY_BITS
#   CERT_SUBJ
#
# Outputs:
#   Writes fullchain.pem and privkey.pem to CERTS_DIR.
#######################################
generate_certificate() {
  openssl req -newkey "rsa:${KEY_BITS}" -nodes \
    -keyout "${CERTS_DIR}/privkey.pem" \
    -x509 -days "${CERT_DAYS}" \
    -out "${CERTS_DIR}/fullchain.pem" \
    -subj "${CERT_SUBJ}"
}

#######################################
# Execute certificate generation workflow.
#
# Workflow:
#   1. Validate arguments.
#   2. Ensure openssl is available.
#   3. Generate the certificate and key.
#   4. Print a summary.
#######################################
main() {
  validate_args "$@"
  ensure_openssl_available

  mkdir -p "${CERTS_DIR}"

  generate_certificate

  log "------------------------------------------------"
  log "Certificate generated in ${CERTS_DIR}/"
  log "Subject: ${CERT_SUBJ}"
  log "------------------------------------------------"
}

main "$@"

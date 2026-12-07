#!/usr/bin/env bash

set -euo pipefail

# Color codes for output
OKGREEN='\033[92m'
ENDC='\033[0m'
FAIL='\033[91m'

# Script to invoke a FunctionGraph function with the given FunctionGraph URN
#
# Example usage: 
#
# printf '%s' '{}' | bash invokeFG.sh FG_URN:latest
# printf '%s' '{"key":"value"}' | bash invokeFG.sh FG_URN:latest

OTC_ROOT_DOMAIN_NAME=${OTC_ROOT_DOMAIN_NAME:-eu-de.otc.t-systems.com}

usage() {
  cat <<EOF
Usage: invokeFG.sh [OPTIONS]

Options:
  -t, --token TOKEN              OTC authentication token
  -u, --urn  URN                 FunctionGraph URN
  -p, --project-id ID            OTC project ID (default: OTC_SDK_PROJECTID) 
  -d, --domain-name NAME         OTC root domain (default: OTC_ROOT_DOMAIN_NAME)
                                 or eu-de.otc.t-systems.com)
  -h, --help                     Show this help

EOF
}

token=
urn=
project_id=${OTC_SDK_PROJECTID:-}

while [[ $# -gt 0 ]]; do
  case "$1" in
    -t|--token)
      if [[ $# -lt 2 ]]; then
        printf "$FAIL Missing value: %s $ENDC\n"  "$1" >&2
        usage >&2
        exit 2
      fi
      token=$2
      shift 2
      ;;
    --token=*)
      token=${1#*=}
      shift
      ;;
    -u|--urn)
      if [[ $# -lt 2 ]]; then
        printf "$FAIL Missing value: %s $ENDC\n"  "$1" >&2
        usage >&2
        exit 2
      fi
      urn=$2
      shift 2
      ;;
    --urn=*)
      urn=${1#*=}
      shift
      ;;
    -p|--project-id)
      if [[ $# -lt 2 ]]; then
        printf "$FAIL Missing value: %s $ENDC\n"  "$1" >&2
        usage >&2
        exit 2
      fi
      project_id=$2
      shift 2
      ;;
    --project-id=*)
      project_id=${1#*=}
      shift
      ;;
    -d|--domain-name)
      if [[ $# -lt 2 ]]; then
        printf "$FAIL Missing value: %s $ENDC\n"  "$1" >&2
        usage >&2
        exit 2
      fi
      OTC_ROOT_DOMAIN_NAME=$2
      shift 2
      ;;
    --domain-name=*)
      OTC_ROOT_DOMAIN_NAME=${1#*=}
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    -*)
      printf "$FAIL Unknown option: %s $ENDC\n" "$1" >&2
      usage >&2
      exit 2
      ;;
    *)
      printf "$FAIL Unexpected positional argument: %s $ENDC\n" "$1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

if [[ -z "$token" || -z "$urn" || -z "$project_id" || -z "$OTC_ROOT_DOMAIN_NAME" ]]; then
  printf "$FAIL %s $ENDC\n" "Token, FunctionGraph URN, Project ID, and Domain Name are required" >&2
  usage >&2
  exit 2
fi

# check required commands are available
require_cmd() {
  if ! command -v "$1" >/dev/null 2>&1; then
    printf "$FAIL Missing required command: %s $ENDC\n" "$1" >&2
    exit 1
  fi
}
require_cmd "curl"
require_cmd "base64"
require_cmd "awk"
require_cmd "jq"


tmp_dir=$(mktemp -d)
trap 'rm -rf "$tmp_dir"' EXIT

printf 'Calling API: %s\n' "$urn"

cat > "$tmp_dir/payload"

printf 'With payload:\n'
jq . "$tmp_dir/payload"

if curl -sS --fail-with-body \
    -D "$tmp_dir/headers" \
    -o "$tmp_dir/body" \
    -H "Content-Type: application/json" \
    -H "x-auth-token: $token" \
    -H "X-Cff-Log-Type: tail" \
    --data-binary "@$tmp_dir/payload" \
    "https://functiongraph.${OTC_ROOT_DOMAIN_NAME}/v2/${project_id}/fgs/functions/${urn}/invocations"
then
    status=0
else
    status=$?
fi

printf '################## Response headers:\n'
cat "$tmp_dir/headers"
printf '################## Response body:\n'
cat "$tmp_dir/body" | jq .
printf '\n'

# extract the base64-encoded function log from the response headers
log_b64=$(awk 'tolower($1) == "x-cff-function-log:" {
    sub(/^[^:]*:[[:space:]]*/, "")
    sub(/\r/, "")
    print
    exit
}' "$tmp_dir/headers")

if [[ -n $log_b64 ]]; then
    printf '################## Function log:\n'
    printf '%s' "$log_b64" | base64 --decode
    printf '\n'
fi

exit "$status"

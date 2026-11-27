#!/usr/bin/env bash

# Script to invoke a FunctionGraph function with the given FunctionGraph URN
#
# Example usage: 
#
# printf '%s' '{}' | bash invokeFG.sh FG_URN:latest

set -euo pipefail

OTC_ROOT_DOMAIN_NAME=${OTC_ROOT_DOMAIN_NAME:-eu-de.otc.t-systems.com}

# check required commands are available
require_cmd() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "Missing required command: $1" >&2
    exit 1
  fi
}
require_cmd "curl"
require_cmd "base64"
require_cmd "awk"
require_cmd "jq"

# Needed environment variables for the script:
NEEDED_ENV_VARS=(
  "OTC_SDK_PROJECTID"
)

# Check if all needed environment variables are set, 
# if not, check for TF_VAR_ prefixed versions
for var in "${NEEDED_ENV_VARS[@]}"; do
  if [[ -z "${!var}" ]]; then
    # Check if TF_VAR_ prefixed version exists
    tf_var="TF_VAR_${var}"
    if [[ -n "${!tf_var}" ]]; then
      # Use the TF_VAR_ version
      eval "$var=${!tf_var}"
    else
      echo "Please set environment variable $var" >&2
      exit 1
    fi
  fi
done

fg_urn=${1:?Usage: invokeFG.sh FG_URN:latest}
script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)

token=$("$script_dir/tokenFromUsername.sh")

if [[ -z "$token" ]]; then
    echo "Failed to obtain token" >&2
    exit 1
fi

tmp_dir=$(mktemp -d)
trap 'rm -rf "$tmp_dir"' EXIT

printf 'Calling API: %s\n' "$fg_urn"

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
    "https://functiongraph.${OTC_ROOT_DOMAIN_NAME}/v2/${OTC_SDK_PROJECTID}/fgs/functions/${fg_urn}/invocations"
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

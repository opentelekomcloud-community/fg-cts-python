#!/bin/bash

set -euo pipefail

# Color codes for output
OKGREEN='\033[92m'
ENDC='\033[0m'
FAIL='\033[91m'

# Script to create a log stream index in T Cloud Public LTS for FunctionGraph
# Usage: createLogStreamIndex.sh --token TOKEN --log-group-id ID --log-stream-id ID [--project-id ID] [--domain-name NAME]

OTC_ROOT_DOMAIN_NAME=${OTC_ROOT_DOMAIN_NAME:-eu-de.otc.t-systems.com}

usage() {
  cat <<EOF
Usage: createLogStreamIndex.sh [OPTIONS]

Options:
  -t, --token TOKEN              OTC authentication token
  -g, --log-group-id ID          Log group ID
  -s, --log-stream-id ID         Log stream ID
  -p, --project-id ID            OTC project ID (default: OTC_SDK_PROJECTID)
  -d, --domain-name NAME         OTC root domain (default: OTC_ROOT_DOMAIN_NAME
                                 or eu-de.otc.t-systems.com)
  -h, --help                     Show this help

EOF
}

token=
log_group_id=
log_stream_id=
project_id=${OTC_SDK_PROJECTID:-}

while [[ $# -gt 0 ]]; do
  case "$1" in
    -t|--token)
      if [[ $# -lt 2 ]]; then
        printf "$FAIL Missing value for $1 $ENDC\n" >&2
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
    -g|--log-group-id)
      if [[ $# -lt 2 ]]; then
        printf "$FAIL Missing value for $1 $ENDC\n" >&2
        usage >&2
        exit 2
      fi
      log_group_id=$2
      shift 2
      ;;
    --log-group-id=*)
      log_group_id=${1#*=}
      shift
      ;;
    -s|--log-stream-id)
      if [[ $# -lt 2 ]]; then
        printf "$FAIL Missing value for $1 $ENDC\n" >&2
        usage >&2
        exit 2
      fi
      log_stream_id=$2
      shift 2
      ;;
    --log-stream-id=*)
      log_stream_id=${1#*=}
      shift
      ;;
    -p|--project-id)
      if [[ $# -lt 2 ]]; then
        printf "$FAIL Missing value for $1 $ENDC\n" >&2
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
        printf "$FAIL Missing value for $1 $ENDC\n" >&2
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
      printf "$FAIL Unknown option: $1 $ENDC\n" >&2
      usage >&2
      exit 2
      ;;
    *)
      printf "$FAIL Unexpected positional argument: $1 $ENDC\n" >&2
      usage >&2
      exit 2
      ;;
  esac
done

if [[ -z "$token" || -z "$log_group_id" || -z "$log_stream_id" || -z "$project_id" || -z "$OTC_ROOT_DOMAIN_NAME" ]]; then
  printf "$FAIL %s $ENDC\n" "Token, log group ID, log stream ID, Project ID, and Domain Name are required" >&2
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
require_cmd "jq"


OTC_X_AUTH_TOKEN=$token
LOG_GROUP_ID=$log_group_id
LOG_STREAM_ID=$log_stream_id
OTC_SDK_PROJECTID=$project_id

printf "$OKGREEN Creating Log Stream Index in PROJECT %s, LOG_GROUP_ID: %s, LOG_STREAM_ID: %s $ENDC\n" $OTC_SDK_PROJECTID $LOG_GROUP_ID $LOG_STREAM_ID

payload=$(cat <<EOF
{
  "logStreamId": "$LOG_STREAM_ID",
  "fullTextIndex": {
    "enable": true,
    "caseSensitive": true,
    "includeChinese": false,
    "tokenizer": ", '\";=()[]{}@&<>/:\\n\\t\\r",
    "ascii": []
  },
  "fields": [
    {
      "fieldName": "requestId",
      "caseSensitive": false,
      "includeChinese": false,
      "tokenizer": ", '\";=()[]{}@&<>/:\\n\\t\\r",
      "quickAnalysis": true,
      "fieldType": "string",
      "fieldAnalysisAlias": null,
      "ltsSubFieldsInfoList": null,
      "ascii": []
    },
    {
      "fieldName": "instanceId",
      "caseSensitive": false,
      "includeChinese": false,
      "tokenizer": ", '\";=()[]{}@&<>/:\\n\\t\\r",
      "quickAnalysis": true,
      "fieldType": "string",
      "fieldAnalysisAlias": null,
      "ltsSubFieldsInfoList": null,
      "ascii": []
    },
    {
      "fieldName": "stage",
      "caseSensitive": false,
      "includeChinese": false,
      "tokenizer": ", '\";=()[]{}@&<>/:\\n\\t\\r",
      "quickAnalysis": true,
      "fieldType": "string",
      "fieldAnalysisAlias": null,
      "ltsSubFieldsInfoList": null,
      "ascii": []
    },
    {
      "fieldName": "status",
      "caseSensitive": false,
      "includeChinese": false,
      "tokenizer": ", '\";=()[]{}@&<>/:\\n\\t\\r",
      "quickAnalysis": true,
      "fieldType": "string",
      "fieldAnalysisAlias": null,
      "ltsSubFieldsInfoList": null,
      "ascii": []
    },
    {
      "fieldName": "function",
      "caseSensitive": false,
      "includeChinese": false,
      "tokenizer": ", '\";=()[]{}@&<>/:\\n\\t\\r",
      "quickAnalysis": true,
      "fieldType": "string",
      "fieldAnalysisAlias": null,
      "ltsSubFieldsInfoList": null,
      "ascii": []
    },
    {
      "fieldName": "package",
      "caseSensitive": false,
      "includeChinese": false,
      "tokenizer": ", '\";=()[]{}@&<>/:\\n\\t\\r",
      "quickAnalysis": true,
      "fieldType": "string",
      "fieldAnalysisAlias": null,
      "ltsSubFieldsInfoList": null,
      "ascii": []
    },
    {
      "fieldName": "version",
      "caseSensitive": false,
      "includeChinese": false,
      "tokenizer": ", '\";=()[]{}@&<>/:\\n\\t\\r",
      "quickAnalysis": true,
      "fieldType": "string",
      "fieldAnalysisAlias": null,
      "ltsSubFieldsInfoList": null,
      "ascii": []
    },
    {
      "fieldName": "finishLog",
      "caseSensitive": false,
      "includeChinese": false,
      "tokenizer": ", '\";=()[]{}@&<>/:\\n\\t\\r",
      "quickAnalysis": true,
      "fieldType": "string",
      "fieldAnalysisAlias": null,
      "ltsSubFieldsInfoList": null,
      "ascii": []
    },
    {
      "fieldName": "memory",
      "caseSensitive": false,
      "includeChinese": false,
      "tokenizer": ", '\";=()[]{}@&<>/:\\n\\t\\r",
      "quickAnalysis": true,
      "fieldType": "float",
      "fieldAnalysisAlias": null,
      "ltsSubFieldsInfoList": null,
      "ascii": []
    },
    {
      "fieldName": "duration",
      "caseSensitive": false,
      "includeChinese": false,
      "tokenizer": ", '\";=()[]{}@&<>/:\\n\\t\\r",
      "quickAnalysis": true,
      "fieldType": "float",
      "fieldAnalysisAlias": null,
      "ltsSubFieldsInfoList": null,
      "ascii": []
    },
    {
      "fieldName": "cpu",
      "caseSensitive": false,
      "includeChinese": false,
      "tokenizer": ", '\";=()[]{}@&<>/:\\n\\t\\r",
      "quickAnalysis": true,
      "fieldType": "float",
      "fieldAnalysisAlias": null,
      "ltsSubFieldsInfoList": null,
      "ascii": []
    },
    {
      "fieldName": "storage",
      "caseSensitive": false,
      "includeChinese": false,
      "tokenizer": ", '\";=()[]{}@&<>/:\\n\\t\\r",
      "quickAnalysis": true,
      "fieldType": "float",
      "fieldAnalysisAlias": null,
      "ltsSubFieldsInfoList": null,
      "ascii": []
    },
    {
      "fieldName": "livedataTraceId",
      "caseSensitive": false,
      "includeChinese": false,
      "tokenizer": ", '\";=()[]{}@&<>/:\\n\\t\\r",
      "quickAnalysis": true,
      "fieldType": "string",
      "fieldAnalysisAlias": null,
      "ltsSubFieldsInfoList": null,
      "ascii": []
    },
    {
      "fieldName": "errorType",
      "caseSensitive": false,
      "includeChinese": false,
      "tokenizer": ", '\";=()[]{}@&<>/:\\n\\t\\r",
      "quickAnalysis": true,
      "fieldType": "string",
      "fieldAnalysisAlias": null,
      "ltsSubFieldsInfoList": null,
      "ascii": []
    }
  ]
}

EOF
)

out=$(curl --fail-with-body -sS \
    -H "Content-Type: application/json;charset=utf8" \
    -H "x-auth-token: $OTC_X_AUTH_TOKEN" \
    --data-binary "$payload" \
    "https://lts.${OTC_ROOT_DOMAIN_NAME}/v1.0/${OTC_SDK_PROJECTID}/groups/${LOG_GROUP_ID}/stream/${LOG_STREAM_ID}/index/config" \
    2>&1)

code=$(jq -r '.error_code' <<< "$out")
msg=$(jq -r '.error_msg' <<< "$out")
if [ "$code" != "SVCSTG.ALS.200200" ]; then
  printf "$FAIL Error: %s $ENDC\n" "$msg"
  exit 1
fi

printf "$OKGREEN Log stream index created successfully. $ENDC\n"
exit 0
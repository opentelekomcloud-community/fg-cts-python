#!/bin/bash

# Script to create a log stream index in T Cloud Public LTS for FunctionGraph
# Usage: createLogStreamIndex.sh OTC_X_AUTH_TOKEN LOG_GROUP_ID LOG_STREAM_ID

OTC_ROOT_DOMAIN_NAME=${OTC_ROOT_DOMAIN_NAME:-eu-de.otc.t-systems.com}

# check required commands are available
require_cmd() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "Missing required command: $1" >&2
    exit 1
  fi
}

require_cmd "curl"
require_cmd "jq"

if [ -z "$1" ] || [ -z "$2" ] || [ -z "$3" ]; then
  echo "Usage: createLogStreamIndex.sh OTC_X_AUTH_TOKEN LOG_GROUP_ID LOG_STREAM_ID"
  exit 1
fi

if [ -z "$OTC_SDK_PROJECTID" ]; then
  echo "OTC_SDK_PROJECTID is not set" >&2
  exit 1
fi

OTC_X_AUTH_TOKEN=${1}
LOG_GROUP_ID=${2}
LOG_STREAM_ID=${3}

echo "Creating Log Stream Index for LOG_GROUP_ID: $LOG_GROUP_ID on LOG_STREAM_ID: $LOG_STREAM_ID"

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
  echo "Error: $msg"
  exit 1
fi

echo "Log stream index created successfully."
exit 0
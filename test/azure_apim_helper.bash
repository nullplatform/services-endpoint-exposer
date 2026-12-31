# Shared by the INGRESS_TYPE=azure-apim bats tests: a copy of the service under BATS_TEST_TMPDIR, with np and tofu
# stubbed. np answers from JSON files in $FIXTURES and records what the scripts write; tofu
# records in $FIXTURES/tofu.log the runs of the api and link modules with its variables
# ("apply api <vars>", "destroy api <vars>") and the imports, and answers the
# outputs from those variables. A plan deletes the addresses listed in $FIXTURES/plan-deletes.
# curl stands for Azure: it answers the token request, and the list of the instance's APIs
# from $FIXTURES/apis.json (no API without it; a nextLink is followed to apis-<page>.json),
# and records each call, with what it got on stdin, in $FIXTURES/curl.log. After a tofu run
# the lists come from <name>-after.json (empty without it): what Azure holds once it ended.

helper_setup() {
  export SERVICE_PATH="$BATS_TEST_TMPDIR/service"
  export FIXTURES="$BATS_TEST_TMPDIR/fixtures"
  local src="$BATS_TEST_DIRNAME/.."
  mkdir -p "$SERVICE_PATH" "$FIXTURES" "$BATS_TEST_TMPDIR/bin"
  cp -R "$src/scripts" "$src/tofu" "$SERVICE_PATH/"
  rm -rf "$SERVICE_PATH"/tofu/azure-apim/*/.terraform

  cat >"$BATS_TEST_TMPDIR/bin/np" <<'STUB'
#!/bin/bash
args="$*" id="" body="" results="" link_action="" application=""
while [ $# -gt 0 ]; do
  case "$1" in
    --id) id="$2"; shift ;;
    --body) body="$2"; shift ;;
    --results) results="$2"; shift ;;
    --link-action-id) link_action="$2"; shift ;;
    --application-id) application="$2"; shift ;;
  esac
  shift
done
answer() { [ -f "$FIXTURES/$1" ] && cat "$FIXTURES/$1" || { echo "not found: $1" >&2; exit 1; }; }
case "$args" in
  "link list"*)
    # As the platform does for an agent's API key: a list from the organization alone is forbidden.
    if [ -f "$FIXTURES/organization-down" ] && [[ " $args " != *" --nrn organization="*":account="* ]]; then
      echo '{"error": "request failed with status 503: Service Unavailable"}'
      exit 1
    fi
    if [ ! -f "$FIXTURES/organization-key" ] && [[ " $args " != *" --nrn organization="*":account="* ]]; then
      echo '{"error": "request failed with status 403: Insufficient permissions to access the requested resource"}'
      exit 1
    fi
    printf '%s\n' "$args" >>"$FIXTURES/link-list.log"
    answer links.json ;;
  "link patch"*) printf '%s' "$body" >"$FIXTURES/patch.json" ;;
  "service action update"*) printf '%s' "$results" >"$FIXTURES/service-results.json" ;;
  "service patch"*) printf '%s' "$body" >"$FIXTURES/service-patch.json" ;;
  "link action update"*)
    printf '%s' "$link_action" >"$FIXTURES/action-id"
    printf '%s' "$results" >"$FIXTURES/results.json" ;;
  "scope list"*)
    printf '%s' "$application" >"$FIXTURES/scope-list-application"
    answer scopes.json ;;
  "service read"*) answer "service-$id.json" ;;
  "link read"*) answer "link-$id.json" ;;
  *) echo "unexpected np $args" >&2; exit 1 ;;
esac
STUB
  cat >"$BATS_TEST_TMPDIR/bin/tofu" <<'STUB'
#!/bin/bash
dir=""
for a in "$@"; do
  case "$a" in -chdir=*) dir="${a#-chdir=}" ;; esac
done
vars="$dir/terraform.tfvars.json"
module=$(basename "$dir")
case "${2:-}" in
  show)
    jq -Rsc '{resource_changes: [split("\n")[] | select(. != "") | {address: ., change: {actions: ["delete", "create"]}}]}' \
      "$FIXTURES/plan-deletes" 2>/dev/null || echo '{}' ;;
  init) echo "init $module $*" >>"$FIXTURES/tofu-init.log" ;;
  import)
    if [ -f "$FIXTURES/import-error" ]; then cat "$FIXTURES/import-error"; exit 1; fi
    echo "import ${*: -2:1} ${*: -1}" >>"$FIXTURES/tofu.log" ;;
  apply | destroy) echo "$2 $module $(jq -c . "$vars")" >>"$FIXTURES/tofu.log" ;;
  output)
    gateway=$(jq -r 'if .gateway_url != "" then .gateway_url else "https://\(.api_management_name).azure-api.net" end' "$vars")
    case "${4:-}" in
      api_url) echo "$gateway/$(jq -r .path "$vars")" ;;
      gateway_url) echo "$gateway" ;;
    esac ;;
esac
exit 0
STUB
  cat >"$BATS_TEST_TMPDIR/bin/curl" <<'STUB'
#!/bin/bash
url="${*: -1}"
echo "curl $* <<< $(cat)" >>"$FIXTURES/curl.log"
# Once tofu ran, the lists are what Azure holds afterwards: <name>-after.json, or nothing.
list() {
  if grep -qE '^(apply|destroy) ' "$FIXTURES/tofu.log" 2>/dev/null; then
    cat "$FIXTURES/$1-after.json" 2>/dev/null || echo '{"value":[]}'
  else
    cat "$FIXTURES/$1.json" 2>/dev/null || echo '{"value":[]}'
  fi
}
case "$url" in
  https://login.microsoftonline.com/*/oauth2/v2.0/token)
    if [ -f "$FIXTURES/token-denied" ]; then echo '{"error":"invalid_client","error_description":"denied"}'; else echo '{"access_token":"arm-token"}'; fi ;;
  https://management.azure.com/*/service/apim-example\?api-version=*)
    if [ -f "$FIXTURES/instance-forbidden" ]; then echo '{"error":{"code":"AuthorizationFailed","message":"no rights"}}'; exit 22; fi
    cat "$FIXTURES/instance.json" 2>/dev/null || echo '{"properties":{"gatewayUrl":"https://apim-example.azure-api.net","virtualNetworkType":"Internal","hostnameConfigurations":[{"type":"Proxy","hostName":"apim-example.azure-api.net"},{"type":"Proxy","hostName":"api.example.com"},{"type":"Management","hostName":"mgmt.example.com"}]}}' ;;
  https://management.azure.com/*/backends\?api-version=*)
    if [ -f "$FIXTURES/backends-forbidden" ]; then echo '{"error":{"code":"AuthorizationFailed","message":"no rights"}}'; exit 22; fi
    list backends ;;
  https://management.azure.com/*/operations\?api-version=*)
    if [ -f "$FIXTURES/operations-forbidden" ]; then echo '{"error":{"code":"AuthorizationFailed","message":"no rights"}}'; exit 22; fi
    list operations ;;
  https://management.azure.com/*/apis\?*page=*)
    cat "$FIXTURES/apis-${url##*page=}.json" ;;
  https://management.azure.com/*/apis\?api-version=*)
    if [ -f "$FIXTURES/apis-forbidden" ]; then echo '{"error":{"code":"AuthorizationFailed","message":"no rights"}}'; exit 22; fi
    list apis ;;
  *) echo "unexpected curl $url" >&2; exit 1 ;;
esac
STUB
  chmod +x "$BATS_TEST_TMPDIR/bin/np" "$BATS_TEST_TMPDIR/bin/tofu" "$BATS_TEST_TMPDIR/bin/curl"
  export PATH="$BATS_TEST_TMPDIR/bin:$PATH"

  export ARM_CLIENT_ID="00000000-0000-0000-0000-000000000001"
  export ARM_CLIENT_SECRET="REDACTED"
  export ARM_TENANT_ID="00000000-0000-0000-0000-000000000002"
  export ARM_SUBSCRIPTION_ID="00000000-0000-0000-0000-000000000000"
  export APIM_NAME="apim-example"
  export APIM_RESOURCE_GROUP="rg-apim"
  unset APIM_SUBSCRIPTION_ID APIM_GATEWAY_URL APIM_BACKEND_SCHEME APIM_BACKEND_VALIDATE_CERTIFICATE APIM_SUBSCRIPTION_REQUIRED APIM_PRODUCT AUTH_TYPE NP_ACTION_CONTEXT NP_API_KEY LINK_JSON AZURE_AUTHORITY_HOST RESOURCE_GROUP AZURE_FEDERATED_TOKEN_FILE AZURE_TFSTATE_STORAGE_ACCOUNT AZURE_TFSTATE_CONTAINER TOFU_FORBID_REPLACE
}

# shellcheck disable=SC2034  # read by the tests
SVC="5d1e7c2a-0000-0000-0000-000000000000"
# shellcheck disable=SC2034  # read by the tests
APIM="/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-apim/providers/Microsoft.ApiManagement/service/apim-example"

fixture() { # <file> <json>
  printf '%s' "$2" >"$FIXTURES/$1"
}

service_fixture() { # [attributes json] [entity nrn]
  local attrs="${1:-}"
  [ -n "$attrs" ] || attrs='{}'
  jq -nc --arg id "$SVC" --arg nrn "${2-organization=1:account=2:namespace=3:application=10}" --argjson attrs "$attrs" \
    '{id: $id, name: "Orders", slug: "orders", entity_nrn: $nrn, attributes: $attrs}' >"$FIXTURES/service-$SVC.json"
}

scope() { # <id> <slug> <domain> [status] [environment]
  jq -nc --argjson id "$1" --arg slug "$2" --arg domain "$3" --arg status "${4:-active}" --arg env "${5:-development}" \
    '{id: $id, slug: $slug, name: $slug, domain: $domain, status: $status, application_id: 10, dimensions: {environment: $env}}'
}

apis_fixture() { # [file] <name>=<path> ...
  local file=apis.json
  if [[ "${1:-}" == *.json ]]; then file="$1"; shift; fi
  printf '%s\n' "$@" | jq -Rsc '{value: [split("\n")[] | select(. != "") | {name: (. | split("=")[0]), properties: {path: (. | split("=")[1])}}]}' >"$FIXTURES/$file"
}

service_action() { # <create|update|delete> <script> [parameters json]
  local params="${3:-}"
  [ -n "$params" ] || params='{}'
  export CONTEXT
  CONTEXT=$(jq -nc --arg type "$1" --arg id "$SVC" --argjson params "$params" \
    '{id: "action-1", type: $type, service: {id: $id, slug: "orders"}, parameters: $params}')
  run bash "$SERVICE_PATH/scripts/azure-apim/$2"
}

# The link of application 10 by default; LINK_JSON overrides what the notification carries.
link_action() { # <create|update|delete> <script> [parameters json] [link attributes json]
  local params="${3:-}" attrs="${4:-}"
  [ -n "$params" ] || params='{}'
  [ -n "$attrs" ] || attrs='{}'
  export CONTEXT
  CONTEXT=$(jq -nc --arg type "$1" --arg id "$SVC" --argjson params "$params" --argjson attrs "$attrs" \
    --argjson link "${LINK_JSON:-null}" \
    '{id: "action-1", type: $type, service: {id: $id, slug: "orders"},
      link: ($link // {id: "9b2c6fbb-0000-0000-0000-000000000000", entity_nrn: "organization=1:account=2:namespace=3:application=10",
                       dimensions: {environment: "development"}, attributes: $attrs}),
      parameters: $params}')
  run bash "$SERVICE_PATH/scripts/azure-apim/$2"
}

# The variables of the last link run ("apply" or "destroy").
link_vars() { # <apply|destroy> <jq expression>
  grep -E "^$1 link " "$FIXTURES/tofu.log" | tail -1 | cut -d' ' -f3- | jq -r "$2"
}

operations_fixture() { # <name>=<METHOD>=<template> ...
  printf '%s\n' "$@" | jq -Rsc '{value: [split("\n")[] | select(. != "") | split("=") | {name: .[0], properties: {method: .[1], urlTemplate: .[2]}}]}' >"$FIXTURES/operations.json"
}

# The variables of the last run of the api module ("apply" or "destroy").
api_vars() { # <apply|destroy> <jq expression>
  grep -E "^$1 api " "$FIXTURES/tofu.log" | tail -1 | cut -d' ' -f3- | jq -r "$2"
}

stored() { # <jq expression on the attributes written to the service>
  jq -r ".attributes | $1" "$FIXTURES/service-patch.json"
}

# Fails when a line of tofu.log matches <extended regex>.
not_logged() {
  if grep -qE "$1" "$FIXTURES/tofu.log" 2>/dev/null; then
    return 1
  fi
}

no_tofu_run() {
  not_logged '^(apply|destroy) '
}

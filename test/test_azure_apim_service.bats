#!/usr/bin/env bats
# INGRESS_TYPE=azure-apim. Tests of the service scripts (service_apply, service_delete,
# read): the API a service is, how its domain, visibility and base path are checked
# against the instance, and what an update and a delete keep. np, tofu and curl are
# stubbed (azure_apim_helper.bash).

# shellcheck disable=SC2030,SC2031  # each test sets its own platform configuration, on purpose
load azure_apim_helper

NEW='{"domain_name":"apim-example.azure-api.net","visibility":"private","base_path":"orders/v1"}'
CREATED='{"domain_name":"apim-example.azure-api.net","visibility":"private","base_path":"orders/v1","auth_type":"none"}'

setup() {
  helper_setup
  service_fixture
  fixture links.json '{"results":[]}'
}

@test "create: the service is an empty API of the instance, on its domain and base path" {
  service_action create service_apply "$NEW"
  [ "$status" -eq 0 ]
  [ "$(api_vars apply .api_name)" = "orders-5d1e7c2a" ]
  [ "$(api_vars apply .api_management_name)" = "apim-example" ]
  [ "$(api_vars apply .resource_group_name)" = "rg-apim" ]
  [ "$(api_vars apply .path)" = "orders/v1" ]
  [ "$(api_vars apply .display_name)" = "Orders" ]
  [ "$(api_vars apply .subscription_required)" = "true" ]
  [ "$(api_vars apply .product_id)" = "" ]
  [ "$(stored '"\(.domain_name) \(.visibility) \(.base_path) \(.auth_type)"')" = "apim-example.azure-api.net private orders/v1 none" ]
  [ "$(stored 'keys | join(",")')" = "auth_type,base_path,domain_name,visibility" ]
  [ "$(jq -c . "$FIXTURES/service-results.json")" = "$(jq -c .attributes "$FIXTURES/service-patch.json")" ]
  [ "$(api_vars apply .gateway_url)" = "https://apim-example.azure-api.net" ]
  [[ "$output" == *"API orders-5d1e7c2a at https://apim-example.azure-api.net/orders/v1"* ]]
  not_logged '^import '
  [ ! -f "$FIXTURES/scope-list-application" ]
}

@test "create: a custom domain of the instance is taken, in any case and with the slashes of the base path removed" {
  service_action create service_apply '{"domain_name":"API.Example.com","visibility":"private","base_path":"/orders/"}'
  [ "$status" -eq 0 ]
  [ "$(api_vars apply .path)" = "orders" ]
  [[ "$output" == *"at https://api.example.com/orders;"* ]]
}

@test "create: a domain the gateway does not answer on is refused" {
  service_action create service_apply '{"domain_name":"other.example.com","visibility":"private","base_path":"orders"}'
  [ "$status" -ne 0 ]
  [[ "$output" == *"domain_name 'other.example.com' is not a hostname of the gateway of apim-example (api.example.com, apim-example.azure-api.net)"* ]]
  service_action create service_apply '{"domain_name":"mgmt.example.com","visibility":"private","base_path":"orders"}'
  [ "$status" -ne 0 ]
  no_tofu_run
}

@test "create: the visibility must be the gateway's" {
  service_action create service_apply '{"domain_name":"api.example.com","base_path":"orders"}'
  [ "$status" -ne 0 ]
  [[ "$output" == *"visibility 'public' does not match the gateway of apim-example, which is private"* ]]
  fixture instance.json '{"properties":{"gatewayUrl":"https://apim-example.azure-api.net","virtualNetworkType":"None"}}'
  service_action create service_apply "$NEW"
  [ "$status" -ne 0 ]
  [[ "$output" == *"which is public"* ]]
  no_tofu_run
  service_action create service_apply '{"domain_name":"apim-example.azure-api.net","base_path":"orders"}'
  [ "$status" -eq 0 ]
}

@test "create: the entry point the platform puts in front of the gateway is a domain too, with its own visibility" {
  export APIM_GATEWAY_URL="https://edge.example.com/"
  service_action create service_apply '{"domain_name":"edge.example.com","visibility":"public","base_path":"orders"}'
  [ "$status" -eq 0 ]
  [[ "$output" == *"at https://edge.example.com/orders;"* ]]
}

@test "create: without a domain, a base path, or with inline routes, nothing is asked of Azure" {
  service_action create service_apply '{"base_path":"orders"}'
  [ "$status" -ne 0 ]
  [[ "$output" == *"domain_name is required"* ]]
  service_action create service_apply '{"domain_name":"api.example.com","visibility":"private"}'
  [ "$status" -ne 0 ]
  [[ "$output" == *"base_path is required with INGRESS_TYPE=azure-apim"* ]]
  service_action create service_apply '{"routes":[{"path":"/x","methods":["GET"],"scope":"main"}]}'
  [ "$status" -ne 0 ]
  service_action create service_apply '{"domain_name":"api.example.com","visibility":"private","base_path":"orders","routes":[{"path":"/x"}]}'
  [ "$status" -ne 0 ]
  [[ "$output" == *"routes declared on the service are not supported"* ]]
  for bad in 'a//b' '../x' 'a/./b' 'a b' 'a?b'; do
    service_action create service_apply "$(jq -nc --arg p "$bad" '{domain_name: "api.example.com", visibility: "private", base_path: $p}')"
    [ "$status" -ne 0 ]
  done
  [ ! -f "$FIXTURES/curl.log" ]
  no_tofu_run
}

@test "create: a base path that starts or continues the path of another API is refused; shared text is not" {
  apis_fixture billing=sales/orders echo=echo
  for path in sales sales/orders sales/orders/v2 ECHO; do
    service_action create service_apply "$(jq -nc --arg p "$path" '{domain_name: "api.example.com", visibility: "private", base_path: $p}')"
    [ "$status" -ne 0 ]
    [[ "$output" == *"overlaps the path of another API"* ]]
  done
  no_tofu_run
  service_action create service_apply '{"domain_name":"api.example.com","visibility":"private","base_path":"sales-2/orders"}'
  [ "$status" -eq 0 ]
}

@test "create: every page of the instance's APIs is checked" {
  jq -nc '{value: [{name: "a", properties: {path: "a"}}], nextLink: "https://management.azure.com/x/apis?api-version=1&page=2"}' >"$FIXTURES/apis.json"
  apis_fixture apis-2.json billing=sales/orders
  service_action create service_apply '{"domain_name":"api.example.com","visibility":"private","base_path":"sales"}'
  [ "$status" -ne 0 ]
  [[ "$output" == *"overlaps the path of another API"* ]]
}

@test "create: the token goes to Azure Resource Manager only, and never in a command line" {
  jq -nc '{value: [], nextLink: "https://attacker.test/apis?page=2"}' >"$FIXTURES/apis.json"
  service_action create service_apply "$NEW"
  [ "$status" -ne 0 ]
  [[ "$output" == *"continues outside Azure Resource Manager"* ]]
  [ "$(grep -c attacker "$FIXTURES/curl.log")" = "0" ]
  [ "$(sed 's/ <<< .*//' "$FIXTURES/curl.log" | grep -cE 'arm-token|REDACTED')" = "0" ]
  no_tofu_run
}

@test "create: nothing is applied when the instance or its APIs cannot be read" {
  touch "$FIXTURES/instance-forbidden"
  service_action create service_apply "$NEW"
  [ "$status" -ne 0 ]
  [[ "$output" == *"could not read the instance apim-example: no rights"* ]]
  rm "$FIXTURES/instance-forbidden"
  touch "$FIXTURES/apis-forbidden"
  service_action create service_apply "$NEW"
  [ "$status" -ne 0 ]
  [[ "$output" == *"could not list the APIs of apim-example: no rights"*"nothing was changed"* ]]
  rm "$FIXTURES/apis-forbidden"
  touch "$FIXTURES/token-denied"
  service_action create service_apply "$NEW"
  [ "$status" -ne 0 ]
  [[ "$output" == *"could not get an Azure token"* ]]
  no_tofu_run
}

@test "create: the platform decides the subscription, the product and the instance" {
  export APIM_SUBSCRIPTION_REQUIRED=false APIM_PRODUCT=internal-apis APIM_SUBSCRIPTION_ID="11111111-1111-1111-1111-111111111111"
  service_action create service_apply "$NEW"
  [ "$status" -eq 0 ]
  [ "$(api_vars apply '"\(.subscription_required) \(.product_id) \(.subscription_id)"')" = "false internal-apis 11111111-1111-1111-1111-111111111111" ]
  unset APIM_NAME
  service_action create service_apply "$NEW"
  [ "$status" -ne 0 ]
  [[ "$output" == *"no API Management instance"* ]]
}

@test "update: keeps what the action does not carry, re-imports the API and protects it" {
  service_fixture "$CREATED"
  export APIM_PRODUCT=internal-apis
  service_action update service_apply '{}'
  [ "$status" -eq 0 ]
  [ "$(api_vars apply .path)" = "orders/v1" ]
  grep -qF "import azurerm_api_management_api.this $APIM/apis/orders-5d1e7c2a;rev=1" "$FIXTURES/tofu.log"
  grep -qF "import azurerm_api_management_product_api.this[0] $APIM/products/internal-apis/apis/orders-5d1e7c2a" "$FIXTURES/tofu.log"
  echo "azurerm_api_management_api.this" >"$FIXTURES/plan-deletes"
  service_action update service_apply '{}'
  [ "$status" -ne 0 ]
  [[ "$output" == *"would destroy and recreate: azurerm_api_management_api.this"* ]]
}

@test "update: the service's own API is not a conflict" {
  service_fixture "$CREATED"
  apis_fixture orders-5d1e7c2a=orders/v1
  service_action update service_apply '{}'
  [ "$status" -eq 0 ]
}

@test "delete: destroys the API, found again by its derived identifier, also when the create stored nothing" {
  service_action delete service_delete
  [ "$status" -eq 0 ]
  [ "$(api_vars destroy .api_name)" = "orders-5d1e7c2a" ]
  grep -qF "import azurerm_api_management_api.this $APIM/apis/orders-5d1e7c2a;rev=1" "$FIXTURES/tofu.log"
  not_logged 'azurerm_api_management_backend'
}

@test "delete: fails when the API is still in the instance afterwards" {
  apis_fixture apis-after.json orders-5d1e7c2a=orders/v1
  service_action delete service_delete
  [ "$status" -ne 0 ]
  [[ "$output" == *"API orders-5d1e7c2a is still in apim-example"* ]]
}

@test "delete: refused while applications are linked" {
  service_fixture "$CREATED"
  fixture links.json '{"results":[{"id":"link-1","status":"active","name":"app"}]}'
  service_action delete service_delete
  [ "$status" -ne 0 ]
  [[ "$output" == *"Unlink them before deleting the service"* ]]
  no_tofu_run
}

@test "delete: lists the links from the organization when the credential can, else from the account" {
  service_fixture "$CREATED"
  touch "$FIXTURES/organization-key"
  fixture links.json '{"results":[{"id":"link-1","status":"active","name":"app"}]}'
  service_action delete service_delete
  [ "$status" -ne 0 ]
  grep -q -- "--nrn organization=1 " "$FIXTURES/link-list.log"

  rm -f "$FIXTURES/organization-key" "$FIXTURES/link-list.log"
  service_action delete service_delete
  [ "$status" -ne 0 ]
  [[ "$output" == *"Unlink them before deleting the service"* ]]
  grep -q -- "--nrn organization=1:account=2 " "$FIXTURES/link-list.log"
}

@test "delete: refused when the links cannot be listed, for anything but a refusal of the organization list" {
  service_fixture "$CREATED"
  touch "$FIXTURES/organization-down"
  service_action delete service_delete
  [ "$status" -ne 0 ]
  [[ "$output" == *"could not list the links of service"*"status 503"* ]]
  [ ! -f "$FIXTURES/link-list.log" ]
  rm "$FIXTURES/organization-down" "$FIXTURES/links.json"
  service_action delete service_delete
  [ "$status" -ne 0 ]
  [[ "$output" == *"could not list the links of service"* ]]
  no_tofu_run
}

@test "read: returns the stored attributes" {
  service_fixture "$CREATED"
  service_action read read
  [ "$status" -eq 0 ]
  [ "$(jq -r '"\(.domain_name) \(.base_path) \(.visibility)"' "$FIXTURES/service-results.json")" = "apim-example.azure-api.net orders/v1 private" ]
}

@test "entrypoints: INGRESS_TYPE=azure-apim has a workflow for every action, each running a script that exists" {
  for action in create update delete read link unlink; do
    [ -f "$BATS_TEST_DIRNAME/../workflows/azure-apim/$action.yaml" ]
  done
  while IFS= read -r file; do
    [ -x "$BATS_TEST_DIRNAME/..${file#\$SERVICE_PATH}" ]
  done < <(grep -h 'file:' "$BATS_TEST_DIRNAME"/../workflows/azure-apim/*.yaml | sed -E 's/.*file: *"?([^"]*)"?/\1/')
}

@test "spec: base_path is optional, so the Istio installations are not asked for it" {
  run jq -e '.attributes.schema as $s | ($s.properties.base_path.type == "string")
    and (($s.required | index("base_path")) == null)
    and ($s.anyOf == [{"required": ["domain_name"]}, {"required": ["routes"]}])' "$BATS_TEST_DIRNAME/../specs/service-spec.json.tpl"
  [ "$status" -eq 0 ]
}

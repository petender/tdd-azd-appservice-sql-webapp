#!/bin/sh
set -eu

if [ -z "${AZURE_RESOURCE_GROUP:-}" ] || [ -z "${AZURE_APP_SERVICE_NAME:-}" ] || [ -z "${AZURE_SQL_SERVER_NAME:-}" ]; then
  echo "Missing azd deployment outputs; SQL firewall rules were not changed." >&2
  exit 1
fi

SQL_SERVER_NAME="$AZURE_SQL_SERVER_NAME"
OUTBOUND_IPS=$(az webapp show --resource-group "$AZURE_RESOURCE_GROUP" --name "$AZURE_APP_SERVICE_NAME" --query outboundIpAddresses -o tsv)

IFS=','
set -f
for IP in $OUTBOUND_IPS; do
  SAFE_IP=$(printf "%s" "$IP" | tr . -)
  RULE="AppService-$SAFE_IP"
  az sql server firewall-rule create     --resource-group "$AZURE_RESOURCE_GROUP"     --server "$SQL_SERVER_NAME"     --name "$RULE"     --start-ip-address "$IP"     --end-ip-address "$IP" >/dev/null
done
set +f
unset IFS

echo "Configured SQL firewall rules for App Service outbound IPs."

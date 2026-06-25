#!/bin/bash
# Tests reachability of the GTM MCP server endpoint.
# A 401 response means the server is up and requires OAuth — expected behavior.
# Any other error (connection refused, timeout, 5xx) indicates a problem.

GTM_MCP_URL="https://gtm-mcp.stape.ai/mcp"
TIMEOUT=10

echo "Testing GTM MCP server connection..."
echo "URL: $GTM_MCP_URL"
echo ""

HTTP_CODE=$(curl -sS -o /dev/null -w "%{http_code}" --max-time "$TIMEOUT" "$GTM_MCP_URL" 2>&1)
CURL_EXIT=$?

if [ "$CURL_EXIT" -ne 0 ]; then
  echo "FAIL: curl error (exit code $CURL_EXIT) — server may be unreachable or timed out."
  exit 1
fi

if [ "$HTTP_CODE" -eq 401 ]; then
  echo "PASS: Server is reachable and returned 401 (OAuth required) — connection OK."
  exit 0
elif [ "$HTTP_CODE" -ge 200 ] && [ "$HTTP_CODE" -lt 300 ]; then
  echo "PASS: Server is reachable and returned $HTTP_CODE."
  exit 0
else
  echo "FAIL: Unexpected HTTP status $HTTP_CODE."
  exit 1
fi

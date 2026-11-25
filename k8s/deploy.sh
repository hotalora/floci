#!/bin/sh
set -e

MCP_KUBECONFIG="$(pwd)/mcp-kubeconfig"
# AUTH_KUBECONFIG="$(pwd)/auth-kubeconfig"

echo "=== Creating kubeconfigs ==="

aws --endpoint-url http://localhost:4566 \
    --region us-east-1 \
    eks update-kubeconfig \
    --name mcp-cluster \
    --kubeconfig "$MCP_KUBECONFIG"

# aws --endpoint-url http://localhost:4566 \
#     --region us-east-1 \
#     eks update-kubeconfig \
#     --name auth-cluster \
#     --kubeconfig "$AUTH_KUBECONFIG"


echo "=== Deploying MCP ==="

kubectl --kubeconfig "$MCP_KUBECONFIG" \
    apply -f templates/mcp/configmap.yaml

kubectl --kubeconfig "$MCP_KUBECONFIG" \
    apply -f templates/mcp/deployment.yaml

kubectl --kubeconfig "$MCP_KUBECONFIG" \
    apply -f templates/mcp/service.yaml

kubectl --kubeconfig "$MCP_KUBECONFIG" \
    apply -f templates/mcp/gateway.yaml

kubectl --kubeconfig "$MCP_KUBECONFIG" \
    apply -f templates/mcp/virtualservice.yaml

kubectl --kubeconfig "$MCP_KUBECONFIG" \
    apply -f templates/mcp/hpa.yaml

# kubectl --kubeconfig "$MCP_KUBECONFIG" \
#     apply -f templates/mcp/authorization.yaml

# kubectl --kubeconfig "$MCP_KUBECONFIG" \
#     apply -f templates/mcp/authentication.yaml

# kubectl --kubeconfig "$MCP_KUBECONFIG" \
#     apply -f templates/mcp/authorization-cognito.yaml


kubectl --kubeconfig "$MCP_KUBECONFIG" \
    apply -f templates/mcp/service-entry.yaml

# echo "=== Deploying AUTH ==="

# kubectl --kubeconfig "$AUTH_KUBECONFIG" \
#     apply -f templates/auth/configmap.yaml

# kubectl --kubeconfig "$AUTH_KUBECONFIG" \
#     apply -f templates/auth/deployment.yaml

# kubectl --kubeconfig "$AUTH_KUBECONFIG" \
#     apply -f templates/auth/service.yaml

# kubectl --kubeconfig "$AUTH_KUBECONFIG" \
#     apply -f templates/auth/gateway.yaml

# kubectl --kubeconfig "$AUTH_KUBECONFIG" \
#     apply -f templates/auth/virtualservice.yaml

# kubectl --kubeconfig "$AUTH_KUBECONFIG" \
#     apply -f templates/auth/hpa.yaml


echo "=== Restarting MCP deployment ==="

kubectl --kubeconfig "$MCP_KUBECONFIG" \
    rollout restart deployment/mcp \
    -n mcp

# echo "=== Restarting AUTH deployment ==="

# kubectl --kubeconfig "$AUTH_KUBECONFIG" \
#     rollout restart deployment/authorizer \
#     -n auth


echo "=== Waiting for deployments ==="

kubectl --kubeconfig "$MCP_KUBECONFIG" \
    rollout status deployment/mcp \
    -n mcp

# kubectl --kubeconfig "$AUTH_KUBECONFIG" \
#     rollout status deployment/authorizer \
#     -n auth

echo "=== Deployment completed ==="
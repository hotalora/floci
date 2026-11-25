#!/bin/sh
set -e


aws() {
aws.exe "$@"
}

ISTIOCTL="$(pwd)/istio-1.27.3/bin/istioctl.exe"
MCP_KUBECONFIG="$(pwd)/mcp-kubeconfig"
AUTH_KUBECONFIG="$(pwd)/auth-kubeconfig"

echo "kubeconfig for connect"

echo "$MCP_KUBECONFIG"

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


# curl -L https://istio.io/downloadIstio | ISTIO_VERSION=1.27.3 sh -

echo
echo "=== MCP cluster ==="

kubectl \
    --kubeconfig "$MCP_KUBECONFIG" \
    get nodes

# echo
# echo "=== AUTH cluster ==="

# kubectl \
#     --kubeconfig "$AUTH_KUBECONFIG" \
#     get nodes

# ============================================================
# ISTIO MCP
# ============================================================

echo
echo "============================================================"
echo " ISTIO MCP"
echo "============================================================"

echo
echo "=== Installing Istio in MCP cluster ==="

"$ISTIOCTL" install \
    --kubeconfig "$MCP_KUBECONFIG" \
    -f ./templates/mcp-istio.yaml \
    -y

echo
echo "=== Istio installed in MCP cluster ==="

# ============================================================
# ISTIO AUTH
# ============================================================

# echo
# echo "============================================================"
# echo " ISTIO AUTH"
# echo "============================================================"

# echo
# echo "=== Installing Istio in AUTH cluster ==="

# "$ISTIOCTL" install \
#     --kubeconfig "$AUTH_KUBECONFIG" \
#     -f ./templates/auth-istio.yaml \
#     -y

# echo
# echo "=== Istio installed in AUTH cluster ==="

# ============================================================
# ISTIO MULTICLUSTER
# ============================================================

echo
echo "============================================================"
echo " ISTIO MULTICLUSTER"
echo "============================================================"

# ------------------------------------------------------------
# MCP -> AUTH
# ------------------------------------------------------------

# echo
# echo "=== Creating MCP remote secret ==="

# "$ISTIOCTL" create-remote-secret \
#     --kubeconfig "$MCP_KUBECONFIG" \
#     --name="$MCP_CONTEXT" \
#     | kubectl \
#         --kubeconfig "$AUTH_KUBECONFIG" \
#         apply -f -

# echo
# echo "=== MCP remote secret created ==="

# ------------------------------------------------------------
# AUTH -> MCP
# ------------------------------------------------------------

# echo
# echo "=== Creating AUTH remote secret ==="

# "$ISTIOCTL" create-remote-secret \
#     --kubeconfig "$AUTH_KUBECONFIG" \
#     --name="$AUTH_CONTEXT" \
#     | kubectl \
#         --kubeconfig "$MCP_KUBECONFIG" \
#         apply -f -

# echo
# echo "=== AUTH remote secret created ==="

# ============================================================
# FINAL VALIDATION
# ============================================================

echo
echo "============================================================"
echo " FINAL VALIDATION"
echo "============================================================"

echo
echo "=== MCP nodes ==="

kubectl \
    --kubeconfig "$MCP_KUBECONFIG" \
    get nodes

# echo
# echo "=== AUTH nodes ==="

# kubectl \
#     --kubeconfig "$AUTH_KUBECONFIG" \
#     get nodes

echo
echo "=== MCP Istio ==="

kubectl \
    --kubeconfig "$MCP_KUBECONFIG" \
    get pods -n istio-system

# echo
# echo "=== AUTH Istio ==="

# kubectl \
#     --kubeconfig "$AUTH_KUBECONFIG" \
#     get pods -n istio-system

echo
echo "============================================================"
echo " Setup completed successfully "
echo "============================================================"



echo "=== Creating namespaces ==="


kubectl --kubeconfig "$MCP_KUBECONFIG" \
    create namespace mcp \
    --dry-run=client -o yaml |
    kubectl --kubeconfig "$MCP_KUBECONFIG" apply -f -

# kubectl --kubeconfig "$AUTH_KUBECONFIG" \
#     create namespace auth \
#     --dry-run=client -o yaml |
#     kubectl --kubeconfig "$AUTH_KUBECONFIG" apply -f -

echo "=== Enabling Istio sidecars ==="

kubectl --kubeconfig "$MCP_KUBECONFIG" \
    label namespace mcp istio-injection=enabled --overwrite

# kubectl --kubeconfig "$AUTH_KUBECONFIG" \
#     label namespace auth istio-injection=enabled --overwrite



echo "=== Setup completed ==="


echo "cognito resource creation"

aws cognito-idp create-resource-server \
  --endpoint-url http://localhost:4566 \
  --region us-east-1 \
  --user-pool-id us-east-1_01f05213d \
  --identifier mcp-api \
  --name "MCP API" \
  --scopes ScopeName=invoke,ScopeDescription="Invoke MCP API"


#     | |  VpcId                    |  vpc-f77a0504                                                      |
#   | |  McpClusterName           |  mcp-cluster                                                       |
#   | |  AuthClusterName          |  auth-cluster                                                      |
#   | |  PrivateSubnetA           |  subnet-d295aab5                                                   |
#   | |  PrivateSubnetB           |  subnet-0fead358                                                   |
#   | |  UserPoolId               |  us-east-1_cd1f43a74                                               |
#   | |  ClientId                 |  4be6c21c58884cd78eeb0b3f9e                                        |
#   | |  ClientSecret             |  18c092e87f684687b91c6fdf9839c83bad2c5d4046134edc8ede05489d7158e4  |
#   | |  ResourceServerIdentifier |  mcp-api 
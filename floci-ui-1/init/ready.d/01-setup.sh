#!/bin/sh
set -e

AWS_ENDPOINT="http://localhost:4566"
REGION="us-east-1"

# MCP_SERVER="https://floci-eks-mcp-cluster:6443"
# AUTH_SERVER="https://floci-eks-auth-cluster:6443"

MAX_ATTEMPTS=30
RETRY_SECONDS=5

echo "============================================================"
echo " Floci EKS + Istio initialization"
echo "============================================================"

echo
echo "=== Creating EKS stack ==="

aws --endpoint-url "$AWS_ENDPOINT" \
    --region "$REGION" \
    cloudformation create-stack \
    --stack-name eks-mcp-auth \
    --template-body file:///etc/floci/init/files/template.yaml \
    --capabilities CAPABILITY_NAMED_IAM \
    --parameters ParameterKey=KubernetesVersion,ParameterValue=1.31

echo
echo "=== Waiting for EKS stack ==="

aws --endpoint-url "$AWS_ENDPOINT" \
    --region "$REGION" \
    cloudformation wait stack-create-complete \
    --stack-name eks-mcp-auth



echo
echo "=== CloudFormation outputs ==="

aws --endpoint-url "$AWS_ENDPOINT" \
    --region "$REGION" \
    cloudformation describe-stacks \
    --stack-name eks-mcp-auth \
    --query 'Stacks[0].Outputs' \
    --output table


echo
echo "=== CloudFormation stack created ==="


# ============================================================
# WAIT FOR MCP K3S API
# ============================================================

# echo
# echo "=== Waiting for MCP Kubernetes API ==="

# attempt=1

# while [ "$attempt" -le "$MAX_ATTEMPTS" ]; do

#     echo "Checking MCP Kubernetes API (attempt $attempt/$MAX_ATTEMPTS)..."

#     if curl -sk -f \
#         --connect-timeout 2 \
#         --max-time 5 \
#         "$MCP_SERVER/version" \
#         > /tmp/mcp-version.json
#     then
#         echo "MCP Kubernetes API is ready"
#         cat /tmp/mcp-version.json
#         break
#     fi

#     echo "MCP Kubernetes API is not ready yet..."

#     if [ "$attempt" -eq "$MAX_ATTEMPTS" ]; then
#         echo "ERROR: MCP Kubernetes API did not become ready"

#         echo
#         echo "=== MCP connectivity diagnostics ==="

#         getent hosts floci-eks-mcp-cluster || true

#         curl -skv \
#             --connect-timeout 2 \
#             --max-time 5 \
#             "$MCP_SERVER/version" || true

#         exit 1
#     fi

#     attempt=$((attempt + 1))
#     sleep "$RETRY_SECONDS"
# done

# ============================================================
# WAIT FOR AUTH K3S API
# ============================================================

# echo
# echo "=== Waiting for AUTH Kubernetes API ==="

# attempt=1

# while [ "$attempt" -le "$MAX_ATTEMPTS" ]; do

#     echo "Checking AUTH Kubernetes API (attempt $attempt/$MAX_ATTEMPTS)..."

#     if curl -sk -f \
#         --connect-timeout 2 \
#         --max-time 5 \
#         "$AUTH_SERVER/version" \
#         > /tmp/auth-version.json
#     then
#         echo "AUTH Kubernetes API is ready"
#         cat /tmp/auth-version.json
#         break
#     fi

#     echo "AUTH Kubernetes API is not ready yet..."

#     if [ "$attempt" -eq "$MAX_ATTEMPTS" ]; then
#         echo "ERROR: AUTH Kubernetes API did not become ready"

#         echo
#         echo "=== AUTH connectivity diagnostics ==="

#         getent hosts floci-eks-auth-cluster || true

#         curl -skv \
#             --connect-timeout 2 \
#             --max-time 5 \
#             "$AUTH_SERVER/version" || true

#         exit 1
#     fi

#     attempt=$((attempt + 1))
#     sleep "$RETRY_SECONDS"
# done

# echo
# echo "============================================================"
# echo " Kubernetes APIs are ready"
# echo "============================================================"
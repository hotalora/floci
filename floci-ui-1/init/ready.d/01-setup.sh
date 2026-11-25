#!/bin/sh
set -e

AWS_ENDPOINT="http://localhost:4566"
REGION="us-east-1"

# MCP_SERVER="https://floci-eks-mcp-cluster:6443"
# AUTH_SERVER="https://floci-eks-auth-cluster:6443"

MAX_ATTEMPTS=30
RETRY_SECONDS=5

# echo "============================================================"
# echo " Floci EKS + Istio initialization"
# echo "============================================================"

# echo
# echo "=== Creating EKS stack ==="

# aws --endpoint-url "$AWS_ENDPOINT" \
#     --region "$REGION" \
#     cloudformation create-stack \
#     --stack-name eks-mcp-auth \
#     --template-body file:///etc/floci/init/files/template.yaml \
#     --capabilities CAPABILITY_NAMED_IAM \
#     --parameters ParameterKey=KubernetesVersion,ParameterValue=1.31

# echo
# echo "=== Waiting for EKS stack ==="

# aws --endpoint-url "$AWS_ENDPOINT" \
#     --region "$REGION" \
#     cloudformation wait stack-create-complete \
#     --stack-name eks-mcp-auth



# echo
# echo "=== CloudFormation outputs ==="

# aws --endpoint-url "$AWS_ENDPOINT" \
#     --region "$REGION" \
#     cloudformation describe-stacks \
#     --stack-name eks-mcp-auth \
#     --query 'Stacks[0].Outputs' \
#     --output table



echo
echo "=== Creating Agentcore stacks ==="





aws --endpoint-url "$AWS_ENDPOINT" \
  --region "$REGION" \
  cloudformation deploy \
  --stack-name agentcore-poc-cognito \
  --template-file /etc/floci/init/files/01-cognito.yaml \
  --parameter-overrides \
    pEnvironment=dev \
    pApplicationCode=nu0145001 \
    pProjectName=agentcore-gateway \
    pCognitoDomainPrefix=mcp



echo
echo "=== Uploading Lambda artifact ==="

aws --endpoint-url "$AWS_ENDPOINT" \
  --region "$REGION" \
    s3 cp \
    /etc/floci/init/files/lambda_code.zip \
    s3://nu1437001-arch-deploy-pdn-bucket/lambdas/node.zip


aws --endpoint-url "$AWS_ENDPOINT" \
  --region "$REGION" \
  cloudformation deploy \
  --stack-name agentcore-poc-core \
  --template-file /etc/floci/init/files/02-agentcore.yaml \
  --parameter-overrides \
    pEnvironment=dev \
    pApplicationCode=nu0145001 \
    pProjectName=agentcore-gateway














echo
echo "=== Reading Cognito configuration ==="

COGNITO_CLIENT_ID=$(aws \
  --endpoint-url "$AWS_ENDPOINT" \
  --region "$REGION" \
  cloudformation describe-stacks \
  --stack-name agentcore-poc-cognito \
  --query "Stacks[0].Outputs[?OutputKey=='CognitoM2MClientId'].OutputValue" \
  --output text)

COGNITO_DISCOVERY_URL=$(aws \
  --endpoint-url "$AWS_ENDPOINT" \
  --region "$REGION" \
  cloudformation describe-stacks \
  --stack-name agentcore-poc-cognito \
  --query "Stacks[0].Outputs[?OutputKey=='CognitoDiscoveryUrl'].OutputValue" \
  --output text)

ROLE_ARN=$(aws \
  --endpoint-url "$AWS_ENDPOINT" \
  --region "$REGION" \
  iam get-role \
  --role-name nu0145001-agentcore-gateway-gateway-role-dev \
  --query 'Role.Arn' \
  --output text)

USER_POOL_ID=$(aws \
  --endpoint-url "$AWS_ENDPOINT" \
  --region "$REGION" \
  cloudformation describe-stacks \
  --stack-name agentcore-poc-cognito \
  --query "Stacks[0].Outputs[?OutputKey=='CognitoUserPoolId'].OutputValue" \
  --output text)

echo "ClientId: $COGNITO_CLIENT_ID"
echo "CognitoUserPoolId: $USER_POOL_ID"
echo "DiscoveryUrl: $COGNITO_DISCOVERY_URL"
echo "RoleArn: $ROLE_ARN"

echo
echo "=== Creating AgentCore Gateway ==="

GATEWAY_RESPONSE=$(curl -s \
  -X POST "$AWS_ENDPOINT/gateways" \
  -H "Content-Type: application/json" \
  -d "{
    \"name\": \"nu0145001-agentcore-gateway-core-gw-dev\",
    \"description\": \"AgentCore MCP Gateway used by the target management PoC.\",
    \"protocolType\": \"MCP\",
    \"authorizerType\": \"CUSTOM_JWT\",
    \"exceptionLevel\": \"DEBUG\",
    \"roleArn\": \"$ROLE_ARN\",
    \"authorizerConfiguration\": {
      \"customJWTAuthorizer\": {
        \"allowedAudience\": [
          \"$COGNITO_CLIENT_ID\"
        ],
        \"discoveryUrl\": \"$COGNITO_DISCOVERY_URL\"
      }
    }
  }")

echo "$GATEWAY_RESPONSE"

GATEWAY_ID=$(echo "$GATEWAY_RESPONSE" | sed -n 's/.*"gatewayId"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p')

echo "Gateway ID: $GATEWAY_ID"

if [ -z "$GATEWAY_ID" ] || [ "$GATEWAY_ID" = "null" ]; then
  echo "Failed to create AgentCore Gateway"
  exit 1
fi




aws --endpoint-url "$AWS_ENDPOINT" \
  --region "$REGION" \
  cognito-idp create-resource-server \
  --user-pool-id "$USER_POOL_ID" \
  --identifier nu0145001-agentcore-gateway-target-mgm-api \
  --name nu0145001-agentcore-gateway-target-mgm-api \
  --scopes ScopeName=invoke,ScopeDescription="Allows invoking the Target Management API" \
  --endpoint-url http://localhost:4566








aws --endpoint-url "$AWS_ENDPOINT" \
  --region "$REGION" \
  cloudformation deploy \
  --stack-name agentcore-poc-target-management \
  --template-file /etc/floci/init/files/03-target-management.yaml \
  --parameter-overrides \
    pEnvironment=dev \
    pApplicationCode=nu0145001 \
    pProjectName=agentcore-gateway \
    pGatewayId="$GATEWAY_ID"





echo
echo "=== CloudFormation stack created ==="

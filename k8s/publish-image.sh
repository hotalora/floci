#!/bin/sh
set -e

export AWS_ENDPOINT=http://localhost:4566

# aws.exe ecr create-repository \
#   --repository-name mcp-server \
#   --endpoint-url "$AWS_ENDPOINT"

# aws ecr create-repository \
#   --repository-name authorization-service \
#   --endpoint-url "$AWS_ENDPOINT"


# describir repos
aws.exe ecr describe-repositories \
  --repository-name mcp-server \
  --endpoint-url "$AWS_ENDPOINT" \
  --query 'repositories[0].repositoryUri' \
  --output text

echo "autenticando"

# autenticar
aws.exe ecr get-login-password \
  --endpoint-url "$AWS_ENDPOINT" \
| docker login \
    --username AWS \
    --password-stdin \
    localhost:5100


echo "build"
# docker build -t authorization-service ../api/deployment

docker build -t mcp-server ../mcp/deployment


docker tag mcp-server:latest \
  000000000000.dkr.ecr.us-east-1.localhost:5100/mcp-server:v1

# docker tag authorization-service:latest \
#   000000000000.dkr.ecr.us-east-1.localhost:5100/authorization-service:v1

echo "push"

docker tag mcp-server:latest \
  localhost:5100/mcp-server:v1

# docker tag authorization-service:latest \
#   localhost:5100/authorization-service:v1

docker push \
  000000000000.dkr.ecr.us-east-1.localhost:5100/mcp-server:v1

# docker push \
#   000000000000.dkr.ecr.us-east-1.localhost:5100/authorization-service:v1
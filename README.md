## 1. comandos utiles


### Cognito

#### crear userpoool
aws cognito-idp create-resource-server \
  --endpoint-url http://localhost:4566 \
  --region us-east-1 \
  --user-pool-id us-east-1_cd1f43a74 \
  --identifier mcp-api \
  --name "MCP API" \
  --scopes ScopeName=invoke,ScopeDescription="Invoke MCP API"


#### generar token

$ TOKEN=$(curl -s \                                         
  -u "${CLIENT_ID}:${CLIENT_SECRET}" \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -d "grant_type=client_credentials&scope=mcp-api/invoke" \
  http://localhost:4566/cognito-idp/oauth2/token \
  | jq -r '.access_token')


### Port fporward


kubectl --kubeconfig "$(pwd)/mcp-kubeconfig.yaml"   --insecure-skip-tls-verify=true   port-forward   -n istio-system   svc/istio-ingressgateway   8080:80



###get pods

kubectl --kubeconfig "$(pwd)/mcp-kubeconfig.yaml"   --insecure-skip-tls-verify=true   get pods -n mcp

### docker composer
docker compose down --remove-orphans
docker compose up --build --force-recreate > logs.txt


#### query sin cognito:

curl --location 'http://localhost:8080/api/mcp' \
--header 'Host: mcp.example.local' \
--header 'Content-Type: application/json' \
--header 'response-code: 200' \
--data '{}'


No olvidar remplazar el id del pool en authentication.yaml y en el donde se pida
#####################


TOKEN=$(curl -s -u "dbfa8cb191504b1580cc506c51:4303d5632aca4fca81ed1268c4cd13425cce90ddfc8c40d28da136d9719d287c"  -H "Content-Type: application x-www-form-urlencoded"  -d "grant_type=client_credentials&scope=mcp-api invoke"  http://localhost:4566/cognito-idp/oauth2/token  | jq -r '.access_token')



curl -s -u "dbfa8cb191504b1580cc506c51:4303d5632aca4fca81ed1268c4cd13425cce90ddfc8c40d28da136d9719d287c" \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -d "grant_type=client_credentials&scope=mcp-api/invoke" \
  http://localhost:4566/cognito-idp/oauth2/token | jq .
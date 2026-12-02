#!/bin/bash
REGION="us-east-1"
QUEUE_URL=$(aws sqs get-queue-url --queue-name cleanmarket-ordenes-queue --query 'QueueUrl' --output text --region "$REGION")

echo "=== 1. AUDITORÍA DE SECURITY GROUPS Y ESTADO EKS ==="
aws ec2 describe-security-groups \
  --filters "Name=group-name,Values=cleanmarket-*" \
  --query "SecurityGroups[*].{Name:GroupName,ID:GroupId,Ingress:IpPermissions}" \
  --output json --region "$REGION"

kubectl get nodes -o wide
kubectl get pods -n cleanmarket -o wide
kubectl get ingress -n cleanmarket

echo "=== 2. INSERCIÓN Y VALIDACIÓN DE CARRITO EN DYNAMODB (TTL 24H) ==="
TTL_24H=$(($(date +%s) + 86400))

aws lambda invoke \
  --function-name cleanmarket-procesar-carrito \
  --payload '{"httpMethod":"POST","body":"{\"userId\":\"cliente-demo-1\",\"productId\":10,\"nombre\":\"Prueba 2 de producto\",\"precio\":3743901,\"cantidad\":1,\"expiresAt\":'"$TTL_24H"'}"}' \
  --cli-binary-format raw-in-base64-out \
  --region "$REGION" \
  respuesta.json && cat respuesta.json

aws lambda invoke \
  --function-name cleanmarket-procesar-carrito \
  --payload '{"httpMethod":"POST","body":"{\"userId\":\"cliente-demo-1\",\"productId\":64,\"nombre\":\"Palta Hass 1kg\",\"precio\":8401,\"cantidad\":1,\"expiresAt\":'"$TTL_24H"'}"}' \
  --cli-binary-format raw-in-base64-out \
  --region "$REGION" \
  respuesta.json && cat respuesta.json

aws lambda invoke \
  --function-name cleanmarket-procesar-carrito \
  --payload '{"httpMethod":"POST","body":"{\"userId\":\"cliente-demo-1\",\"productId\":2,\"nombre\":\"Desinfectante multiuso 1L\",\"precio\":3490,\"cantidad\":2,\"expiresAt\":'"$TTL_24H"'}"}' \
  --cli-binary-format raw-in-base64-out \
  --region "$REGION" \
  respuesta.json && cat respuesta.json

aws dynamodb describe-table --table-name carrito-cleanmarket --query "Table.KeySchema" --region "$REGION"
aws dynamodb scan --table-name carrito-cleanmarket --region "$REGION"

echo "=== 3. VERIFICACIÓN DE COLA SQS Y PERSISTENCIA EN RDS MYSQL ==="
aws sqs get-queue-attributes \
  --queue-url "$QUEUE_URL" \
  --attribute-names ApproximateNumberOfMessages ApproximateNumberOfMessagesNotVisible \
  --output table --region "$REGION"

POD_GET=$(kubectl get pods -n cleanmarket -l app=get-products --field-selector=status.phase=Running -o jsonpath='{.items[0].metadata.name}')
kubectl exec -n cleanmarket "$POD_GET" -- node -e '
const mysql = require("mysql2/promise");
(async () => {
  const conn = await mysql.createConnection({
    host: process.env.DB_HOST,
    user: process.env.DB_USER,
    password: process.env.DB_PASS,
    database: "cleanmarket"
  });
  const [ordenes] = await conn.query("SELECT id, user_id, total, estado, items, processed_at FROM ordenes;");
  console.table(ordenes);
  await conn.end();
})();
'

echo "=== 4. AUDITORÍA DE LOG GROUPS EN CLOUDWATCH ==="
aws logs describe-log-groups \
  --log-group-name-prefix /aws/lambda/cleanmarket \
  --query 'logGroups[*].[logGroupName,storedBytes]' \
  --output table --region "$REGION"

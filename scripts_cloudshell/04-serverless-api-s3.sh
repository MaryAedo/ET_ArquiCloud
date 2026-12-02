#!/bin/bash
REGION="us-east-1"
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
BUCKET_NAME="cleanmarket-frontend-mam-${ACCOUNT_ID}"
API_ID="js0ah7pm07"

# 1. Tabla Amazon DynamoDB con Clave Compuesta y TTL
aws dynamodb create-table \
  --table-name carrito-cleanmarket \
  --attribute-definitions \
      AttributeName=userId,AttributeType=S \
      AttributeName=productId,AttributeType=S \
  --key-schema \
      AttributeName=userId,KeyType=HASH \
      AttributeName=productId,KeyType=RANGE \
  --billing-mode PAY_PER_REQUEST \
  --region "$REGION"

aws dynamodb update-time-to-live \
  --table-name carrito-cleanmarket \
  --time-to-live-specification "Enabled=true, AttributeName=expiresAt" \
  --region "$REGION"

# 2. Cola Amazon SQS
aws sqs create-queue \
  --queue-name cleanmarket-ordenes-queue \
  --region "$REGION"

# 3. Configuración de CORS global en Amazon API Gateway (HTTP API)
aws apigatewayv2 update-api \
  --api-id "$API_ID" \
  --cors-configuration '{"AllowOrigins": ["*"], "AllowMethods": ["GET", "POST", "PUT", "DELETE", "OPTIONS"], "AllowHeaders": ["Content-Type", "Authorization", "X-Amz-Date", "X-Api-Key", "X-Amz-Security-Token"]}' \
  --region "$REGION"

# 4. Despliegue de Frontend Estático Unificado (index.html) en S3
aws s3 mb "s3://${BUCKET_NAME}" --region "$REGION" 2>/dev/null || true
aws s3 website "s3://${BUCKET_NAME}/" --index-document index.html --error-document index.html
aws s3 cp S3Frontend/index.html "s3://${BUCKET_NAME}/" --region "$REGION"

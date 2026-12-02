#!/bin/bash
REGION="us-east-1"
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)

# 1. Autenticación y Push en Amazon ECR
aws ecr get-login-password --region "$REGION" | docker login --username AWS --password-stdin "${ACCOUNT_ID}.dkr.ecr.${REGION}.amazonaws.com"

for SERVICE in get-products create-product update-product delete-product; do
  aws ecr create-repository --repository-name "cleanmarket-${SERVICE}" --region "$REGION" 2>/dev/null || true
  docker build -t "cleanmarket-${SERVICE}" "./microserviciosEKSBackend/${SERVICE}"
  docker tag "cleanmarket-${SERVICE}:latest" "${ACCOUNT_ID}.dkr.ecr.${REGION}.amazonaws.com/cleanmarket-${SERVICE}:latest"
  docker push "${ACCOUNT_ID}.dkr.ecr.${REGION}.amazonaws.com/cleanmarket-${SERVICE}:latest"
done

# 2. Creación de Clúster EKS (requiere archivo eks-cleanmarket.yaml)
# eksctl create cluster -f ~/eks-cleanmarket.yaml

# 3. Despliegue de Manifiestos Kubernetes
kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/configmap.yaml
kubectl apply -f k8s/secret.yaml
kubectl apply -f k8s/get-products-deployment.yaml
kubectl apply -f k8s/create-product-deployment.yaml
kubectl apply -f k8s/update-product-deployment.yaml
kubectl apply -f k8s/delete-product-deployment.yaml
kubectl apply -f k8s/ingress.yaml

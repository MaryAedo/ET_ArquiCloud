#!/bin/bash
set +H
REGION="us-east-1"
: "${RDS_MASTER_PASSWORD:?Define RDS_MASTER_PASSWORD antes de ejecutar este script}"

SUB_PRIV_DATA_1A=$(aws ec2 describe-subnets --filters "Name=tag:Name,Values=Subred-Privada-Data-1A" --query "Subnets[0].SubnetId" --output text --region "$REGION")
SUB_PRIV_DATA_1B=$(aws ec2 describe-subnets --filters "Name=tag:Name,Values=Subred-Privada-Data-1B" --query "Subnets[0].SubnetId" --output text --region "$REGION")
SG_RDS=$(aws ec2 describe-security-groups --filters "Name=group-name,Values=cleanmarket-rds-sg" --query "SecurityGroups[0].GroupId" --output text --region "$REGION")

aws rds create-db-subnet-group \
  --db-subnet-group-name cleanmarket-db-subnet-group \
  --db-subnet-group-description "Subredes privadas Data Multi-AZ para CleanMarket" \
  --subnet-ids "$SUB_PRIV_DATA_1A" "$SUB_PRIV_DATA_1B" \
  --region "$REGION"

aws rds create-db-instance \
  --db-instance-identifier cleanmarket-db \
  --db-instance-class db.t3.small \
  --engine mysql \
  --master-username admin \
  --master-user-password "$RDS_MASTER_PASSWORD" \
  --allocated-storage 20 \
  --storage-type gp3 \
  --storage-encrypted \
  --multi-az \
  --vpc-security-group-ids "$SG_RDS" \
  --db-subnet-group-name cleanmarket-db-subnet-group \
  --no-publicly-accessible \
  --backup-retention-period 7 \
  --region "$REGION"

#!/bin/bash
set +H
REGION="us-east-1"

# 1. VPC e Internet Gateway
VPC_ID=$(aws ec2 create-vpc --cidr-block 10.0.0.0/22 --region "$REGION" --query 'Vpc.VpcId' --output text)
aws ec2 create-tags --resources "$VPC_ID" --tags Key=Name,Value=CleanMarket-VPC --region "$REGION"
aws ec2 modify-vpc-attribute --vpc-id "$VPC_ID" --enable-dns-hostnames '{"Value": true}' --region "$REGION"

IGW_ID=$(aws ec2 create-internet-gateway --region "$REGION" --query 'InternetGateway.InternetGatewayId' --output text)
aws ec2 create-tags --resources "$IGW_ID" --tags Key=Name,Value=CleanMarket-IGW --region "$REGION"
aws ec2 attach-internet-gateway --vpc-id "$VPC_ID" --internet-gateway-id "$IGW_ID" --region "$REGION"

# 2. Subredes (Públicas, Privadas App, Privadas Data)
PUB_1A=$(aws ec2 create-subnet --vpc-id "$VPC_ID" --cidr-block 10.0.0.0/24 --availability-zone us-east-1a --region "$REGION" --query 'Subnet.SubnetId' --output text)
aws ec2 create-tags --resources "$PUB_1A" --tags Key=Name,Value=Subred-Publica-1A --region "$REGION"

PUB_1B=$(aws ec2 create-subnet --vpc-id "$VPC_ID" --cidr-block 10.0.1.0/24 --availability-zone us-east-1b --region "$REGION" --query 'Subnet.SubnetId' --output text)
aws ec2 create-tags --resources "$PUB_1B" --tags Key=Name,Value=Subred-Publica-1B --region "$REGION"

APP_1A=$(aws ec2 create-subnet --vpc-id "$VPC_ID" --cidr-block 10.0.2.0/24 --availability-zone us-east-1a --region "$REGION" --query 'Subnet.SubnetId' --output text)
aws ec2 create-tags --resources "$APP_1A" --tags Key=Name,Value=Subred-Privada-App-1A --region "$REGION"

APP_1B=$(aws ec2 create-subnet --vpc-id "$VPC_ID" --cidr-block 10.0.3.0/25 --availability-zone us-east-1b --region "$REGION" --query 'Subnet.SubnetId' --output text)
aws ec2 create-tags --resources "$APP_1B" --tags Key=Name,Value=Subred-Privada-App-1B --region "$REGION"

DATA_1A=$(aws ec2 create-subnet --vpc-id "$VPC_ID" --cidr-block 10.0.3.128/26 --availability-zone us-east-1a --region "$REGION" --query 'Subnet.SubnetId' --output text)
aws ec2 create-tags --resources "$DATA_1A" --tags Key=Name,Value=Subred-Privada-Data-1A --region "$REGION"

DATA_1B=$(aws ec2 create-subnet --vpc-id "$VPC_ID" --cidr-block 10.0.3.192/26 --availability-zone us-east-1b --region "$REGION" --query 'Subnet.SubnetId' --output text)
aws ec2 create-tags --resources "$DATA_1B" --tags Key=Name,Value=Subred-Privada-Data-1B --region "$REGION"

aws ec2 modify-subnet-attribute --subnet-id "$PUB_1A" --map-public-ip-on-launch --region "$REGION"
aws ec2 modify-subnet-attribute --subnet-id "$PUB_1B" --map-public-ip-on-launch --region "$REGION"

# 3. NAT Gateways y Elastic IPs
EIP_1A=$(aws ec2 allocate-address --domain vpc --region "$REGION" --query 'AllocationId' --output text)
NAT_1A=$(aws ec2 create-nat-gateway --subnet-id "$PUB_1A" --allocation-id "$EIP_1A" --region "$REGION" --query 'NatGateway.NatGatewayId' --output text)
aws ec2 create-tags --resources "$NAT_1A" --tags Key=Name,Value=CleanMarket-NAT-1A --region "$REGION"

EIP_1B=$(aws ec2 allocate-address --domain vpc --region "$REGION" --query 'AllocationId' --output text)
NAT_1B=$(aws ec2 create-nat-gateway --subnet-id "$PUB_1B" --allocation-id "$EIP_1B" --region "$REGION" --query 'NatGateway.NatGatewayId' --output text)
aws ec2 create-tags --resources "$NAT_1B" --tags Key=Name,Value=CleanMarket-NAT-1B --region "$REGION"

# 4. Tablas de Enrutamiento
RT_PUB=$(aws ec2 create-route-table --vpc-id "$VPC_ID" --region "$REGION" --query 'RouteTable.RouteTableId' --output text)
aws ec2 create-tags --resources "$RT_PUB" --tags Key=Name,Value=CleanMarket-Public-RT --region "$REGION"
aws ec2 create-route --route-table-id "$RT_PUB" --destination-cidr-block 0.0.0.0/0 --gateway-id "$IGW_ID" --region "$REGION"
aws ec2 associate-route-table --subnet-id "$PUB_1A" --route-table-id "$RT_PUB" --region "$REGION"
aws ec2 associate-route-table --subnet-id "$PUB_1B" --route-table-id "$RT_PUB" --region "$REGION"

RT_PRIV_1A=$(aws ec2 create-route-table --vpc-id "$VPC_ID" --region "$REGION" --query 'RouteTable.RouteTableId' --output text)
aws ec2 create-tags --resources "$RT_PRIV_1A" --tags Key=Name,Value=CleanMarket-Private-RT-1A --region "$REGION"
aws ec2 create-route --route-table-id "$RT_PRIV_1A" --destination-cidr-block 0.0.0.0/0 --nat-gateway-id "$NAT_1A" --region "$REGION"
aws ec2 associate-route-table --subnet-id "$APP_1A" --route-table-id "$RT_PRIV_1A" --region "$REGION"
aws ec2 associate-route-table --subnet-id "$DATA_1A" --route-table-id "$RT_PRIV_1A" --region "$REGION"

RT_PRIV_1B=$(aws ec2 create-route-table --vpc-id "$VPC_ID" --region "$REGION" --query 'RouteTable.RouteTableId' --output text)
aws ec2 create-tags --resources "$RT_PRIV_1B" --tags Key=Name,Value=CleanMarket-Private-RT-1B --region "$REGION"
aws ec2 create-route --route-table-id "$RT_PRIV_1B" --destination-cidr-block 0.0.0.0/0 --nat-gateway-id "$NAT_1B" --region "$REGION"
aws ec2 associate-route-table --subnet-id "$APP_1B" --route-table-id "$RT_PRIV_1B" --region "$REGION"
aws ec2 associate-route-table --subnet-id "$DATA_1B" --route-table-id "$RT_PRIV_1B" --region "$REGION"

# 5. VPC Endpoint Gateway para DynamoDB
aws ec2 create-vpc-endpoint --vpc-id "$VPC_ID" --service-name com.amazonaws.us-east-1.dynamodb --route-table-ids "$RT_PRIV_1A" "$RT_PRIV_1B" --region "$REGION"

# 6. Security Groups Encadenados
ALB_SG=$(aws ec2 create-security-group --group-name cleanmarket-alb-sg --description "ALB SG" --vpc-id "$VPC_ID" --region "$REGION" --query 'GroupId' --output text)
aws ec2 authorize-security-group-ingress --group-id "$ALB_SG" --protocol tcp --port 80 --cidr 0.0.0.0/0 --region "$REGION"

EKS_SG=$(aws ec2 create-security-group --group-name cleanmarket-eks-sg --description "EKS Nodes SG" --vpc-id "$VPC_ID" --region "$REGION" --query 'GroupId' --output text)
aws ec2 authorize-security-group-ingress --group-id "$EKS_SG" --protocol tcp --port 30000-32767 --source-group "$ALB_SG" --region "$REGION"

LAMBDA_SG=$(aws ec2 create-security-group --group-name cleanmarket-lambda-sg --description "Lambda in VPC SG" --vpc-id "$VPC_ID" --region "$REGION" --query 'GroupId' --output text)

RDS_SG=$(aws ec2 create-security-group --group-name cleanmarket-rds-sg --description "RDS MySQL SG" --vpc-id "$VPC_ID" --region "$REGION" --query 'GroupId' --output text)
aws ec2 authorize-security-group-ingress --group-id "$RDS_SG" --protocol tcp --port 3306 --source-group "$EKS_SG" --region "$REGION"
aws ec2 authorize-security-group-ingress --group-id "$RDS_SG" --protocol tcp --port 3306 --source-group "$LAMBDA_SG" --region "$REGION"

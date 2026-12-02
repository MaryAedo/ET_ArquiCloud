# Scripts de despliegue en AWS — CleanMarket

Estos scripts complementan la plataforma de comercio electrónico CleanMarket descrita en [`desarrolloappEFT/README.md`](../desarrolloappEFT/README.md) y su guía de implementación en [`desarrolloappEFT/scripts/deploy-guide.md`](../desarrolloappEFT/scripts/deploy-guide.md). Automatizan partes de la infraestructura en `us-east-1`; no reemplazan la configuración completa de la arquitectura.

## Contenido

| Archivo | Propósito |
|---|---|
| `01-network-security.sh` | Crea una VPC `10.0.0.0/22` en dos zonas de disponibilidad, seis subredes públicas/privadas, Internet Gateway, dos NAT Gateways, rutas, un VPC endpoint para DynamoDB y Security Groups para ALB, EKS, Lambda y RDS. |
| `02-rds-database.sh` | Busca las subredes de datos y el Security Group creados en el paso 1, crea un DB Subnet Group y solicita una instancia MySQL cifrada Multi-AZ llamada `cleanmarket-db`. |
| `03-ecr-eks-deploy.sh` | Inicia sesión en ECR, construye y publica las imágenes de los cuatro microservicios, y aplica los manifiestos de Kubernetes. La creación del clúster EKS está comentada: el clúster debe existir antes de aplicar los manifiestos. |
| `04-serverless-api-s3.sh` | Crea la tabla DynamoDB `carrito-cleanmarket` con TTL, crea la cola SQS, actualiza CORS de una HTTP API Gateway y configura hosting estático en S3. El ID de API está definido en el script. |
| `05-validacion-end-to-end.sh` | Inspecciona Security Groups, EKS, DynamoDB, SQS, RDS y logs de Lambda. También invoca la Lambda del carrito con registros de prueba; por lo tanto, realiza escrituras y no es una consulta de solo lectura. |

## Requisitos

- AWS CLI configurada con credenciales de una cuenta y permisos para crear y consultar los recursos indicados.
- Docker para construir y publicar imágenes; `kubectl` con acceso al clúster EKS para los pasos 3 y 5.
- El proyecto clonado y sus directorios `desarrolloappEFT/`, `desarrolloappEFT/k8s/` y `desarrolloappEFT/microserviciosEKSBackend/`.
- Lambdas, clúster EKS, API Gateway y demás componentes que los scripts no crean deben estar previamente configurados cuando corresponda.

Comprueba primero la identidad y región de AWS:

```bash
aws sts get-caller-identity
aws configure get region
```

Los scripts fijan `REGION="us-east-1"`; el segundo comando no cambia esa configuración.

## Orden y ejecución

Desde la raíz del repositorio, entra al directorio del proyecto. Los comandos de los scripts 3 y 4 usan rutas relativas al directorio actual:

```bash
cd desarrolloappEFT
bash ../scripts_cloudshell/01-network-security.sh
```

Espera a que los NAT Gateways estén disponibles antes de continuar. Luego ejecuta los pasos según los recursos que aún necesites crear:

```bash
bash ../scripts_cloudshell/02-rds-database.sh
bash ../scripts_cloudshell/03-ecr-eks-deploy.sh
bash ../scripts_cloudshell/04-serverless-api-s3.sh
bash ../scripts_cloudshell/05-validacion-end-to-end.sh
```

Antes del paso 2, proporciona la contraseña maestra de RDS en la sesión de CloudShell. No la escribas en el script ni la subas al repositorio:

```bash
read -s -p "Contraseña maestra RDS: " RDS_MASTER_PASSWORD
echo
export RDS_MASTER_PASSWORD
```

El script 4 usa el `API_ID` configurado en su archivo. Confirma que corresponde a tu HTTP API en `us-east-1` antes de ejecutarlo. El nombre del bucket se construye con el ID de la cuenta.

## Consideraciones importantes

- **Costo:** NAT Gateways, una instancia RDS Multi-AZ, EKS y otros recursos pueden generar cargos. Revisa precios y elimina los recursos cuando ya no sean necesarios.
- **Ejecución no idempotente:** varios comandos crean recursos con nombres fijos. Una segunda ejecución puede fallar porque ya existen recursos; revisa el estado antes de reintentar.
- **Alcance parcial:** el paso 2 crea la instancia RDS, pero no crea ni inicializa la base de datos de la aplicación con `init.sql`; ese paso debe realizarse por separado. El paso 3 no crea el clúster EKS. El paso 4 solo copia `S3Frontend/index.html` al bucket; si la página necesita archivos CSS o JavaScript, publícalos también para que el sitio quede completo.
- **Validación con escrituras:** el paso 5 invoca la Lambda del carrito y agrega datos de prueba en DynamoDB. Usa datos de prueba y revisa la tabla después.
- **Credenciales y manifiestos:** no guardes contraseñas reales en Git. Revisa `desarrolloappEFT/k8s/secret.yaml` antes de aplicarlo y asegúrate de que no contenga secretos reales.

Estos scripts no incluyen un procedimiento de limpieza. Antes de borrar recursos, identifica dependencias y verifica qué componentes comparte tu entorno.

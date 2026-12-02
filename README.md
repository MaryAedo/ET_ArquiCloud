# ET — Arquitectura Cloud

Repositorio de la Evaluación Final Transversal de Arquitectura Cloud. Incluye documentación de la solución CleanMarket Fintech SpA y una implementación de referencia para una plataforma de comercio electrónico híbrida en AWS.

## Arquitectura en breve

La solución combina servicios administrados y serverless:

- **Frontend:** sitio web estático servido desde Amazon S3.
- **Entrada de API:** Amazon API Gateway enruta solicitudes hacia los servicios de la aplicación.
- **Productos:** cuatro microservicios CRUD ejecutados en Amazon EKS y publicados como imágenes en Amazon ECR.
- **Carrito y órdenes:** AWS Lambda procesa el carrito en DynamoDB y desacopla el procesamiento de órdenes mediante Amazon SQS.
- **Persistencia relacional:** Amazon RDS for MySQL almacena productos y órdenes.
- **Red y operación:** VPC multi-AZ, subredes públicas y privadas, NAT Gateways, Security Groups y observabilidad con CloudWatch.

## Contenido del repositorio

| Ruta | Descripción |
|---|---|
| [`desarrolloappEFT/`](./desarrolloappEFT/) | Código de la aplicación: frontend, microservicios, Lambdas, manifiestos de Kubernetes y configuración local. |
| [`desarrolloappEFT/README.md`](./desarrolloappEFT/README.md) | Componentes y estructura de la aplicación CleanMarket. |
| [`desarrolloappEFT/scripts/deploy-guide.md`](./desarrolloappEFT/scripts/deploy-guide.md) | Guía de implementación y configuración de la arquitectura. |
| [`scripts_cloudshell/`](./scripts_cloudshell/) | Scripts Bash para aprovisionar y validar partes de la solución desde AWS CloudShell. |
| [`scripts_cloudshell/README.md`](./scripts_cloudshell/README.md) | Requisitos, orden de ejecución, alcance y advertencias de los scripts CloudShell. |
| [Arquitectura Cloud (PDF)](./CleanMarket%20Fintech%20SpA%20-%20Arquitectura%20Cloud%20H%C3%ADbrida.pdf) | Documento de arquitectura de CleanMarket. |
| [Informe técnico EFT (PDF)](./Informe%20T%C3%A9cnico%20EFT%20-%20CleanMarket%20Fintech%20SpA%20(ARY1102).pdf) | Informe técnico de la evaluación. |
| [Diagrama de arquitectura](./Diagrama%20ET%20Arqui%20Cloud.drawio.png) | Diagrama incluido en el repositorio. |

## Diagrama

![Diagrama de Arquitectura Cloud](./Diagrama%20ET%20Arqui%20Cloud.drawio.png)

## Orientación para despliegue

1. Revisa la arquitectura y la guía de implementación antes de crear recursos.
2. Consulta [`scripts_cloudshell/README.md`](./scripts_cloudshell/README.md) para conocer los requisitos y el orden sugerido de los scripts.
3. Configura AWS, Docker y `kubectl` según los componentes que vayas a desplegar.
4. Verifica los manifiestos y parámetros del entorno; no asumas que los scripts crean toda la arquitectura.

> **Aviso:** los scripts pueden crear recursos con costo en AWS y algunos escriben datos de prueba. Confirma la cuenta, región, configuración y recursos existentes antes de ejecutarlos. No guardes credenciales ni secretos reales en el repositorio.

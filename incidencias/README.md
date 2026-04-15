# Infraestructura Cloud — Proyecto Incidencias

Infraestructura como código (IaC) del proyecto de gestión de incidencias, desplegada en Microsoft Azure mediante Terraform.

Este repositorio define y despliega los recursos cloud necesarios para soportar el backend de la aplicación, así como su evolución desde un despliegue inicial en App Service con runtime Java hasta un despliegue final basado en contenedor Docker almacenado en Azure Container Registry (ACR).

## Objetivo

Provisionar una arquitectura cloud completa para una API REST desarrollada en Spring Boot, encargada de la gestión de incidencias.

La infraestructura está diseñada para ser:

- modular
- reproducible
- segura
- preparada para evolución progresiva
- orientada a despliegue automatizado mediante pipelines
- La misma pipeline de Terraform se ejecuta en distintas fases, modificando únicamente la configuración del entorno (tfvars).

## Recursos principales

### Compute

- **Azure App Service (Linux)**
  - hosting del backend
  - inicialmente configurado con runtime Java
  - preparado para evolucionar a despliegue por contenedor

- **Azure App Service Plan**

### Base de datos

- Azure SQL Server
- Azure SQL Database

Uso:

- usuarios
- incidencias
- mensajes
- eventos
- metadatos de adjuntos

### Almacenamiento

- Azure Storage Account
- Blob Container

Uso:

- adjuntos de incidencias
- evidencias técnicas
- archivos subidos por usuarios

### Seguridad

- Azure Key Vault
- RBAC sobre Key Vault
- Managed Identity

Recursos accesibles por la Web App mediante identidad administrada:

- Key Vault
- Storage
- ACR

### Contenedores

- Azure Container Registry (ACR)

### Monitorización

- Log Analytics
- Application Insights

### Red

- Virtual Network
- Subnets
- Private Endpoints
- Private DNS

### IA

- Azure OpenAI

## Arquitectura del proyecto

incidencias/
├── env/
│ └── dev/
│ ├── backend.hcl
│ └── dev.tfvars
├── scripts/
├── backend.tf
├── main.tf
├── output_file.tf
├── outputs.tf
├── provider.tf
├── variables.tf
└── README.md

## Backend remoto de Terraform

Configuración del estado remoto en:

Archivo: env/dev/backend.hcl

resource_group_name = "rg-tfstate-incidencias-dev-we"
storage_account_name = "stdevalexwe"
container_name = "tfstate"
key = "incidencias/dev/terraform.tfstate"

## Flujo de despliegue

El despliegue inicial se realiza en varias fases para evitar dependencias circulares entre la infraestructura y la imagen Docker del backend.

### Fase 1 — Infraestructura base

Se despliega:

- red
- SQL
- Storage
- Key Vault
- App Service
- ACR

👉 El App Service se ejecuta en modo Java.

### Fase 2 — Backend

- build de Spring Boot
- docker build
- docker push al ACR

### Fase 3 — Contenedor

- Terraform reaplicado
- App Service pasa a contenedor
- consumo de imagen desde ACR mediante Managed Identity

## Variables de fase (tfvars)

Archivo: env/dev/dev.tfvars

### Bootstrap

Se utiliza en el despliegue inicial, cuando el App Service todavía funciona con runtime Java.

        use_container      = false
        backend_image_name = "incidencias-backend"
        backend_image_tag  = "dev"

### Contenedor activo

Se utiliza cuando ya existe una imagen válida en ACR y el App Service pasa a ejecutarse como contenedor

        use_container      = true
        backend_image_name = "incidencias-backend"
        backend_image_tag  = "dev"

## Pipelines

Esta fase solo debe ejecutarse una vez que la imagen del backend ya ha sido publicada en el ACR.

### Infraestructura

- despliegue base con Terraform

### Backend

- build de la aplicación
- construcción de imagen Docker
- publicación en ACR

### Contenedor

- reaplicación de Terraform con `use_container = true`

## Consideraciones

Orden obligatorio de ejecución:

1. Infraestructura
2. Backend
3. Contenedor

- uso de Managed Identity
- sin credenciales hardcodeadas
- RBAC gestionado por Terraform

## Outputs

Se generan outputs como:

- URL del App Service
- login server del ACR
- Key Vault
- Storage
- OpenAI

También se genera:

- outputs.md

## Entorno

env/dev/dev.tfvars
El entorno principal actual del proyecto es dev, configurado mediante env/dev/dev.tfvars.

## Evolución

La infraestructura evoluciona de:

- App Service con runtime Java

a:

- App Service con contenedor Docker en ACR

sin necesidad de recrear la infraestructura.

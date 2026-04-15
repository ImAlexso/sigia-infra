# Bootstrap Terraform — Backend remoto

Este módulo de Terraform se encarga de crear la infraestructura necesaria para almacenar el estado remoto (`terraform.tfstate`) del proyecto.

## Recursos que crea

- Resource Group para el estado
- Storage Account (globalmente único)
- Container privado para almacenar el state

## Objetivo

Separar la creación del backend del resto de la infraestructura para:

- Evitar dependencias circulares
- Permitir el uso de backend remoto en el resto del proyecto
- Seguir buenas prácticas de Terraform

## Requisitos

- Azure CLI autenticado (`az login`)
- Suscripción configurada

## Ejecución

```bash
terraform init
terraform plan
terraform apply
# Lacdau — DevOps Final Project

## Overview

Design and deployment of a cloud-native e-commerce CMS using Kubernetes, Helm, Jenkins, Terraform, and AWS.

The project uses an existing e-commerce application as the workload for implementing and demonstrating DevOps practices.

## Application Components

- Auth Server — Spring Boot, OAuth2
- Backend API — Spring Boot
- Admin Dashboard — Vue.js, Vite, Nginx
- Database — PostgreSQL

## Deployment Environments

- Local: Kind Kubernetes cluster on Homelab.
- AWS: Amazon EKS with managed AWS infrastructure.

## Implementation Roadmap

- [x] Application preparation and Docker Compose validation
- [ ] Local Kubernetes infrastructure
- [ ] Application deployment with Helm
- [ ] Local CI/CD with Jenkins
- [ ] AWS infrastructure with Terraform
- [ ] Application deployment on AWS EKS
- [ ] AWS CI/CD integration
- [ ] Monitoring and observability (optional)
- [ ] Project documentation and demonstration

## Documentation

- [Deployment Strategy](docs/01-deployment-strategy.md)
variable "aws_region" {
  description = "AWS region of the shared load balancer"
  type        = string
  default     = "ap-southeast-1"
}

variable "project_name" {
  description = "Project name used for DNS naming"
  type        = string
  default     = "lacdau"
}

variable "owner" {
  description = "Owner prefix used for DNS naming"
  type        = string
  default     = "bdduong"
}

variable "hosted_zone_id" {
  description = "ID of the existing public Route53 hosted zone"
  type        = string
  default     = "Z097021610IM79I6EMOY"
}

variable "shared_alb_name" {
  description = "Name of the existing shared EKS load balancer"
  type        = string
  default     = "k8s-albdo2606group-4aa6ba33ce"
}

variable "aws_region" {
  description = "AWS region for infrastructure provisioning"
  type        = string
  default     = "ap-southeast-1"
}

variable "availability_zone" {
  description = "Availability zone of the Jenkins data volume"
  type        = string
  default     = "ap-southeast-1b"
}

variable "project_name" {
  description = "Project name used for resource naming"
  type        = string
  default     = "lacdau"
}

variable "owner" {
  description = "Owner of the AWS resources"
  type        = string
  default     = "bdduong"
}

variable "volume_size" {
  description = "Jenkins data volume size in GiB"
  type        = number
  default     = 20
}
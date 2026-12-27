variable "aws_region" {
  description = "AWS region for infrastructure provisioning"
  type        = string
  default     = "ap-southeast-1"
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

variable "jenkins_data_volume_id" {
  description = "ID of the existing Jenkins persistent EBS volume"
  type        = string
}

variable "ami_id" {
  description = "AMI ID for the Jenkins EC2 instance"
  type        = string
  default     = "ami-001b68c0b9253f201"
}

variable "key_pair_name" {
  description = "Existing EC2 SSH key pair name"
  type        = string
  default     = "bdduong-do2606-keypair"
}

variable "management_ssh_cidr" {
  description = "Allowed SSH CIDR for Management EC2"
  type        = string
  default     = "172.31.31.222/32"
}

variable "admin_ssh_cidr" {
  description = "Allowed SSH CIDR for administrator"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type for Jenkins"
  type        = string
  default     = "t3.medium"
}

variable "root_volume_size" {
  description = "Root EBS volume size in GiB"
  type        = number
  default     = 20
}

variable "bootstrap_git_revision" {
  description = "Git commit used for Jenkins host bootstrap"
  type        = string

  validation {
    condition = can(
      regex("^[0-9a-f]{40}$", var.bootstrap_git_revision)
    )

    error_message = "Bootstrap revision must be a full Git commit SHA."
  }
}
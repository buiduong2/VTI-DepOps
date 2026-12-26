output "infrastructure_context" {
  description = "Existing AWS infrastructure selected for Jenkins"

  value = {
    volume_id         = data.aws_ebs_volume.jenkins_data.id
    availability_zone = data.aws_ebs_volume.jenkins_data.availability_zone
    vpc_id            = data.aws_vpc.default.id
    subnet_id         = data.aws_subnet.jenkins.id
    subnet_cidr       = data.aws_subnet.jenkins.cidr_block
    ami_id            = data.aws_ami.jenkins.id
    ami_name          = data.aws_ami.jenkins.name
    key_pair_name     = data.aws_key_pair.jenkins.key_name
  }
}

output "jenkins_instance_id" {
  description = "Jenkins EC2 instance ID"
  value       = aws_instance.jenkins.id
}

output "jenkins_public_ip" {
  description = "Public IPv4 address of Jenkins EC2"
  value       = aws_instance.jenkins.public_ip
}

output "jenkins_private_ip" {
  description = "Private IPv4 address of Jenkins EC2"
  value       = aws_instance.jenkins.private_ip
}

output "jenkins_security_group_id" {
  description = "Security group ID of Jenkins EC2"
  value       = aws_security_group.jenkins.id
}

output "jenkins_instance_profile_name" {
  description = "IAM instance profile of Jenkins EC2"
  value       = aws_iam_instance_profile.jenkins.name
}
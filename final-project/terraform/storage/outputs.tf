output "volume_id" {
  description = "ID of the Jenkins persistent EBS volume"
  value       = aws_ebs_volume.jenkins_data.id
}

output "availability_zone" {
  description = "Availability zone of the Jenkins data volume"
  value       = aws_ebs_volume.jenkins_data.availability_zone
}
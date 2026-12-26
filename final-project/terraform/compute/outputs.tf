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
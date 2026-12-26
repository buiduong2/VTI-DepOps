data "aws_ebs_volume" "jenkins_data" {
  filter {
    name   = "volume-id"
    values = [var.jenkins_data_volume_id]
  }
}

data "aws_vpc" "default" {
  default = true
}

data "aws_subnet" "jenkins" {
  vpc_id            = data.aws_vpc.default.id
  availability_zone = data.aws_ebs_volume.jenkins_data.availability_zone
  default_for_az    = true
}

data "aws_ami" "jenkins" {
  owners = ["amazon"]

  filter {
    name   = "image-id"
    values = [var.ami_id]
  }
}

data "aws_key_pair" "jenkins" {
  key_name = var.key_pair_name
}

data "aws_ecr_repository" "jenkins" {
  name = "do2606/bdduong"
}
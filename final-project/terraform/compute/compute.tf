resource "aws_instance" "jenkins" {
  ami           = data.aws_ami.jenkins.id
  instance_type = var.instance_type

  subnet_id                   = data.aws_subnet.jenkins.id
  associate_public_ip_address = true
  vpc_security_group_ids      = [aws_security_group.jenkins.id]

  key_name             = data.aws_key_pair.jenkins.key_name
  iam_instance_profile = aws_iam_instance_profile.jenkins.name

  user_data = templatefile(
    "${path.module}/templates/user-data.sh.tftpl",
    {
      volume_id    = data.aws_ebs_volume.jenkins_data.id
      git_revision = var.bootstrap_git_revision
    }
  )

  user_data_replace_on_change = true

  root_block_device {
    volume_size           = var.root_volume_size
    volume_type           = "gp3"
    encrypted             = true
    delete_on_termination = true
  }

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 2
  }

  credit_specification {
    cpu_credits = "standard"
  }

  tags = {
    Name    = "${var.owner}-${var.project_name}-jenkins"
    Project = var.project_name
    Owner   = var.owner
  }

  depends_on = [
    aws_iam_role_policy.jenkins_ecr
  ]
}
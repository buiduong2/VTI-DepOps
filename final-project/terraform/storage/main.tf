resource "aws_ebs_volume" "jenkins_data" {
  availability_zone = var.availability_zone
  size              = var.volume_size
  type              = "gp3"
  encrypted         = true

  tags = {
    Name    = "${var.owner}-${var.project_name}-jenkins-data"
    Project = var.project_name
    Owner   = var.owner
    Purpose = "Jenkins persistent storage"
  }

  lifecycle {
    prevent_destroy = true
  }
}
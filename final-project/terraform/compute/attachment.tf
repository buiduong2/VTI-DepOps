resource "aws_volume_attachment" "jenkins_data" {
  device_name = "/dev/sdf"
  volume_id   = data.aws_ebs_volume.jenkins_data.id
  instance_id = aws_instance.jenkins.id
}
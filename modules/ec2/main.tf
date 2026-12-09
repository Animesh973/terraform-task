
resource "aws_instance" "ec2" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  iam_instance_profile   = var.iam_instance_profile
  subnet_id              = var.subnet_id
  vpc_security_group_ids = [var.security_group_id]

  key_name = var.key_name

  private_ip                  = var.private_ip
  associate_public_ip_address = var.associate_public_ip

  metadata_options {
    http_tokens = "required"
  }

  tags = {
    Name        = var.instance_name
    Environment = var.environment
  }
}

# Resolve the current AWS-published Windows Server 2025 AMI in us-west-2.
data "aws_ssm_parameter" "windows_west_ami" {
  name = "/aws/service/ami-windows-latest/Windows_Server-2025-English-Full-Base"
}

# Public RDP is intentional for this short-lived lab. Do not use for production.
resource "aws_security_group" "windows_west_rdp" {
  name_prefix = "windows-west-rdp-"
  description = "Windows lab Remote Desktop"
  vpc_id      = aws_vpc.team_vpc.id

  ingress {
    description = "Public RDP"
    from_port   = 3389
    to_port     = 3389
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_instance" "winserver_host" {
  ami                         = data.aws_ssm_parameter.windows_west_ami.value
  instance_type               = "t3.small"
  key_name                    = aws_key_pair.server_key.key_name
  subnet_id                   = aws_subnet.public_subnet.id
  vpc_security_group_ids      = [aws_security_group.windows_west_rdp.id]
  associate_public_ip_address = true

  tags = {
    Name = "winserver_host"
  }
}

output "windows_west_instance_id" {
  value = aws_instance.winserver_host.id
}

output "windows_west_public_ip" {
  value = aws_instance.winserver_host.public_ip
}

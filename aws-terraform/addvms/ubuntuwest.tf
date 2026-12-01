# Ubuntu 26.04 AMI for add on to OWASP setup

# Create an EC2 instance running Ubuntu 26.04 LTS
resource "aws_instance" "ubuntu_host" {
  ami = "ami-01efcd02dec460269"
  instance_type = "t3.micro"
  key_name = aws_key_pair.server_key.key_name
  network_interface {
     network_interface_id = "${aws_network_interface.internalnicthree.id}"
     device_index = 0
  }
  tags = {
    Name = "ubuntu_host"
  }
  availability_zone = "us-west-2a"
}



# Set the IP for the internal OWASP VM to be 10.13.37.203
resource "aws_network_interface" "internalnicthree" {
  subnet_id = "${aws_subnet.private_subnet.id}"
  private_ips = ["10.13.37.203"]
  security_groups = [aws_security_group.internal.id]
}

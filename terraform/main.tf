provider "aws" {
  region = var.aws_region
}

resource "aws_instance" "web" {
  ami           = var.ami_id # Ubuntu 22.04-LTS in your region
  instance_type = "t3.micro"
  key_name      = var.key_pair_name

  tags = {
    Name = "rncp-lab-web-${count.index}"
  }

  count = var.server_count
}

output "public_ips" {
  value = aws_instance.web[*].public_ip
}

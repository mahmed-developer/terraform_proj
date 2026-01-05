# Default VPC
data "aws_vpc" "default" {
  default = true
}

# Default Subnets
data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

# Amazon Linux 2023 AMI
data "aws_ami" "amazon_linux2023" {
  most_recent = true
  owners      = ["137112412989"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }
}

# Security Group
resource "aws_security_group" "tf_ec2_sg" {
  name_prefix = "tf-node-app-"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 3000
    to_port     = 3000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# EC2 Instance
resource "aws_instance" "tf_ec2_instance" {
  ami                    = data.aws_ami.amazon_linux2023.id
  instance_type          = "t3.micro"
  subnet_id              = data.aws_subnets.default.ids[0]
  vpc_security_group_ids = [aws_security_group.tf_ec2_sg.id]
  key_name               = "tf_ec2_key"

 # user_data = <<EOF
#!/bin/bash
#exec > /var/log/user-data.log 2>&1
#set -e

#dnf update -y
#dnf install -y git curl

#curl -fsSL https://rpm.nodesource.com/setup_18.x | bash -
#dnf install -y nodejs

#APP_DIR="/home/ec2-user/app"

#if [ -d "\$APP_DIR/.git" ]; then
#  echo "Repo already exists"
#else
#  rm -rf /home/ec2-user/app
#  mkdir -p /home/ec2-user/app
#  chown -R ec2-user:ec2-user /home/ec2-user

#  sudo -u ec2-user git clone -b main https://github.com/verma-kunal/nodejs-mysql /home/ec2-user/app
#fi

#cd /home/ec2-user/app

#cat <<EOT > .env
#DB_HOST=
#DB_USER=
#DB_PASS=
#DB_NAME=
#TABLE_NAME=
#PORT=3000
#EOT

#sudo -u ec2-user npm install
#sudo -u ec2-user npm start &
#EOF


  user_data_replace_on_change = true

  tags = {
    Name = "NodeAppServer"
  }
}



output "ec2_public_ip" {
  value = aws_instance.tf_ec2_instance.public_ip
}

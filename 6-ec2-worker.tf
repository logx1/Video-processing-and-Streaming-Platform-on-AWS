# 1. Create a Security Group to allow HTTP and SSH traffic from Anywhere
resource "aws_security_group" "video_lab_sg" {
  name        = "video_lab_sg"
  description = "Allow HTTP and SSH inbound traffic"

  ingress {
    description = "SSH from anywhere"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTP from anywhere"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# 2. Create an Instance Profile to wrap the IAM Role from Step 1
resource "aws_iam_instance_profile" "video_lab_profile" {
  name = "iam_role_video_lab" 
  role = "iam_role_video_lab" 
}

# 3. Launch the Worker-Server (Fully Automated Worker)
resource "aws_instance" "worker_server" {
  ami                    = "ami-0332d564d76dbd8d6" # Amazon Linux 2023
  instance_type          = "t3.micro"
  
  iam_instance_profile   = aws_iam_instance_profile.video_lab_profile.name
  vpc_security_group_ids = [aws_security_group.video_lab_sg.id]

  user_data = <<-EOF
    #!/bin/bash
    cd /home/ec2-user

    # 1. Install FFmpeg
    wget https://johnvansickle.com/ffmpeg/releases/ffmpeg-release-amd64-static.tar.xz
    tar -xf ffmpeg-release-amd64-static.tar.xz
    mv ffmpeg-*-amd64-static/ffmpeg /usr/bin/ffmpeg
    mv ffmpeg-*-amd64-static/ffprobe /usr/bin/ffprobe
    rm -rf ffmpeg-release-amd64-static.tar.xz ffmpeg-*-amd64-static

    # 2. Install Python tools
    dnf install -y python3.11-pip
    python3.11 -m pip install boto3

    # 3. Copy your local worker.py file over to the server
    cat << 'PYCODE' > /home/ec2-user/worker.py
    ${file("worker.py")}
    PYCODE
    chown ec2-user:ec2-user /home/ec2-user/worker.py

    # 4. Inject variables into .bashrc so they exist if you log in manually!
    echo "export INPUT_BUCKET=${aws_s3_bucket.video_input_bucket.id}" >> /home/ec2-user/.bashrc
    echo "export OUTPUT_BUCKET=${aws_s3_bucket.video_output_bucket.id}" >> /home/ec2-user/.bashrc
    echo "export QUEUE_URL=${aws_sqs_queue.video_queue.id}" >> /home/ec2-user/.bashrc

    # 5. Automatically start worker.py in the background as ec2-user
    sudo -u ec2-user bash -c '
      export INPUT_BUCKET="${aws_s3_bucket.video_input_bucket.id}"
      export OUTPUT_BUCKET="${aws_s3_bucket.video_output_bucket.id}"
      export QUEUE_URL="${aws_sqs_queue.video_queue.id}"
      nohup python3.11 /home/ec2-user/worker.py > /home/ec2-user/worker.log 2>&1 &
    '
  EOF

  tags = {
    Name = "Worker-Server"
  }
}

# 4. Launch the Web-Server (Fully Automated Flask Server)
resource "aws_instance" "web_server" {
  ami                    = "ami-0332d564d76dbd8d6" # Amazon Linux 2023
  instance_type          = "t3.micro"
  
  iam_instance_profile   = aws_iam_instance_profile.video_lab_profile.name
  vpc_security_group_ids = [aws_security_group.video_lab_sg.id]

  user_data = <<-EOF
    #!/bin/bash
    cd /home/ec2-user

    # 1. Install dependencies
    dnf install -y python3.11-pip
    python3.11 -m pip install flask boto3

    # 2. Pull in your local server.py file and save it to the server
    cat << 'PYCODE' > /home/ec2-user/server.py
    ${file("server.py")}
    PYCODE
    chown ec2-user:ec2-user /home/ec2-user/server.py

    # 3. Automatically start server.py as root (so it can bind to port 80) in the background
    nohup python3.11 /home/ec2-user/server.py > /home/ec2-user/server.log 2>&1 &
  EOF

  tags = {
    Name = "Web-Server"
  }
}

# 5. Output the Public IPs so you can easily connect to them later
output "worker_server_public_ip" {
  value = aws_instance.worker_server.public_ip
}

output "web_server_public_ip" {
  value = aws_instance.web_server.public_ip
}
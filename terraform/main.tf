# Configure the AWS Provider
provider "aws" {
  region = var.aws_region
}

# --- Create Security Group for Monitoring Stack ---
resource "aws_security_group" "monitoring_sg" {
  name        = "monitoring-sg"
  description = "Allow inbound traffic for Prometheus and Grafana, and Node Exporter"

  # Allow SSH access from your IP
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["${var.my_ip}/32"]
  }

  # Allow Grafana access from your IP
  ingress {
    from_port   = 3000
    to_port     = 3000
    protocol    = "tcp"
    cidr_blocks = ["${var.my_ip}/32"]
  }

  # Allow Prometheus access from your IP
  ingress {
    from_port   = 9090
    to_port     = 9090
    protocol    = "tcp"
    cidr_blocks = ["${var.my_ip}/32"]
  }

  # Allow Prometheus to scrape Node Exporter
  ingress {
    from_port   = 9100
    to_port     = 9100
    protocol    = "tcp"
    cidr_blocks = [aws_instance.monitoring_server.private_ip_cidr_blocks[0]]
  }
  
  # Allow all outbound traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# --- EC2 Instance for Prometheus & Grafana ---
resource "aws_instance" "monitoring_server" {
  ami           = "ami-0c7217cd295d90956" # Ubuntu 22.04 LTS (HVM)
  instance_type = var.instance_type
  key_name      = var.key_name
  vpc_security_group_ids = [aws_security_group.monitoring_sg.id]

  # Provisioners to install Docker and run containers
  provisioner "file" {
    source      = "ec2-setup/docker-install.sh"
    destination = "/tmp/docker-install.sh"
  }
  
  provisioner "file" {
    source      = "config/prometheus.yml"
    destination = "/tmp/prometheus.yml"
  }

  provisioner "remote-exec" {
    inline = [
      "chmod +x /tmp/docker-install.sh",
      "sudo /tmp/docker-install.sh",
      "sudo mkdir -p /etc/prometheus/",
      "sudo mv /tmp/prometheus.yml /etc/prometheus/",
      # Run Prometheus container
      "sudo docker run -d --name prometheus -p 9090:9090 -v /etc/prometheus/prometheus.yml:/etc/prometheus/prometheus.yml prom/prometheus:latest --config.file=/etc/prometheus/prometheus.yml",
      # Run Grafana container with a secure password
      "sudo docker run -d --name grafana -p 3000:3000 -e 'GF_SECURITY_ADMIN_PASSWORD=your_strong_password' grafana/grafana:latest"
    ]
  }

  connection {
    type        = "ssh"
    user        = "ubuntu"
    private_key = file(var.private_key_path)
    host        = self.public_ip
    timeout     = "5m"
  }

  tags = {
    Name = "Prometheus-Grafana-Server"
  }
}

# --- EC2 Instance for Node Exporter ---
resource "aws_instance" "node_exporter_server" {
  ami           = "ami-0c7217cd295d90956" # Ubuntu 22.04 LTS (HVM)
  instance_type = var.instance_type
  key_name      = var.key_name
  vpc_security_group_ids = [aws_security_group.monitoring_sg.id]

  # Provisioners to install Docker and run Node Exporter
  provisioner "file" {
    source      = "ec2-setup/docker-install.sh"
    destination = "/tmp/docker-install.sh"
  }

  provisioner "remote-exec" {
    inline = [
      "chmod +x /tmp/docker-install.sh",
      "sudo /tmp/docker-install.sh",
      "sudo docker run -d -p 9100:9100 --name node-exporter prom/node-exporter:latest"
    ]
  }
  
  connection {
    type        = "ssh"
    user        = "ubuntu"
    private_key = file(var.private_key_path)
    host        = self.public_ip
    timeout     = "5m"
  }
  
  tags = {
    Name = "Node-Exporter-Server"
  }
}
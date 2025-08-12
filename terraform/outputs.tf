# Public IP address of the Prometheus and Grafana server
output "monitoring_server_public_ip" {
  description = "The public IP address of the Prometheus and Grafana server."
  value       = aws_instance.monitoring_server.public_ip
}

# Public IP address of the Node Exporter instance
output "node_exporter_public_ip" {
  description = "The public IP address of the Node Exporter instance."
  value       = aws_instance.node_exporter_server.public_ip
}

# URL for accessing Grafana
output "grafana_url" {
  description = "The URL to access the Grafana dashboard."
  value       = "http://${aws_instance.monitoring_server.public_ip}:3000"
}
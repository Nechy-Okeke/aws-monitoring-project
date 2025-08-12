#!/bin/bash
# Make sure to replace the IP address
PRIVATE_IP="<PRIVATE_IP_OF_NODE_EXPORTER_INSTANCE>"

# Run Prometheus container
docker run -d \
  --name prometheus \
  -p 9090:9090 \
  -v /etc/prometheus/prometheus.yml:/etc/prometheus/prometheus.yml \
  prom/prometheus:latest \
  --config.file=/etc/prometheus/prometheus.yml

# Run Grafana container
docker run -d \
  --name grafana \
  -p 3000:3000 \
  grafana/grafana:latest
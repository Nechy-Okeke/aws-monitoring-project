# AWS Monitoring Project with Prometheus and Grafana

This repository contains the necessary configuration files and installation scripts to set up a cost-effective, self-hosted monitoring solution on AWS using Prometheus and Grafana.

---

## 🚀 Project Overview

This project provides a complete monitoring stack for AWS EC2 instances. It leverages the following open-source tools:
* **Prometheus:** A powerful open-source monitoring and alerting toolkit. It collects and stores metrics as time-series data.
* **Grafana:** An open-source platform for data visualization and analytics. It allows you to create dashboards and alerts based on the metrics collected by Prometheus.
* **Node Exporter:** A Prometheus exporter that exposes hardware and OS metrics from EC2 instances.

This "Infrastructure as Code" approach allows you to manage your monitoring setup in a repeatable and version-controlled way.

---

## 🛠️ Prerequisites

Before you begin, ensure you have the following:
* An **AWS account** with permissions to launch EC2 instances and create security groups.
* **AWS CLI** configured on your local machine.
* **Git** installed on your local machine and on the EC2 instances.
* **VS Code** with the **Remote - SSH** extension installed.
* A **GitHub repository** where you have pushed all the project files.

---

## ⚙️ Project Structure

The repository is organized as follows:

* `ec2-setup/`: Contains shell scripts for automating the installation of Prometheus, Grafana, and the Node Exporter on Ubuntu EC2 instances.
* `config/`: Stores the configuration files for the monitoring stack, such as `prometheus.yml`.

---

## 🚀 Getting Started

Follow these steps to deploy the monitoring stack on your AWS EC2 instances.

### 1. Launch EC2 Instances and Configure Security Groups

1.  Launch at least two **Ubuntu t2.micro EC2 instances** from the AWS console.
    * One for the **Prometheus & Grafana Server**.
    * One for the **Node Exporter** (the server to be monitored).
2.  Configure a **security group** for your **Prometheus & Grafana Server** to allow inbound traffic on:
    * **Port 22** (SSH) from your IP.
    * **Port 3000** (Grafana) from your IP.
    * **Port 9090** (Prometheus) from your IP.
3.  Configure a separate **security group** for your **Node Exporter instance** to allow:
    * **Port 22** (SSH) from your IP.
    * **Port 9100** (Node Exporter) from the **private IP** of your Prometheus & Grafana instance.

### 2. Clone the Repository and Deploy

1.  SSH into both of your EC2 instances using VS Code's Remote - SSH extension or your preferred terminal.
2.  On each instance, install Git and clone this repository:
    ```bash
    sudo apt-get update
    sudo apt-get install git -y
    git clone [https://github.com/Nechy-Okeke/aws-monitoring-project.git](https://github.com/Nechy-Okeke/aws-monitoring-project.git)
    ```
3.  On the **Prometheus & Grafana instance**, run the installation scripts:
    ```bash
    cd aws-monitoring-project/ec2-setup/
    sudo bash prometheus-install.sh
    sudo bash grafana-install.sh
    ```
4.  On the **Node Exporter instance**, run its installation script:
    ```bash
    cd aws-monitoring-project/ec2-setup/
    sudo bash node-exporter-install.sh
    ```

### 3. Configure Prometheus

1.  On the **Prometheus & Grafana instance**, open the `config/prometheus.yml` file from your cloned repository.
2.  Replace `<PRIVATE_IP_OF_NODE_EXPORTER_INSTANCE>` with the actual private IP address of your Node Exporter EC2 instance.
3.  Copy the updated file to the Prometheus configuration directory and restart the service:
    ```bash
    sudo cp ../config/prometheus.yml /etc/prometheus/
    sudo systemctl restart prometheus
    ```

### 4. Access Grafana and Create Dashboards

1.  In your web browser, navigate to `http://<prometheus-grafana-public-ip>:3000`.
2.  Log in with the default credentials (`admin`/`admin`) and change the password.
3.  Add Prometheus as a data source with the URL `http://localhost:9090`.
4.  Import a pre-built Node Exporter dashboard from the Grafana library to visualize your metrics.

---

## 🤝 Contribution

Feel free to open an issue or submit a pull request if you have any suggestions or improvements.
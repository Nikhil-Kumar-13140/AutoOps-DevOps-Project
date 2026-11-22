# AutoOps – Automated Infrastructure Provisioning, Configuration Management, Monitoring and Self-Healing System

## 1. Project Overview

AutoOps is an infrastructure automation and monitoring project designed to simplify server provisioning, configuration management, service monitoring, and automatic failure recovery.

The project integrates Terraform, Docker, Ansible, Puppet, Nagios Core, and Nginx into a unified DevOps workflow.

It demonstrates how infrastructure can be provisioned automatically, services can be configured consistently, system health can be monitored continuously, and failures can trigger automated recovery actions.

## 2. Objectives

- Automate infrastructure provisioning using Terraform.
- Deploy containerized services using Docker.
- Automate server configuration using Ansible.
- Maintain desired configurations using Puppet.
- Monitor service availability using Nagios Core.
- Implement automatic recovery using Nagios event handlers.
- Demonstrate infrastructure automation and self-healing in a Linux environment.

## 3. Technology Stack

| Technology | Purpose |
|---|---|
| Ubuntu 22.04.5 LTS | Operating system |
| Terraform 1.17.2 | Infrastructure provisioning |
| Docker 29.1.3 | Container management |
| Nginx | Web server |
| Ansible Core 2.21.6 | Configuration automation |
| Puppet 5.5.22 | Configuration management |
| Nagios Core 4.4.6 | Infrastructure monitoring |
| Apache2 | Nagios web interface |
| Bash | Automation and recovery scripts |
| Git | Version control |

## 4. System Architecture

AutoOps is implemented as a **single-node DevOps lab** running on Ubuntu 22.04.5 LTS inside VirtualBox.

The system integrates infrastructure provisioning, configuration management, monitoring, and automated recovery.

### Architecture Diagram

```mermaid
flowchart TD
    A[Ubuntu Virtual Machine] --> B[Terraform]
    B --> C[Docker Nginx Container :8080]

    A --> D[Ansible]
    D --> E[Host Nginx :80]

    A --> F[Puppet]
    F --> G[Managed Configuration Files]

    H[Nagios Core] --> C
    H --> E

    E --> I{HTTP Check}
    I -->|CRITICAL| J[Nagios Event Handler]
    J --> K[Restricted Sudo Permission]
    K --> L[Restart Nginx using systemd]
    L --> E
    E -->|HTTP 200 OK| H

    M[Apache Web Interface :8081] --> H
```

### Component Responsibilities

1. **Terraform:** Provisions the Docker Nginx container.
2. **Docker:** Runs the containerized Nginx service on port 8080.
3. **Ansible:** Installs and configures host Nginx on port 80.
4. **Puppet:** Maintains desired configuration files and corrects configuration drift.
5. **Nagios Core:** Monitors both Nginx HTTP endpoints.
6. **Bash and systemd:** Execute automatic Nginx recovery through a restricted Nagios event handler.
7. **Apache:** Provides browser access to the Nagios monitoring interface.

## 5. Project Structure

```text
AutoOps/
├── terraform/
│   ├── main.tf
│   └── .terraform.lock.hcl
├── ansible/
│   ├── ansible.cfg
│   ├── inventory.ini
│   └── nginx_setup.yml
├── puppet/
│   └── site.pp
├── nagios/
├── scripts/
├── docs/
├── .gitignore
└── README.md
```

## 6. Component Implementation

### 6.1 Terraform – Infrastructure Provisioning

Terraform provisions the Docker Nginx container using the Docker provider.

- Pulls the Nginx Docker image.
- Creates a Docker container named `autoops-nginx`.
- Maps container port 80 to host port 8080.
- Configures the container restart policy.

Verification:

```bash
docker ps
curl -I http://localhost:8080
```

Expected result: HTTP 200 OK.

### 6.2 Ansible – Configuration Automation

Ansible automates the installation and configuration of host Nginx.

The playbook performs the following tasks:

- Updates the package cache.
- Installs Nginx.
- Starts the Nginx service.
- Enables Nginx at system startup.

Verification:

```bash
ansible webservers -m ping
systemctl is-active nginx
curl -I http://localhost
```

### 6.3 Puppet – Configuration Management

Puppet uses a declarative manifest to maintain the desired state of configuration files.

The project uses standalone Puppet execution through `puppet apply`.

It manages:

- `/opt/autoops/`
- `/opt/autoops/managed-by-puppet.txt`

Puppet ensures that the directory and file exist with the required ownership, permissions, and content.

Verification:

```bash
sudo puppet parser validate ~/AutoOps/puppet/site.pp
sudo puppet apply ~/AutoOps/puppet/site.pp
```

The project also demonstrates configuration drift correction by modifying a managed file and applying the manifest again.

### 6.4 Nagios – Infrastructure Monitoring

Nagios Core monitors the availability of two Nginx services:

| Service | Endpoint |
|---|---|
| Host Nginx HTTP | localhost:80 |
| Docker Nginx HTTP | localhost:8080 |

The Nagios web interface is available at:

`http://localhost:18081/nagios4/`

Apache runs on port 8081 inside the VM, forwarded to port 18081 on the Windows host.

Nagios uses the `check_http` plugin to verify service availability and HTTP responses.

### 6.5 Self-Healing – Automatic Recovery

AutoOps implements an automatic recovery mechanism using Nagios event handlers.

The recovery workflow:

1. Host Nginx is stopped to simulate a failure.
2. Nagios detects the HTTP connection failure.
3. The service enters a CRITICAL state.
4. Nagios executes the `autoops-restart-nginx` event handler.
5. The recovery script invokes systemd to restart Nginx.
6. Nagios detects that the service has recovered and reports HTTP 200 OK.

Recovery script:

```bash
#!/bin/bash
/usr/bin/systemctl restart nginx
```

Script location:

`/usr/local/bin/autoops-restart-nginx.sh`

Restricted sudo permissions allow the Nagios user to execute only this recovery script.

## 7. Testing and Results

The following implementation tests were completed:

| Test | Result |
|---|---|
| Terraform configuration validation | Passed |
| Docker Nginx deployment | Passed |
| Docker Nginx HTTP check | Passed |
| Ansible connectivity | Passed |
| Ansible Nginx configuration | Passed |
| Puppet manifest validation | Passed |
| Puppet idempotency | Passed |
| Puppet configuration drift correction | Passed |
| Nagios configuration validation | Passed |
| Host Nginx monitoring | Passed |
| Docker Nginx monitoring | Passed |
| Failure detection | Passed |
| Automatic recovery handler execution | Passed |
| Nginx recovery verification | Passed |

### Self-Healing Test Evidence

During testing, host Nginx was deliberately stopped to simulate a service failure.

Nagios recorded the following events:

**1. Failure Detection**

```text
SERVICE ALERT: autoops-control;Host Nginx HTTP;CRITICAL;SOFT;1;
connect to address 127.0.0.1 and port 80: Connection refused
```

**2. Event Handler Execution**

```text
SERVICE EVENT HANDLER: autoops-control;Host Nginx HTTP;CRITICAL;SOFT;1;autoops-restart-nginx
```

**3. Successful Recovery**

```text
SERVICE ALERT: autoops-control;Host Nginx HTTP;OK;SOFT;2;
HTTP OK: HTTP/1.1 200 OK
```

These events demonstrate that Nagios detected the failure, invoked the recovery script, and subsequently detected successful HTTP service recovery.

**Recovery sequence:**

`CRITICAL → Event Handler → systemctl restart nginx → HTTP 200 OK`

## 8. Limitations

- The project is implemented in a single Ubuntu virtual machine.
- Puppet uses standalone execution rather than a centralized Puppet Server.
- The project demonstrates recovery of host Nginx, not every possible infrastructure failure.
- The environment is intended for academic demonstration and testing, not production deployment.

## 9. Future Enhancements

- Add multiple monitored virtual machines.
- Implement centralized Puppet Server architecture.
- Integrate Prometheus and Grafana for advanced metrics visualization.
- Add email or messaging notifications.
- Extend recovery handlers to additional services.
- Implement CI/CD pipelines using Jenkins or GitHub Actions.
- Introduce centralized logging and alert management.

## 10. Conclusion

AutoOps demonstrates the practical integration of Infrastructure as Code, configuration management, containerization, monitoring, and automated recovery.

By combining Terraform, Docker, Ansible, Puppet, Nagios, and Bash scripting, the project provides a working demonstration of an automated infrastructure management workflow.

The successful failure simulation and automatic Nginx recovery demonstrate how monitoring and automation can improve service availability and reduce manual intervention.

## 11. Running the Project

The following commands demonstrate how to execute the main AutoOps components on the Ubuntu virtual machine.

### Prerequisites

- Ubuntu 22.04.5 LTS
- Terraform
- Docker
- Ansible
- Puppet
- Nagios Core
- Nginx

### Step 1: Provision Docker Infrastructure

```bash
cd ~/AutoOps/terraform
terraform init
terraform validate
terraform plan
terraform apply
```

Verify the container:

```bash
docker ps
curl -I http://localhost:8080
```

### Step 2: Configure Host Nginx Using Ansible

```bash
source ~/AutoOps/ansible-venv/bin/activate
cd ~/AutoOps/ansible
ansible-playbook -i inventory.ini nginx_setup.yml --ask-become-pass
```

Verify:

```bash
systemctl is-active nginx
curl -I http://localhost
```

### Step 3: Apply Puppet Configuration

```bash
sudo puppet parser validate ~/AutoOps/puppet/site.pp
sudo puppet apply ~/AutoOps/puppet/site.pp
```

Verify:

```bash
cat /opt/autoops/managed-by-puppet.txt
```

### Step 4: Verify Nagios Monitoring

Check the Nagios service:

```bash
sudo systemctl status nagios4
```

Open the monitoring interface in your browser:

`http://localhost:18081/nagios4/`

### Step 5: Test Automatic Recovery

Simulate a host Nginx failure:

```bash
sudo systemctl stop nginx
```

Check the service:

```bash
systemctl is-active nginx
```

Nagios detects the failure and invokes its configured event handler to restart Nginx.

Verify recovery:

```bash
systemctl is-active nginx
curl -I http://localhost
```

Expected HTTP response: `200 OK`.

**Note:** Nagios performs checks according to its configured monitoring intervals. Recovery is not necessarily instantaneous.

## 12. Official Documentation

## 13. Project Screenshots

### 13.1 Nagios Monitoring Dashboard
![Nagios Dashboard](docs/screenshots/01-nagios-dashboard.png)

### 13.2 Nginx Service Monitoring
![Nginx Services](docs/screenshots/02-autoops-nginx-services.png)

### 13.3 Terraform and Docker Deployment
![Terraform Docker Deployment](docs/screenshots/03-terraform-docker-deployment.png)

### 13.4 Puppet Configuration Management
![Puppet Configuration](docs/screenshots/04-puppet-configuration-management.png)

### 13.5 Nagios Self-Healing Demonstration
![Nagios Self Healing](docs/screenshots/05-nagios-self-healing.png)

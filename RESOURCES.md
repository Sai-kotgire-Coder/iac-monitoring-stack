# Resources & References

> Comprehensive collection of resources, documentation, and references for Infrastructure as Code monitoring and observability stack.

## 📚 Official Documentation

### Infrastructure as Code
- **Terraform Documentation**: https://www.terraform.io/docs/
- **Terraform AWS Provider**: https://registry.terraform.io/providers/hashicorp/aws/latest/docs
- **Terraform Registry**: https://registry.terraform.io/
- **Terraform Cloud**: https://www.terraform.io/cloud/docs

### Monitoring & Observability
- **Prometheus Documentation**: https://prometheus.io/docs/introduction/overview/
- **Prometheus Configuration**: https://prometheus.io/docs/prometheus/latest/configuration/configuration/
- **Prometheus Query Language (PromQL)**: https://prometheus.io/docs/prometheus/latest/querying/basics/
- **Grafana Documentation**: https://grafana.com/docs/grafana/latest/
- **AlertManager Documentation**: https://prometheus.io/docs/alerting/alertmanager/overview/

### AWS Services
- **AWS EC2 Documentation**: https://docs.aws.amazon.com/ec2/
- **AWS VPC Documentation**: https://docs.aws.amazon.com/vpc/
- **AWS Security Groups**: https://docs.aws.amazon.com/vpc/latest/userguide/VPC_SecurityGroups.html
- **AWS IAM**: https://docs.aws.amazon.com/iam/
- **AWS CloudWatch**: https://docs.aws.amazon.com/cloudwatch/
- **AWS SNS**: https://docs.aws.amazon.com/sns/

### Linux & System Administration
- **Linux Foundation Learning**: https://www.linuxfoundation.org/
- **systemd Documentation**: https://www.freedesktop.org/software/systemd/man/
- **Linux Networking**: https://www.linux.com/topic/networking/
- **Linux Security**: https://www.linux.com/topic/security/

## 🛠️ Tools & Technologies

### Infrastructure Management
```
Infrastructure as Code:
  - Terraform (1.0+)
  - Ansible (2.9+)
  - CloudFormation
  - CDK (AWS Cloud Development Kit)
  - Pulumi

Version Control:
  - Git
  - GitHub
  - GitLab
  - Bitbucket

State Management:
  - Terraform Cloud
  - Terraform Enterprise
  - S3 + DynamoDB (state locking)
  - Consul
```

### Monitoring & Metrics
```
Monitoring Stack:
  - Prometheus (2.0+)
  - Grafana (7.0+)
  - AlertManager

Time Series Databases:
  - Prometheus (built-in)
  - VictoriaMetrics
  - InfluxDB
  - TimescaleDB

Visualization:
  - Grafana
  - Kibana
  - Splunk

Alerting:
  - AlertManager
  - PagerDuty
  - Opsgenie
  - Big Panda
```

### Data Collection & Processing
```
Metrics Collection:
  - Prometheus Scraper
  - Telegraf
  - Collectd
  - StatsD

Exporters:
  - Node Exporter (Linux/Unix metrics)
  - MySQL Exporter
  - PostgreSQL Exporter
  - Redis Exporter
  - Custom exporters

Data Processing:
  - Prometheus Recording Rules
  - PromQL Queries
  - Alert Rules
```

### Logging & Tracing
```
Logging:
  - ELK Stack (Elasticsearch, Logstash, Kibana)
  - Splunk
  - Loki
  - Graylog
  - CloudWatch Logs

Tracing:
  - Jaeger
  - Zipkin
  - AWS X-Ray
  - Tempo

Log Shipping:
  - Fluentd
  - Logstash
  - Filebeat
```

### Download Links
- **Terraform**: https://www.terraform.io/downloads.html
- **Ansible**: https://www.ansible.com/
- **Prometheus**: https://prometheus.io/download/
- **Grafana**: https://grafana.com/grafana/download
- **AlertManager**: https://github.com/prometheus/alertmanager/releases
- **Node Exporter**: https://github.com/prometheus/node_exporter/releases
- **AWS CLI**: https://aws.amazon.com/cli/

## 📖 Learning Resources

### Terraform Learning
- **Terraform by HashiCorp**: https://learn.hashicorp.com/terraform
- **Terraform Registry**: https://registry.terraform.io/
- **Terraform AWS Guide**: https://registry.terraform.io/providers/hashicorp/aws/latest/docs
- **Infrastructure Automation**: https://www.terraform.io/intro/index.html
- **Udemy Terraform Courses**: https://www.udemy.com/courses/search/?q=terraform

### Prometheus Learning
- **Prometheus Official Training**: https://prometheus.io/docs/
- **Prometheus Query Language**: https://prometheus.io/docs/prometheus/latest/querying/
- **Recording Rules**: https://prometheus.io/docs/prometheus/latest/configuration/recording_rules/
- **Alert Rules**: https://prometheus.io/docs/prometheus/latest/configuration/alerting_rules/
- **Linux Academy Prometheus**: https://linuxacademy.com/

### Grafana Learning
- **Grafana Academy**: https://grafana.com/courses/
- **Grafana Dashboarding**: https://grafana.com/docs/grafana/latest/dashboards/
- **Grafana Alerting**: https://grafana.com/docs/grafana/latest/alerting/
- **Dashboard Plugins**: https://grafana.com/grafana/plugins/

### AWS Learning
- **AWS Training**: https://aws.amazon.com/training/
- **AWS Skill Builder**: https://skillbuilder.aws/
- **A Cloud Guru**: https://acloudguru.com/
- **Linux Academy**: https://linuxacademy.com/
- **Udemy AWS Courses**: https://www.udemy.com/courses/search/?q=aws

### Observability Concepts
- **Observability Engineering** (O'Reilly): https://www.oreilly.com/library/view/observability-engineering/9781492076438/
- **The Three Pillars of Observability**: https://www.splunk.com/en_us/blog/learn/the-three-pillars-of-observability.html
- **Monitoring Modern Infrastructure**: https://www.digitalocean.com/community/tutorials/an-introduction-to-metrics-monitoring-and-alerting
- **Prometheus Best Practices**: https://prometheus.io/docs/practices/

## 🎓 Certifications

### Recommended Certifications
```
Cloud Certifications:
  - AWS Certified Solutions Architect - Associate
  - AWS Certified Solutions Architect - Professional
  - AWS Certified Database Specialty
  - AWS Certified DevOps Engineer - Professional

Infrastructure & DevOps:
  - HashiCorp Certified: Terraform Associate
  - HashiCorp Certified: Terraform Professional
  - Certified Kubernetes Administrator (CKA)
  - Linux Foundation Certified Engineer (LFCE)

Observability:
  - Grafana Operator Certification
  - Prometheus Training
```

## 🔗 Community & Support

### Online Communities
- **Terraform Community**: https://discuss.hashicorp.com/c/terraform/
- **Prometheus Community**: https://prometheus.io/community/
- **Grafana Community**: https://community.grafana.com/
- **AWS Forums**: https://forums.aws.amazon.com/
- **Stack Overflow Tags**:
  - terraform: https://stackoverflow.com/questions/tagged/terraform
  - prometheus: https://stackoverflow.com/questions/tagged/prometheus
  - grafana: https://stackoverflow.com/questions/tagged/grafana
  - aws: https://stackoverflow.com/questions/tagged/amazon-aws

### GitHub Repositories
```
Important Repos:
  - hashicorp/terraform: https://github.com/hashicorp/terraform
  - prometheus/prometheus: https://github.com/prometheus/prometheus
  - grafana/grafana: https://github.com/grafana/grafana
  - prometheus/alertmanager: https://github.com/prometheus/alertmanager
  - prometheus/node_exporter: https://github.com/prometheus/node_exporter
  - aws-samples: https://github.com/aws-samples
```

### Blogs & Articles
- **HashiCorp Blog**: https://www.hashicorp.com/blog
- **Terraform Blog**: https://www.hashicorp.com/blog/tag/terraform
- **Prometheus Blog**: https://prometheus.io/blog/
- **Grafana Blog**: https://grafana.com/blog/
- **AWS Blog**: https://aws.amazon.com/blogs/
- **The New Stack**: https://thenewstack.io/
- **DevOps Digest**: https://medium.com/devops-digest

## 📊 Architecture & Design Patterns

### IaC Best Practices
- **Infrastructure as Code**: https://www.terraform.io/intro
- **GitOps**: https://www.gitops.tech/
- **Infrastructure Organization**: https://www.terraform.io/docs/cloud/state/organization-design
- **Modular Infrastructure**: https://www.terraform.io/docs/modules

### Terraform Patterns
- **Module Registry**: https://registry.terraform.io/modules
- **Testing Infrastructure Code**: https://learn.hashicorp.com/tutorials/terraform/testing
- **Workspace Strategy**: https://www.terraform.io/docs/cloud/workspaces/
- **State Management**: https://www.terraform.io/docs/cloud/state/

### Monitoring Architecture
- **Observability Stack**: https://prometheus.io/docs/introduction/overview/
- **Metric Collection Strategies**: https://prometheus.io/docs/practices/instrumentation/
- **Alerting Strategy**: https://prometheus.io/docs/alerting/overview/
- **Dashboard Design**: https://grafana.com/docs/grafana/latest/dashboards/

### HA & Disaster Recovery
- **Prometheus High Availability**: https://prometheus.io/docs/prometheus/latest/storage/#remote-storage-integrations
- **AlertManager High Availability**: https://prometheus.io/docs/alerting/alertmanager-cluster/
- **Backup Strategies**: https://www.terraform.io/docs/cloud/state/backup

## 🔒 Security Best Practices

### Infrastructure Security
- **AWS Security Best Practices**: https://aws.amazon.com/architecture/security-identity-compliance/
- **Security Groups**: https://docs.aws.amazon.com/vpc/latest/userguide/VPC_SecurityGroups.html
- **IAM Best Practices**: https://docs.aws.amazon.com/IAM/latest/UserGuide/best-practices.html
- **VPC Design**: https://docs.aws.amazon.com/vpc/latest/userguide/VPC_Subnets.html

### Terraform Security
- **Terraform State Security**: https://www.terraform.io/docs/cloud/state/
- **Secret Management**: https://www.vaultproject.io/
- **RBAC**: https://www.terraform.io/docs/cloud/users-teams-organizations/permissions/
- **Sentinel Policies**: https://www.terraform.io/cloud/sentinel/

### Monitoring Security
- **Prometheus Security**: https://prometheus.io/docs/operating/security/
- **Grafana Security**: https://grafana.com/docs/grafana/latest/security/
- **AlertManager Security**: https://prometheus.io/docs/alerting/alerting-rule-configuration/
- **OWASP**: https://owasp.org/

## 📈 Performance & Scalability

### Prometheus Optimization
- **Prometheus Tuning**: https://prometheus.io/docs/prometheus/latest/tuning/
- **Performance Scaling**: https://prometheus.io/docs/prometheus/latest/storage/
- **Remote Storage**: https://prometheus.io/docs/prometheus/latest/storage/#remote-storage-integrations
- **Prometheus Operator**: https://prometheus-operator.dev/

### Grafana Optimization
- **Grafana Dashboards**: https://grafana.com/docs/grafana/latest/dashboards/
- **Query Optimization**: https://grafana.com/docs/grafana/latest/panels/query-options/
- **Plugin Architecture**: https://grafana.com/grafana/plugins/

### AWS Optimization
- **EC2 Cost Optimization**: https://aws.amazon.com/ec2/cost-optimization/
- **Reserved Instances**: https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/ec2-reserved-instances.html
- **Spot Instances**: https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/using-spot-instances.html

## 🆘 Troubleshooting & Debugging

### Debugging Tools
- **Prometheus Debugging**: https://prometheus.io/docs/prometheus/latest/querying/api/
- **Grafana Debugging**: https://grafana.com/docs/grafana/latest/troubleshooting/
- **AWS CloudWatch**: https://docs.aws.amazon.com/AmazonCloudWatch/latest/monitoring/CloudWatch-Troubleshooting.html
- **Terraform Debug**: https://www.terraform.io/docs/cli/debug

### Common Issues & Solutions
```bash
# Prometheus issues
curl http://localhost:9090/-/healthy
curl http://localhost:9090/api/v1/targets

# Grafana issues
curl http://localhost:3000/api/health
curl http://localhost:3000/api/datasources

# Exporters
curl http://localhost:9100/metrics  # Node Exporter

# AWS CLI
aws health describe-events
aws logs describe-log-groups
```

### Logging & Monitoring
```bash
# Check service status
systemctl status prometheus
systemctl status grafana-server
systemctl status alertmanager

# View logs
journalctl -u prometheus -f
journalctl -u grafana-server -f
journalctl -u alertmanager -f

# Network debugging
netstat -tulpn | grep LISTEN
ss -tulpn | grep LISTEN
tcpdump -i any -n 'port 9090'
```

## 📚 Advanced Topics

### Kubernetes Monitoring
- **Prometheus Operator**: https://prometheus-operator.dev/
- **kube-metrics**: https://github.com/prometheus-community/kube-state-metrics
- **Kubernetes Monitoring**: https://kubernetes.io/docs/tasks/debug-application-cluster/resource-metrics-pipeline/

### Advanced Observability
- **OpenTelemetry**: https://opentelemetry.io/
- **Distributed Tracing**: https://opentelemetry.io/docs/concepts/observability-primer/#distributed-traces
- **Metrics Standards**: https://prometheus.io/docs/instrumenting/writing_exporters/
- **Custom Metrics**: https://prometheus.io/docs/practices/instrumentation/

### Multi-Cloud & Hybrid
- **Terraform Multi-Cloud**: https://www.terraform.io/cloud/
- **HashiCorp Cloud**: https://cloud.hashicorp.com/
- **Azure Monitoring**: https://docs.microsoft.com/en-us/azure/azure-monitor/
- **GCP Monitoring**: https://cloud.google.com/monitoring/docs

## 💼 Industry Standards

### Standards & Metrics
- **OpenMetrics**: https://openmetrics.io/
- **Prometheus Formats**: https://prometheus.io/docs/instrumenting/exposition_formats/
- **CloudFormation**: https://docs.aws.amazon.com/AWSCloudFormation/
- **AWS Well-Architected Framework**: https://aws.amazon.com/architecture/well-architected/

### Compliance & Regulations
- **GDPR**: https://gdpr-info.eu/
- **HIPAA**: https://www.hhs.gov/hipaa/
- **PCI DSS**: https://www.pcisecuritystandards.org/
- **SOC 2**: https://www.aicpa.org/interestareas/informationmanagement/
- **ISO 27001**: https://www.iso.org/isoiec-27001-information-security-management.html

## 🎯 Deployment & Operations Checklists

### Pre-Deployment Checklist
- [ ] Infrastructure code reviewed
- [ ] Variables configured
- [ ] Terraform plan reviewed
- [ ] State storage configured
- [ ] IAM roles defined
- [ ] Security groups configured
- [ ] Monitoring dashboards created
- [ ] Alert rules tested
- [ ] Backup procedure documented
- [ ] Rollback plan documented

### Post-Deployment Checklist
- [ ] All resources created successfully
- [ ] Monitoring metrics flowing
- [ ] Dashboards showing data
- [ ] Alerts configured and tested
- [ ] Logs aggregating correctly
- [ ] Access controls verified
- [ ] Security groups validated
- [ ] Performance baseline established
- [ ] Documentation updated

## 📊 Metrics & SLOs

### Key Metrics to Monitor
```
Infrastructure:
  - CPU utilization
  - Memory usage
  - Disk space
  - Network I/O
  - Connection counts

Application:
  - Request rate
  - Response latency
  - Error rate
  - Success rate
  - Throughput

Business:
  - User activity
  - Revenue metrics
  - Customer retention
  - Performance impact
```

### SLI/SLO Definition
- **Google SRE Book**: https://sre.google/books/
- **SLO Basics**: https://cloud.google.com/architecture/defining-SLIs-SLOs-SLEs
- **Reliability Targets**: https://sre.google/sre-book/measuring-and-managing-reliability/

## 📞 Support & Resources

### Getting Help
```
For Terraform Issues:
  - HashiCorp Support: https://www.hashicorp.com/support
  - Terraform GitHub Issues: https://github.com/hashicorp/terraform/issues
  - Terraform Community: https://discuss.hashicorp.com/c/terraform/

For Prometheus Issues:
  - Prometheus GitHub: https://github.com/prometheus/prometheus/issues
  - Prometheus Community: https://prometheus.io/community/

For Grafana Issues:
  - Grafana Support: https://grafana.com/support/
  - Grafana Community: https://community.grafana.com/

For AWS Issues:
  - AWS Support: https://console.aws.amazon.com/support/
  - AWS Forums: https://forums.aws.amazon.com/
```

## 📋 Template & Module Registry

### Terraform Modules
- **Terraform Module Registry**: https://registry.terraform.io/modules
- **AWS Modules**: https://registry.terraform.io/namespaces/terraform-aws-modules
- **Community Modules**: https://registry.terraform.io/

### Grafana Dashboards
- **Grafana Dashboard Hub**: https://grafana.com/grafana/dashboards/
- **Community Dashboards**: https://grafana.com/grafana/dashboards/?search=prometheus

### Prometheus Exporters
- **Exporter Repository**: https://prometheus.io/docs/instrumenting/exporters/
- **Community Exporters**: https://github.com/prometheus-community

---

**Last Updated**: April 2026  
**Version**: 1.0  
**Contact**: saikotgire9@gmail.com

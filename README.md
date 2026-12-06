# Secure Web App — Terraform + Docker (Option 1)

Deploys a **Flask** app behind an **Nginx** reverse proxy using Terraform's Docker provider.

- Exactly 2 containers, both managed by Terraform (`flask_app`, `nginx_proxy`)
- One user-defined `docker_network` (bridge) — `secure_web_net`
- Nginx config **bind-mounted** from `./nginx/default.conf`
- Flask is **private** (not bound to host); only Nginx exposed on `127.0.0.1:8080`
- Nginx proxies to Flask **by container name** (`flask_app`) via Docker DNS

## Deploy
```bash
terraform init
terraform fmt
terraform validate
terraform plan
terraform apply -auto-approve

# Secure Web App — Terraform + Docker CI/CD (Option 1)

Deploys a **Flask** app behind an **Nginx** reverse proxy using Terraform's Docker
provider with a GitHub Actions pipeline that automates deployment and verification.

- Exactly 2 containers, both managed by Terraform (`flask_app`, `nginx_proxy`)
- One user-defined `docker_network` (bridge) — `secure_web_net`
- Nginx config **bind-mounted** from `./nginx/default.conf`
- Flask is **private** (not bound to host); only Nginx exposed on `127.0.0.1:8080`
- Nginx proxies to Flask **by container name** (`flask_app`) via Docker DNS

## CI/CD Pipeline
Pushing to `main` automatically triggers `.github/workflows/deploy.yml`, which:
1. Checks out the repository
2. Runs `terraform init`, `validate`, `apply`
3. Verifies both containers are running (`docker ps`)
4. Confirms Flask is not exposed on the host
5. Tests `/health` and `/` through the Nginx proxy using `curl`
6. Cleans up with `terraform destroy`

## Deploy (Manual)
```bash
terraform init
terraform fmt
terraform validate
terraform plan
terraform apply -auto-approve
curl http://localhost:8080/health
terraform destroy -auto-approve

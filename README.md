# homelab-iac

Infrastructure-as-Code repository managing an internal Proxmox VE homelab running Rocky Linux 9 VMs, containerized services, Tailscale subnet routing, and Prometheus/Grafana observability. All services stay internal with zero public ingress; remote access runs exclusively over Tailscale.

## Architecture

```mermaid
flowchart LR
    Gitea["Gitea + act_runner<br/>(iac-ci.yml)"] -->|terraform plan| PVE["Proxmox VE API<br/>(bpg/proxmox)"]
    Gitea -->|state & lockfile| S3["S3-Compatible Backend<br/>(use_lockfile = true)"]
    PVE -->|clone VM 9000| Prod["rocky-prod-01<br/>4 vCPU · 10 GB RAM · iGPU"]
    PVE -->|clone VM 9000| Obs["rocky-obs-01<br/>2 vCPU · 3 GB RAM"]
    PVE -->|clone VM 9000| Lab["rocky-lab-01<br/>2 vCPU · 4 GB RAM"]
    Ansible["Ansible Playbooks"] --> Prod
    Ansible --> Obs
    Ansible --> Lab
    Tailscale["Tailscale Subnet Router<br/>192.168.0.0/24"] --- Prod
```

## Repository Layout

- **`terraform/`** — Provisions Rocky Linux 9 VMs from template `9000` using `bpg/proxmox` (`~> 0.66`) on Terraform `>= 1.10.0`, with native S3 state locking (`use_lockfile = true`), Cloud-Init user/network setup, optional `hostpci0` iGPU passthrough, and Ansible inventory templating (`inventory.tftpl`).
- **`ansible/`** — Host configuration and service bootstrapping across `rocky_servers`:
  - `baseline.yml` — Base OS setup across managed Rocky Linux 9 hosts.
  - `docker_host.yml` — Docker runtime and host preparation.
  - `tailscale.yml` — Configures IPv4/IPv6 forwarding, `firewalld` (`41641/udp` + masquerading), and Tailscale subnet routing (`192.168.0.0/24`) on `rocky-prod-01`.
- **`stacks/`** — Docker Compose definitions for self-hosted services:
  - **Core & Security:** `gitea` (rootless Gitea + `act_runner`), `npm` (Nginx Proxy Manager), `vaultwarden`
  - **Observability:** `observability` (Prometheus with 30d retention, Alertmanager with Discord notifications, Grafana, `prometheus-pve-exporter`, `snmp-exporter`)
  - **Media & Apps:** `immich`, `jellyfin` (with `/dev/dri` hardware transcoding), `navidrome`, `tunarr`, `servarr` (routed through `gluetun` WireGuard + ProtonVPN port forwarding), `homarr`, `tandoor`
- **`.gitea/workflows/iac-ci.yml`** — CI pipeline running on pushes and pull requests to `main` for Ansible syntax checks, `terraform fmt -check -recursive`, `terraform init -input=false`, and `terraform plan -input=false -no-color`.

## Node Inventory

| Node | VM ID | Sizing | Network | Role |
| :--- | :---: | :--- | :--- | :--- |
| `rocky-lab-01` | `201` | 2 vCPU, 4 GB RAM (2 GB floating), 20 GB disk | DHCP (`192.168.0.38`) | Lab & Gitea / Actions runner |
| `rocky-prod-01` | `202` | 4 vCPU, 10 GB RAM, 40 GB disk, mapped `igpu` | `192.168.0.50/24` | Application stacks & Tailscale subnet router |
| `rocky-obs-01` | `203` | 2 vCPU, 3 GB RAM, 30 GB disk | `192.168.0.51/24` | Prometheus, Alertmanager, Grafana & exporters |

## Security & Secret Hygiene

- **No plaintext secrets in Git:** Runtime credentials are injected via untracked `.env` files, Gitea Actions secrets (`AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `PROXMOX_API_TOKEN`), environment lookups (`TAILSCALE_AUTH_KEY` with `no_log: true`), and file-based webhook loading (`webhook_url_file`).
- **History scanning:** Full commit history is audited with `gitleaks git --redact -v`.
- **Internal-only surface:** Services sit on private RFC1918 addressing behind a Tailscale subnet router rather than public port forwards.

## Usage

### Terraform

```bash
cd terraform
export AWS_ACCESS_KEY_ID="<access-key>"
export AWS_SECRET_ACCESS_KEY="<secret-key>"
export TF_VAR_proxmox_api_token="user@pam!tokenid=<secret>"
export TF_VAR_ssh_public_key="\$(cat ~/.ssh/id_ed25519.pub)"

terraform init
terraform fmt -check -recursive
terraform validate
terraform plan
```

### Ansible

```bash
cd ansible
export TAILSCALE_AUTH_KEY="<ephemeral-auth-key>"

ansible-playbook baseline.yml
ansible-playbook docker_host.yml
ansible-playbook tailscale.yml
```

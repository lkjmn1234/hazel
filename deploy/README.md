# Deploying Hazel to AWS EC2 (Docker)

Hazel's web build is packaged as a small nginx Docker image
(`ghcr.io/lkjmn1234/hazel`) for both **amd64** (t3, t3a, m5…) and
**arm64** (Graviton t4g, m7g…) instances.

> Hazel is offline-first: each browser keeps its own schedule in local storage.
> The server only hosts static files, so there is no database to back up.

## 1. Build the image (automatic)

Every push to `main` runs [`.github/workflows/docker-image.yml`](../.github/workflows/docker-image.yml),
which builds the [`Dockerfile`](../Dockerfile), smoke-tests it, and pushes:

- `ghcr.io/lkjmn1234/hazel:latest`
- `ghcr.io/lkjmn1234/hazel:sha-<short-sha>`
- `ghcr.io/lkjmn1234/hazel:<version>` for `v*` git tags

**Make the package public once** (so EC2 can pull it without credentials):
GitHub → your profile → **Packages** → `hazel` → **Package settings** →
**Change visibility** → Public. To keep it private instead, see step 3.

## 2. Launch the EC2 instance

- AMI: **Amazon Linux 2023** or **Ubuntu 24.04** (x86_64 or arm64)
- Size: `t4g.nano` / `t3.micro` is plenty
- Security group inbound: **TCP 80** (HTTP) from `0.0.0.0/0`, **TCP 22** (SSH) from your IP
- Optional: paste the script below into **User data** to deploy on first boot

## 3. Deploy

SSH into the instance and run:

```bash
curl -fsSL https://raw.githubusercontent.com/lkjmn1234/hazel/main/deploy/ec2-setup.sh -o ec2-setup.sh
sudo bash ec2-setup.sh
```

For a **private** package, pass a GitHub token with `read:packages`:

```bash
sudo GHCR_USER=lkjmn1234 GHCR_TOKEN=ghp_xxx bash ec2-setup.sh
```

Open `http://<EC2-public-IP>/`. To update after a new push, re-run the script.

Prefer Compose? Copy [`docker-compose.yml`](docker-compose.yml) to the instance
and run `docker compose up -d` (requires the Compose plugin).

## 4. HTTPS (recommended)

Browsers need HTTPS for an installable PWA. Easiest options:

- **Application Load Balancer + ACM certificate** → target group on port 80,
  health check path `/healthz`.
- **CloudFront** in front of the instance with an ACM certificate.

## Build locally (optional)

```bash
docker build -t hazel .
docker run --rm -p 8080:80 hazel   # http://localhost:8080
```

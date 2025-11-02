# Scheduler

Docker Compose setup for Cronicle task scheduler with integrated ACME certificate management and CIFS network share support.

## Features

- **Cronicle Scheduler** - Distributed task scheduling and automation platform
- **ACME Certificate Management** - Automated SSL/TLS certificate provisioning via acme.sh
- **Traefik Integration** - Reverse proxy with automatic HTTPS
- **CIFS Network Share** - Automatic mounting of network backup storage
- **Cloudflare DNS** - DNS-01 challenge support for certificate validation

## Prerequisites

- Docker and Docker Compose installed
- Traefik network already created: `docker network create traefik`
- Cloudflare API credentials (for DNS validation)
- CIFS/SMB network share credentials

## Quick Start

1. Clone this repository
2. Copy and configure environment variables:
   ```bash
   cp .env.example .env
   # Edit .env with your actual values
   ```
3. Start the service:
   ```bash
   docker-compose up -d
   ```
4. Access Cronicle at: `https://scheduler.home-cloud.uk`

## Environment Variables

Create a `.env` file in the repository root with the following variables:

### Cronicle Configuration
```bash
CRONICLE_SECRET_KEY=your-random-secret-key-here
TZ=Europe/London
```

### Traefik Configuration
```bash
SCHEDULER_DOMAIN=scheduler.home-cloud.uk
```

### ACME/Certificate Configuration
```bash
ACME_EMAIL=your-email@example.com
```

### Cloudflare DNS Provider
```bash
CF_Token=your-cloudflare-api-token
CF_Account_ID=your-cloudflare-account-id
```

### Network Share Configuration

#### CIFS/SMB Share
```bash
CIFS_SHARE=//172.16.99.17/netbackup
CIFS_USERNAME=your-cifs-username
CIFS_PASSWORD=your-cifs-password
CIFS_DOMAIN=
```

#### NFS Share (Alternative)
```bash
# Uncomment to use NFS instead of CIFS
# NFS_SHARE=192.168.1.100:/export/backups
```

## Architecture

### Service: cronicle-acme

- **Image**: `aba/scheduler:latest`
- **Port**: 3012 (internal)
- **Hostname**: cronicle-manager
- **Mode**: Manager node

### Volumes

| Volume | Mount Point | Purpose |
|--------|-------------|---------|
| `acme_certs` | `/data/certs` | ACME SSL/TLS certificates |
| `acme_config` | `/data/acme-config` | ACME.sh configuration |
| `cronicle_data` | `/opt/cronicle/data` | Cronicle persistent data |
| `netbackup` | `/mnt/netbackup` | Network backup share mount |

### Networks

- **traefik**: External network for reverse proxy integration

### Traefik Labels

The service is configured with the following Traefik routing:
- **Host**: `scheduler.home-cloud.uk`
- **Entrypoint**: websecure (HTTPS)
- **Port**: 3012
- **TLS**: Enabled

## Repository Structure

```
scheduler/
├── build/                      # Docker build files
│   ├── Dockerfile             # Custom Cronicle image with ACME & CIFS
│   ├── entrypoint.sh          # Custom initialization script
│   └── cronicle-config.json   # Cronicle configuration template
├── docker-compose.yml         # Deployment configuration
├── .env.example               # Environment variables template
├── .gitignore                 # Git ignore rules
└── README.md                  # This file
```

### Build Directory

The `build/` directory contains everything needed to build the custom Docker image:

- **Dockerfile**: Extends `cronicle/edge:latest` with:
  - acme.sh for certificate management
  - cifs-utils and nfs-utils for network shares
  - Additional tools (curl, jq, bind-tools, etc.)

- **entrypoint.sh**: Custom initialization script that:
  - Mounts CIFS/NFS network shares
  - Configures acme.sh with your email
  - Creates certificate directories
  - Calls the original Cronicle entrypoint

- **cronicle-config.json**: Cronicle configuration with sensible defaults

## Building the Image

### Using Pre-built Image (Default)

The docker-compose.yml uses `aba/scheduler:latest` by default. No build required.

### Building Locally

To build the image yourself:

```bash
# Build the image
docker build -t aba/scheduler:latest ./build

# Or build with a specific tag
docker build -t aba/scheduler:v1.0.0 ./build
```

### Building with Docker Compose

Update `docker-compose.yml` to build instead of pulling:

```yaml
services:
  cronicle-acme:
    build: ./build              # Add this line
    image: aba/scheduler:latest # Keep this to tag the built image
    # ... rest of config
```

Then deploy:

```bash
docker-compose build
docker-compose up -d
```

### Pushing to Registry

If you want to push to your own registry:

```bash
# Tag the image
docker tag aba/scheduler:latest your-registry/scheduler:latest

# Push to registry
docker push your-registry/scheduler:latest

# Update docker-compose.yml to use your registry
```

## Security Considerations

### Privileged Mode
The container runs with `privileged: true` and the following capabilities:
- `SYS_ADMIN` - Required for mounting network shares
- `DAC_READ_SEARCH` - Required for CIFS
- `SYS_RAWIO` - Required for CIFS

These permissions are necessary for CIFS mounting functionality.

### Secrets Management
Store sensitive credentials in the `.env` file and ensure it's added to `.gitignore`.

## Usage

### Starting the Service
```bash
docker-compose up -d
```

### Viewing Logs
```bash
docker-compose logs -f cronicle-acme
```

### Stopping the Service
```bash
docker-compose down
```

### Restarting the Service
```bash
docker-compose restart
```

### Removing Everything (including volumes)
```bash
docker-compose down -v
```

## Deploying with Portainer

This stack can be easily deployed using Portainer's web UI:

### Method 1: Git Repository (Recommended)

1. In Portainer, go to **Stacks** → **Add stack**
2. Choose **Repository** as the build method
3. Enter this repository URL
4. Set **Compose path**: `docker-compose.yml`
5. Under **Environment variables**, add each variable from `.env.example`:
   ```
   CRONICLE_SECRET_KEY=your-secret-key
   TZ=Europe/London
   SCHEDULER_DOMAIN=scheduler.home-cloud.uk
   ACME_EMAIL=your-email@example.com
   CF_Token=your-cloudflare-token
   CF_Account_ID=your-cloudflare-account-id
   CIFS_SHARE=//172.16.99.17/netbackup
   CIFS_USERNAME=your-username
   CIFS_PASSWORD=your-password
   CIFS_DOMAIN=
   ```
6. Click **Deploy the stack**

### Method 2: Web Editor

1. In Portainer, go to **Stacks** → **Add stack**
2. Choose **Web editor**
3. Copy and paste the contents of `docker-compose.yml`
4. Scroll down to **Environment variables**
5. Add each variable from `.env.example` (same as above)
6. Click **Deploy the stack**

### Method 3: Upload

1. In Portainer, go to **Stacks** → **Add stack**
2. Choose **Upload**
3. Upload your `docker-compose.yml` file
4. Add environment variables as above
5. Click **Deploy the stack**

### Monitoring in Portainer

Once deployed, you can:
- **View health status**: Green indicator shows healthy, red shows unhealthy
- **View logs**: Click the stack → Select container → View logs
- **Restart container**: Quick actions in container list
- **Update stack**: Edit and redeploy from Stacks page
- **Monitor resources**: CPU, memory usage in real-time

### Important Portainer Notes

- Ensure the **traefik network** exists before deploying
- Environment variables in Portainer are **not encrypted** in the UI
- Stack updates will preserve volumes (your data is safe)
- Use Portainer's **stack variables** feature for easier updates

## Accessing Cronicle

Once running, access the Cronicle web interface at:
- **URL**: https://scheduler.home-cloud.uk
- **Default credentials**: Check container logs for initial setup

## Network Share Access

The CIFS network share is automatically mounted inside the container at `/mnt/netbackup`. Configure your Cronicle jobs to use this path for backup operations.

## Certificate Management

ACME certificates are automatically managed by acme.sh inside the container. Certificates are stored in the `acme_certs` volume and automatically renewed.

## Troubleshooting

### Container won't start
- Check logs: `docker-compose logs cronicle-acme`
- Verify Traefik network exists: `docker network ls | grep traefik`
- Ensure ports aren't already in use

### CIFS mount fails
- Verify network share is accessible from host
- Check CIFS credentials in `.env`
- Ensure container has required capabilities

### Traefik routing issues
- Verify Traefik is running
- Check Traefik logs: `docker logs traefik`
- Ensure DNS points to your server

### Certificate issues
- Check ACME_EMAIL is set correctly
- Verify Cloudflare credentials are valid
- Review container logs for acme.sh output

## Support

For issues related to:
- **Cronicle**: https://github.com/jhuckaby/Cronicle
- **ACME.sh**: https://github.com/acmesh-official/acme.sh
- **Traefik**: https://doc.traefik.io/traefik/

## License

See LICENSE file for details.

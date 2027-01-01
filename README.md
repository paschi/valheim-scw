<div align="center">

# valheim-scw

[![Valheim][badge-valheim]][uri-valheim]
[![OpenTofu][badge-opentofu]][uri-opentofu]
[![Scaleway][badge-scaleway]][uri-scaleway]

*Dockerized **Valheim** dedicated server running on **Scaleway** powered by **OpenTofu**.*

</div>

## ⚡️ Getting Started

First, install [OpenTofu][uri-opentofu-install] if you have not already.

As this project uses a remote backend for state management and stores backups in the cloud, you must first create **two S3-compatible buckets** on Scaleway Object Storage:

1. **State bucket** — for OpenTofu remote state (e.g. `valheim-tfstate`)
2. **Backup bucket** — for world backups (e.g. `valheim-backups`)

Create an **API key** in your Scaleway account with access to both Object Storage and Compute.

### 1. Configure Variables

Create a file named `terraform.tfvars` with the following content:

```hcl
# Scaleway API credentials
scaleway_access_key = "<YOUR_SCW_ACCESS_KEY>"
scaleway_secret_key = "<YOUR_SCW_SECRET_KEY>"
scaleway_project_id = "<YOUR_SCW_PROJECT_ID>"

# Game configuration
server_name     = "<YOUR_SERVER_NAME>"
world_name      = "<YOUR_WORLD_NAME>"
server_password = "<YOUR_SERVER_PASSWORD>"
adminlist_ids   = "<SPACE_SEPARATED_STEAMID64S>"
server_args     = "-preset normal"

# Backup bucket (Scaleway Object Storage)
backup_bucket     = "<YOUR_BACKUP_BUCKET_NAME>"
backup_access_key = "<YOUR_BACKUP_ACCESS_KEY>"
backup_secret_key = "<YOUR_BACKUP_SECRET_KEY>"
backup_region     = "nl-ams"
backup_endpoint   = "https://s3.nl-ams.scw.cloud"
```

### 2. Initialize and Deploy

```shell
$ tofu init \
    -backend-config="access_key=<STATE_ACCESS_KEY>" \
    -backend-config="secret_key=<STATE_SECRET_KEY>" \
    -backend-config="bucket=<STATE_BUCKET_NAME>" \
    -backend-config="region=nl-ams" \
    -backend-config="endpoint=https://s3.nl-ams.scw.cloud"
$ tofu apply
```

This will create all required resources and start the Valheim Docker container. The IP address of the server can be found in the outputs section of the `tofu apply` command.

After you're done playing, tear down the infrastructure:
```shell
$ tofu destroy
```

## 🎮 GitHub Actions

The server can also be started and stopped via GitHub Actions workflows (`.github/workflows/deploy.yml` and `destroy.yml`). These are designed to be triggered by an external Discord bot via `workflow_dispatch`.

### Required GitHub Secrets

| Secret | Description |
| --- | --- |
| `SCW_ACCESS_KEY` | Scaleway API access key |
| `SCW_SECRET_KEY` | Scaleway API secret key |
| `SCW_PROJECT_ID` | Scaleway project ID |
| `SCW_REGION` | Scaleway region (e.g. `nl-ams`) |
| `SCW_ZONE` | Scaleway zone (e.g. `nl-ams-1`) |
| `VALHEIM_SERVER_NAME` | Name shown in the server browser |
| `VALHEIM_WORLD_NAME` | Name of the Valheim world |
| `VALHEIM_SERVER_PASSWORD` | Password to join the server |
| `VALHEIM_ADMINLIST_IDS` | Space-separated SteamID64s for server admins |
| `VALHEIM_SERVER_ARGS` | World modifiers (default: `-preset normal`) |
| `BACKUP_ACCESS_KEY` | S3 access key for backup bucket |
| `BACKUP_SECRET_KEY` | S3 secret key for backup bucket |
| `BACKUP_BUCKET` | Name of the backup bucket |
| `BACKUP_REGION` | Region of the backup bucket (e.g. `nl-ams`) |
| `BACKUP_ENDPOINT` | S3 endpoint URL (e.g. `https://s3.nl-ams.scw.cloud`) |
| `STATE_ACCESS_KEY` | S3 access key for state bucket |
| `STATE_SECRET_KEY` | S3 secret key for state bucket |
| `STATE_BUCKET` | Name of the state bucket |
| `STATE_REGION` | Region of the state bucket |
| `STATE_ENDPOINT` | S3 endpoint URL for state bucket |
| `DISCORD_WEBHOOK` | Discord webhook URL for notifications |

## Backups

Backups are handled entirely inside the Docker container via lifecycle hooks:

1. **Backup creation** — The Docker image creates timestamped zip archives of the world on a schedule (`backup_cron_schedule`, default: every 15 minutes).
2. **Upload** — `POST_BACKUP_HOOK` uploads each zip to S3 and prunes old archives, keeping the 30 most recent.
3. **Restore** — On startup, `POST_BOOTSTRAP_HOOK` downloads the latest zip from S3 and extracts it before the server process starts. If no backups exist, a fresh world is created.

The host runs the Scaleway **Docker instantapp** image — Docker is pre-installed, so cloud-init only writes the hook scripts and starts the container.

## ⚙️ Configuration

### 🌎 Server & Game
| Variable | Description | Default |
| --- | --- | --- |
| `scaleway_region` | Scaleway region | `nl-ams` |
| `scaleway_zone` | Scaleway zone | `nl-ams-1` |
| `scaleway_server_type` | Instance type | `COMPUTE3-X4C-8G` |
| `game_image` | Docker image for the Valheim server | `ghcr.io/community-valheim-tools/valheim-server:latest` |
| `server_name` | Name shown in the server browser | (required) |
| `world_name` | Name of the Valheim world | (required) |
| `server_password` | Password to join the server (omit for public server) | `null` (optional) |
| `adminlist_ids` | Space-separated SteamID64s for server admins | `null` (optional) |
| `server_args` | Valheim world modifiers | `-preset normal` |

### 💾 Backups
| Variable | Description | Default |
| --- | --- | --- |
| `backup_bucket` | Name of the S3 bucket for backups | (required) |
| `backup_region` | Region of the backup bucket | `nl-ams` |
| `backup_endpoint` | S3 endpoint URL | `https://s3.nl-ams.scw.cloud` |
| `backup_cron_schedule` | Cron schedule for in-game backups | `*/15 * * * *` (every 15 minutes) |
| `backup_keep_count` | Number of backup archives to keep in S3 | `30` |

[badge-scaleway]: https://img.shields.io/badge/Scaleway-510099?style=for-the-badge&logo=scaleway&logoColor=white
[badge-opentofu]: https://img.shields.io/badge/OpenTofu-FF4E00.svg?style=for-the-badge&logo=OpenTofu&logoColor=white
[badge-valheim]: https://img.shields.io/badge/Valheim-2B2B2B?style=for-the-badge&logo=valheim&logoColor=white
[uri-scaleway]: https://www.scaleway.com
[uri-opentofu]: https://opentofu.org
[uri-opentofu-install]: https://opentofu.org/docs/intro/install/
[uri-valheim]: https://www.valheimgame.com

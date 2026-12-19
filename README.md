# Teneo Beacon Docker (linux/arm64)

Container image for the official [Teneo Beacon CLI](https://github.com/TeneoProtocolAI/teneo-beacon-cli). The image downloads `teneo-beacon-arm64` from the official GitHub release, matching the upstream install script.

Image: `sicnull/teneo-beacon`  
Current pin: **cli-v0.7.0** (`teneo-beacon-arm64`).

## Requirements

- linux/arm64 host (Raspberry Pi 3B+ / 4 / 5, ARM server, etc.)
- Docker
- A home or mobile internet connection (Teneo does not support VPNs or proxies)
- One earning Beacon per public IP

## Run

```bash
docker run -d \
  --name teneo-beacon \
  --restart unless-stopped \
  --network host \
  --cap-drop ALL \
  --security-opt no-new-privileges:true \
  -e TZ=America/New_York \
  -v teneo-data:/data \
  --log-opt max-size=10m \
  --log-opt max-file=3 \
  sicnull/teneo-beacon
```

Pair the device from the container logs:

```bash
docker logs -f teneo-beacon
```

Open the printed `https://hub.teneo.pro/pair?code=...` link while signed in at the Expedition Hub, or scan the QR code. Pairing codes expire after 5 minutes; a fresh link is written to the log if pairing is still required.

## Build

```bash
cd /opt/teneo
docker build -t sicnull/teneo-beacon .
```

## Persistence

Pairing, device id, and country live in the `teneo-data` volume at `/data/.teneo-beacon`. Keep that volume when you recreate the container.

```bash
docker rm -f teneo-beacon          # keeps pairing data
docker volume rm teneo-data        # deletes pairing data
```

## Useful commands

```bash
docker logs -f teneo-beacon
docker exec teneo-beacon teneo-beacon --version
docker restart teneo-beacon
```

## Update the Beacon version

1. Check the latest release: https://github.com/TeneoProtocolAI/teneo-beacon-cli/releases
2. Set `TENEO_VERSION` and `TENEO_SHA256` in `Dockerfile` to the new `teneo-beacon-arm64` digest
3. Rebuild: `docker build -t sicnull/teneo-beacon .`

The SHA-256 for the current pin is `a6c1a108e63505595bdca0d476ec7b81cbf6a355b8772696c63d75a8c773e591`.

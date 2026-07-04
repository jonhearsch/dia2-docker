# dia2-docker

Auto-built Docker image for [Dia2 TTS](https://github.com/nari-labs/dia2) by Nari Labs — a 2B streaming text-to-dialogue model with voice cloning. Targets NVIDIA GPUs with CUDA 12.8+ (RTX 3060 supported).

## What is Dia2?

Dia2 generates realistic multi-speaker dialogue with:
- **Streaming generation** — starts outputting before the full script is processed
- **Voice cloning** — upload a WAV/MP3 to clone a speaker's voice
- **CUDA graphs** — faster generation via compiled CUDA kernels
- **Word-level timestamps** in the output

Example script:
```
[S1] Hey, did you try the new model yet?
[S2] Yeah, it's incredible. (laughs) Way better than before.
[S1] Right? The voice cloning is insane.
```

## Unraid setup

**Prerequisites:** Nvidia GPU plugin + CUDA 12.8 driver (590+).

```bash
mkdir -p /mnt/user/appdata/dia2/{hf-cache,outputs}
docker compose up -d
```

Open: `http://UNRAID-IP:7862`

First run downloads Dia2-2B from HuggingFace (~4GB) — takes a few minutes. Subsequent starts are instant.

## Port layout (all three TTS/image containers)

| Service | Port |
|---------|------|
| SD WebUI Forge | 7860 |
| Dia1 TTS | 7861 |
| **Dia2 TTS** | **7862** |

## Volume mounts

| Host path | Container path | Purpose |
|-----------|---------------|---------|
| `.../hf-cache` | `/data/hf-cache` | Model weights (persists across rebuilds) |
| `.../outputs` | `/data/outputs` | Generated audio |

## Switch to Dia2-1B

To use the smaller/faster 1B model, set in `docker-compose.yml`:
```yaml
environment:
  - DIA2_DEFAULT_REPO=nari-labs/Dia2-1B
```

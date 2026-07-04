# syntax=docker/dockerfile:1
# Dia2 TTS (nari-labs/dia2) | NVIDIA GPU | CUDA 12.8+
# https://github.com/nari-labs/dia2

FROM nvidia/cuda:12.8.1-runtime-ubuntu22.04

ARG DIA2_COMMIT=main
ENV DEBIAN_FRONTEND=noninteractive \
    PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    UV_NO_CACHE=1 \
    HF_HOME=/data/hf-cache \
    DIA2_DEFAULT_REPO=nari-labs/Dia2-2B

# uv — fast Python package manager
COPY --from=ghcr.io/astral-sh/uv:latest /uv /usr/local/bin/uv

RUN apt-get update && apt-get install -y --no-install-recommends \
        git \
        curl \
        ffmpeg \
        libsndfile1 \
        python3.11 \
        python3.11-venv \
    && rm -rf /var/lib/apt/lists/*

# UID 99 / GID 100 = nobody:users — matches Unraid default share permissions
RUN groupadd -g 100 users 2>/dev/null || true \
    && useradd -u 99 -g 100 -d /home/dia2 -m -s /bin/bash dia2 \
    && mkdir -p /app /data/hf-cache /data/outputs \
    && chown -R 99:100 /app /data

WORKDIR /app
USER dia2

# Clone the pinned commit
RUN git clone https://github.com/nari-labs/dia2.git . \
    && git checkout "${DIA2_COMMIT}"

# Create venv and install all deps
# torch 2.8+ from pytorch-cu128 index — required for CUDA graphs
RUN uv venv venv --python python3.11 --seed
ENV VIRTUAL_ENV="/app/venv" \
    PATH="/app/venv/bin:$PATH"

RUN uv pip install \
        --index-url https://pypi.org/simple \
        --extra-index-url https://download.pytorch.org/whl/cu128 \
        "torch>=2.8.0" \
        "numpy>=2.1.0,<3.0" \
        "transformers>=4.55.3" \
        "safetensors==0.5.3" \
        "huggingface-hub>=0.24.7" \
        "sphn>=0.2.0" \
        "soundfile>=0.12.1" \
        "whisper-timestamped>=1.14.2" \
        "gradio>=4.44.1" \
    && uv pip install --no-build-isolation -e .

COPY --chown=99:100 entrypoint.sh /app/entrypoint.sh
RUN chmod +x /app/entrypoint.sh

EXPOSE 7860

# HuggingFace model cache persists across rebuilds (~4GB for Dia2-2B)
VOLUME ["/data/hf-cache", "/data/outputs"]

HEALTHCHECK --interval=30s --timeout=10s --start-period=180s --retries=10 \
    CMD curl -f http://localhost:7860/ || exit 1

ENTRYPOINT ["/app/entrypoint.sh"]

#!/bin/bash
set -euo pipefail

cd /app

export PYTHONUNBUFFERED=1
export HF_HOME=/data/hf-cache
export PATH="/app/venv/bin:$PATH"

echo "Starting Dia2 TTS (commit: ${DIA2_COMMIT:-unknown})..."

# Launch gradio with network binding — override the share=True default
exec python -c "
from gradio_app import build_interface
app = build_interface()
app.queue(default_concurrency_limit=1)
app.launch(server_name='0.0.0.0', server_port=7860, share=False)
"

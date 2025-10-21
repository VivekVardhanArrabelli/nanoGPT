# NVIDIA PyTorch base image (includes CUDA, cuDNN, PyTorch)
FROM nvcr.io/nvidia/pytorch:24.08-py3

# System deps
RUN apt-get update && apt-get install -y --no-install-recommends \
    git curl ca-certificates tini \
 && rm -rf /var/lib/apt/lists/*

WORKDIR /workspace

# Install Python dependencies first for better layer caching
COPY requirements.txt /workspace/requirements.txt
RUN python3 -m pip install --upgrade pip \
 && pip install --no-cache-dir -r requirements.txt

# Environment and cache locations
ENV HF_HOME=/workspace/.cache/huggingface \
    TRANSFORMERS_CACHE=/workspace/.cache/huggingface \
    PYTHONUNBUFFERED=1 \
    PYTORCH_CUDA_ALLOC_CONF=max_split_size_mb:128

# Copy source
COPY . /workspace

# Ensure start script is executable if present
RUN chmod +x /workspace/start.sh || true

ENTRYPOINT ["/usr/bin/tini","--"]
CMD ["/bin/bash","/workspace/start.sh"]

# 1. Base Image: Start with Python 3.13 (Slim version is smaller)
FROM python:3.13.11-slim

# 2. Copy the 'uv' tool from its official image (A pro trick for speed)
COPY --from=ghcr.io/astral-sh/uv:latest /uv /bin/

# 3. Set Working Directory
WORKDIR /app

# 4. Add the virtual environment to the computer's PATH
ENV PATH="/app/.venv/bin:$PATH"

# 5. Copy dependency files first (for Caching - speeds up rebuilds)
COPY "pyproject.toml" "uv.lock" ".python-version" ./

# 6. Install dependencies
RUN uv sync --locked

# # 7. Copy the actual code
# COPY pipeline.py pipeline.py

# # 8. Define the entrypoint (What runs when the container starts)
# ENTRYPOINT ["python", "pipeline.py"]
COPY ingest_data.py ingest_data.py 

# Set entry point to run the ingestion script
ENTRYPOINT [ "python", "ingest_data.py" ]
#receipe changed so rebuild the image
# docker build -t taxi_ingest:v001 .

# Docker Image Naming & Tagging 

# - name:tag is a unique ID for Docker images
# - Helps distinguish between projects and versions

# Why it matters:
# 1. Build: docker build -t test:pandas . creates a binary image with a human-readable name
# 2. Tag: test:pandas (or my-pipeline:v1) allows version control and easy rollbacks
# - my-pipeline:v1 (old version)
# - my-pipeline:v2 (updated version with new library)
# 3. Portability: A named image is a standalone environment, shareable with others (no dependencies needed)

# Key benefits:
# - Easy to manage multiple projects and versions
# - Quick rollbacks (e.g., docker run my-pipeline:v1 if v2 crashes)
# - Shareable, self-contained environments
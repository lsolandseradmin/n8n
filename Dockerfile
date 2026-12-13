# Use the official n8n image
FROM n8nio/n8n:latest

# Switch to root to install extra packages (optional)
USER root

# Install any additional tools you need (optional)
RUN apt-get update && apt-get install -y \
    nano \
    curl \
    wget \
    git \
    && rm -rf /var/lib/apt/lists/*

# Create directory for n8n data (Render will mount persistent disk here)
RUN mkdir -p /home/node/.n8n
RUN chown -R node:node /home/node/.n8n

# Switch back to n8n user
USER node

# Expose n8n port
EXPOSE 5678

# Healthcheck (Render uses this)
HEALTHCHECK --interval=30s --timeout=10s --start-period=20s --retries=3 \
  CMD curl -f http://localhost:5678/healthz || exit 1

# Start n8n
CMD ["n8n"]

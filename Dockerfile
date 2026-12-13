# Get a statically linked apk (the n8n image has no package manager)
FROM alpine:3 AS tools
RUN apk add --no-cache apk-tools-static

# Use the official n8n image
FROM n8nio/n8n:latest

# Switch to root to install extra packages
USER root

# Install additional tools
COPY --from=tools /sbin/apk.static /sbin/apk.static
RUN /sbin/apk.static add --no-cache nano curl wget git

# Create directory for n8n data (Render will mount persistent disk here)
RUN mkdir -p /home/node/.n8n && chown -R node:node /home/node/.n8n

# Switch back to n8n user
USER node

# Expose n8n port
EXPOSE 5678

# Healthcheck for local Docker (Render uses its own setting)
HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=3 \
  CMD curl -f http://localhost:5678/healthz || exit 1

# No CMD needed: the base image's entrypoint starts n8n

FROM n8nio/n8n:2.48.7

# Render web services expose an HTTP port. The service is configured with
# N8N_PORT=10000 and PORT=10000 in its environment.
EXPOSE 10000

# Keep the official n8n image entrypoint and non-root runtime user.

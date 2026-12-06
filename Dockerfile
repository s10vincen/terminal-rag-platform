FROM n8nio/n8n:2.48.7

# n8n's default HTTP port; Render detects this listener automatically.
EXPOSE 5678

# Keep the official n8n image entrypoint and non-root runtime user.

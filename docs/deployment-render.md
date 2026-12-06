# Render deployment runbook

## Service configuration

- Type: Web Service
- Runtime: Docker
- Repository: `s10vincen/terminal-rag-platform`
- Branch: `main`
- Region: Frankfurt
- Plan: Free
- Dockerfile: `./Dockerfile`
- Health check: `/healthz`
- n8n port: `5678` (`N8N_PORT=5678`, `PORT=5678`, listen address `0.0.0.0`)

## Required environment

Use `.env.example` as the key list. Configure secrets through Render's environment settings, not Git. n8n must use the Neon pooler endpoint for the operational database. SSL is mandatory. The Neon connection URI itself should not be pasted into public issue comments or workflow JSON.

## Verify

1. Confirm Render deploy status is Live.
2. Request `https://SERVICE.onrender.com/healthz` and expect a healthy response.
3. Open the editor URL and complete initial n8n owner setup.
4. Confirm the n8n database uses PostgreSQL and that workflows survive a service restart.
5. Create a temporary manual workflow and execute it.
6. Confirm Render logs show no PostgreSQL SSL or migration errors.

## Free-tier caveat

Render Free sleeps after inactivity and has no persistent disk. This can delay first requests and makes webhook-based automation unreliable. The n8n operational database is on Neon, so workflows and credentials persist there; local binary files on Render do not persist. Use external storage for binary files.

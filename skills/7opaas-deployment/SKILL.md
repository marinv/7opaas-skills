---
name: 7opaas-deployment
description: Deploy a Docker application to 7oPaaS platform. Covers building images, database integration, health checks, and CLI deployment. Use when user wants to deploy an app, connect to database, or prepare a Dockerfile for 7oPaaS.
argument-hint: "[app-name]"
---

# 7oPaaS Deployment Guide

Deploy a containerized application to the 7oPaaS platform.

## Prerequisites

- Docker installed and running
- 7oPaaS Personal Access Token (PAT) — generate from platform UI → API Tokens
- Application source code with a Dockerfile

## Step 1: Authentication

```bash
# Set your PAT (recommended — no MFA needed)
export SEVENOPAAS_TOKEN="pat_your_token_here"

# Or save to file
./7opaas-deploy.sh set-token pat_your_token_here
```

Get the CLI script: `curl -O https://d34avj3tm1hcb8.cloudfront.net/cli/7opaas-deploy.sh && chmod +x 7opaas-deploy.sh`

## Step 2: Prepare Docker Image

### Critical Requirements

| Requirement | Value | Notes |
|-------------|-------|-------|
| **Architecture** | `linux/amd64` | NOT arm64! M1/M2/M3 Macs MUST cross-compile |
| **Port** | `8080` | Platform routes traffic to this port |
| **Health check** | `GET /health` → 200 | ALB checks this endpoint |

### Minimal Dockerfile (Node.js)

```dockerfile
FROM --platform=linux/amd64 node:20-alpine
WORKDIR /app
COPY package*.json ./
RUN npm ci --only=production
COPY . .
EXPOSE 8080
ENV PORT=8080
CMD ["node", "server.js"]
```

### Minimal Dockerfile (Python)

```dockerfile
FROM --platform=linux/amd64 python:3.12-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
EXPOSE 8080
ENV PORT=8080
CMD ["gunicorn", "--bind", "0.0.0.0:8080", "app:app"]
```

### Health Check Endpoint

The platform ALB checks `GET /health` every 30 seconds. Your app MUST respond with HTTP 200.

**Node.js (Express):**
```javascript
app.get('/health', (req, res) => res.json({ status: 'ok' }));
```

**Python (Flask):**
```python
@app.route('/health')
def health():
    return {'status': 'ok'}
```

### Build for amd64

```bash
docker build --platform linux/amd64 -t myapp:latest .
```

## Step 3: Database Integration

If your deployment has a database attached, the platform auto-injects these environment variables:

### Connection String (recommended)

```
DATABASE_URL=postgres://user:pass@host:5432/dbname?sslmode=require
```

**Node.js (pg):**
```javascript
const { Pool } = require('pg');
const pool = new Pool({ connectionString: process.env.DATABASE_URL });
```

**Node.js (Prisma):** — just set `DATABASE_URL` in `.env` or schema:
```prisma
datasource db {
  provider = "postgresql"
  url      = env("DATABASE_URL")
}
```

**Node.js (Knex):**
```javascript
const knex = require('knex')({
  client: 'pg',
  connection: process.env.DATABASE_URL,
});
```

**Python (asyncpg):**
```python
import asyncpg, ssl
# asyncpg doesn't parse sslmode from URL — need explicit SSL context
ssl_ctx = ssl.create_default_context()
ssl_ctx.check_hostname = False
ssl_ctx.verify_mode = ssl.CERT_NONE
conn = await asyncpg.connect(DATABASE_URL, ssl=ssl_ctx)
```

**Python (SQLAlchemy):**
```python
from sqlalchemy import create_engine
engine = create_engine(os.environ['DATABASE_URL'])
```

### Individual Variables (also injected)

| Variable | Example |
|----------|---------|
| `DB_HOST` | `sevenopaas-rds-proxy.proxy-xxx.rds.amazonaws.com` |
| `DB_PORT` | `5432` |
| `DB_DATABASE` | `tenant_xxx_mydb` |
| `DB_USER` | `user_abc123` |
| `DB_PASSWORD` | `generated-password` |
| `PGHOST`, `PGPORT`, `PGDATABASE`, `PGUSER`, `PGPASSWORD` | Same values (PostgreSQL standard) |

### SSL Notes

- `DATABASE_URL` includes `?sslmode=require`
- **libpq-based drivers** (pg, psycopg2) handle `sslmode` from the URL automatically
- **Non-libpq drivers** (asyncpg, node-postgres with explicit config) need separate SSL context
- RDS uses Amazon Root CA — standard trust stores include it

### Database Migrations

Run migrations at app startup, NOT as a separate step. The platform doesn't have a "run migration" command. Example:

```javascript
// server.js
const { Pool } = require('pg');
const pool = new Pool({ connectionString: process.env.DATABASE_URL });

async function migrate() {
  await pool.query(`
    CREATE TABLE IF NOT EXISTS users (
      id SERIAL PRIMARY KEY,
      email VARCHAR(255) UNIQUE NOT NULL,
      created_at TIMESTAMP DEFAULT NOW()
    )
  `);
}

migrate().then(() => {
  app.listen(process.env.PORT || 8080);
});
```

## Step 4: Push and Deploy

```bash
# List your deployments to get the deployment ID
./7opaas-deploy.sh list-deployments

# Push the image
./7opaas-deploy.sh push myapp:latest v1.0.0

# Deploy to your deployment
./7opaas-deploy.sh deploy <deployment-id> v1.0.0

# Check status
./7opaas-deploy.sh status <deployment-id>
```

### Alternative: Direct ECR Push

```bash
# Get ECR auth
./7opaas-deploy.sh docker-login

# Tag and push manually
docker tag myapp:latest 629090319097.dkr.ecr.eu-central-1.amazonaws.com/7opaas/tenants/<tenant-id>:v1.0.0
docker push 629090319097.dkr.ecr.eu-central-1.amazonaws.com/7opaas/tenants/<tenant-id>:v1.0.0
```

## Step 5: Verify

- **App URL**: `https://<name>-<tenant-prefix>.apps.7opass.sedmiodjel.com`
- **Logs**: Check deployment events and container logs in platform UI
- **Health**: ALB health check should show healthy within 1-2 minutes

## Troubleshooting

### Container keeps restarting
- Check `/health` endpoint returns 200
- Check container logs for startup errors
- Verify `PORT=8080` is set and app listens on it

### Database connection refused
- `DATABASE_URL` is only injected if a database is attached to the deployment
- Check deployment has a database linked in the UI
- Restart/redeploy after linking a database (env vars are set at task definition creation)

### Image pull fails
- Ensure image was built for `linux/amd64` (not arm64)
- Check ECR image exists: `./7opaas-deploy.sh docker-login` then `docker pull <uri>`

### 503 Service Unavailable
- Container not running — check events/logs
- Health check failing — ensure `/health` returns 200
- Container crashed — check memory limit (512MB default, increase if needed)

### Token expired
- JWT tokens expire in 1 hour — use PAT instead
- Generate PAT from platform UI → API Tokens

## Environment Variables Reference

These are auto-injected based on enabled services:

| Service | Variables |
|---------|-----------|
| **Database** | `DATABASE_URL`, `DB_HOST`, `DB_PORT`, `DB_DATABASE`, `DB_USER`, `DB_PASSWORD`, `PGHOST`, `PGPORT`, `PGDATABASE`, `PGUSER`, `PGPASSWORD` |
| **SSO** | `OIDC_ISSUER`, `OIDC_CLIENT_ID`, `OIDC_CLIENT_SECRET` |
| **Email** | `SMTP_HOST`, `SMTP_PORT`, `SMTP_USERNAME`, `SMTP_PASSWORD`, `EMAIL_FROM` |
| **LLM** | `LLM_API_URL`, `LLM_API_KEY` |
| **Storage** | `S3_BUCKET`, `S3_REGION` |
| **Redis** | `REDIS_URL`, `REDIS_HOST`, `REDIS_PORT`, `REDIS_USER`, `REDIS_PASSWORD`, `REDIS_KEY_PREFIX` |
| **Gateway** | `INTERNAL_GATEWAY_URL`, `INTERNAL_API_KEY` |

## Full Guides

- Database: https://d34avj3tm1hcb8.cloudfront.net/cli/DATABASE-APP-GUIDE.md
- SSO: https://d34avj3tm1hcb8.cloudfront.net/cli/SSO-APP-GUIDE.md
- Email: https://d34avj3tm1hcb8.cloudfront.net/cli/EMAIL-APP-GUIDE.md
- LLM: https://d34avj3tm1hcb8.cloudfront.net/cli/LLM-APP-GUIDE.md
- Storage: https://d34avj3tm1hcb8.cloudfront.net/cli/STORAGE-APP-GUIDE.md
- Redis: https://d34avj3tm1hcb8.cloudfront.net/cli/REDIS-APP-GUIDE.md
- Internal API: https://d34avj3tm1hcb8.cloudfront.net/cli/INTERNAL-API-GUIDE.md

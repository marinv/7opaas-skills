# 7oPaaS Skills for Claude Code

Custom [Claude Code](https://claude.ai/claude-code) skills (slash commands) for deploying and integrating applications with the [7oPaaS](https://github.com/marinv/7oPaaS) platform.

## Available Skills

| Skill | Command | Description |
|-------|---------|-------------|
| [7opaas-deployment](skills/7opaas-deployment/SKILL.md) | `/7opaas-deployment` | Deploy Docker apps to 7oPaaS: image prep, database integration, CLI workflow |

## Installation

### Global (all projects)

```bash
# Clone the repo
git clone https://github.com/marinv/7opaas-skills.git

# Copy skills to global Claude Code directory
cp -r 7opaas-skills/skills/* ~/.claude/skills/
```

### Per-project

```bash
# Copy into your project's .claude/skills/
mkdir -p .claude/skills
cp -r 7opaas-skills/skills/* .claude/skills/
```

### Quick install (single command)

**macOS / Linux:**
```bash
curl -fsSL https://raw.githubusercontent.com/marinv/7opaas-skills/master/install.sh | bash
```

**Windows (PowerShell):**
```powershell
irm https://raw.githubusercontent.com/marinv/7opaas-skills/master/install.ps1 | iex
```

## Usage

After installation, use the skill in any Claude Code session:

```
/7opaas-deployment myapp
```

The skill guides Claude through:
- Building Docker images (linux/amd64, port 8080, health check)
- Database integration (DATABASE_URL, pg, Prisma, Knex, asyncpg, SQLAlchemy)
- SSL/TLS configuration for PostgreSQL connections
- CLI authentication with Personal Access Tokens
- Push to ECR and deploy to ECS
- Environment variables for all platform services (DB, SSO, Email, LLM, S3, Redis, Gateway)
- Troubleshooting common deployment issues

## Prerequisites

- [Claude Code](https://claude.ai/claude-code) CLI installed
- Docker installed and running
- 7oPaaS account with a Personal Access Token (PAT)

## Platform Documentation

- [CLI Deployment Guide](https://d34avj3tm1hcb8.cloudfront.net/cli/README.md)
- [Database Integration](https://d34avj3tm1hcb8.cloudfront.net/cli/DATABASE-APP-GUIDE.md)
- [SSO Integration](https://d34avj3tm1hcb8.cloudfront.net/cli/SSO-APP-GUIDE.md)
- [Email Integration](https://d34avj3tm1hcb8.cloudfront.net/cli/EMAIL-APP-GUIDE.md)
- [LLM Integration](https://d34avj3tm1hcb8.cloudfront.net/cli/LLM-APP-GUIDE.md)
- [Storage Integration](https://d34avj3tm1hcb8.cloudfront.net/cli/STORAGE-APP-GUIDE.md)
- [Redis Integration](https://d34avj3tm1hcb8.cloudfront.net/cli/REDIS-APP-GUIDE.md)
- [Internal API Gateway](https://d34avj3tm1hcb8.cloudfront.net/cli/INTERNAL-API-GUIDE.md)

## License

MIT

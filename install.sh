#!/bin/bash
# Quick installer for 7oPaaS Claude Code skills
set -e

SKILLS_DIR="$HOME/.claude/skills"
REPO_URL="https://raw.githubusercontent.com/marinv/7opaas-skills/master"

echo "Installing 7oPaaS skills for Claude Code..."

mkdir -p "$SKILLS_DIR/7opaas-deployment"
curl -fsSL "$REPO_URL/skills/7opaas-deployment/SKILL.md" -o "$SKILLS_DIR/7opaas-deployment/SKILL.md"

echo "Installed: /7opaas-deployment"
echo ""
echo "Done! Skills are available in all Claude Code sessions."
echo "Try: /7opaas-deployment"

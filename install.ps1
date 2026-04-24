# Quick installer for 7oPaaS Claude Code skills (Windows PowerShell)
$ErrorActionPreference = "Stop"

$SkillsDir = "$env:USERPROFILE\.claude\skills"
$RepoUrl = "https://raw.githubusercontent.com/marinv/7opaas-skills/master"

Write-Host "Installing 7oPaaS skills for Claude Code..."

New-Item -ItemType Directory -Force -Path "$SkillsDir\7opaas-deployment" | Out-Null
Invoke-WebRequest -Uri "$RepoUrl/skills/7opaas-deployment/SKILL.md" -OutFile "$SkillsDir\7opaas-deployment\SKILL.md"

Write-Host "Installed: /7opaas-deployment"
Write-Host ""
Write-Host "Done! Skills are available in all Claude Code sessions."
Write-Host "Try: /7opaas-deployment"

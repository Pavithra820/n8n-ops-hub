$d = Get-Date -Format "yyyy-MM-dd_HHmm"
New-Item -ItemType Directory -Force -Path backups | Out-Null
docker compose exec -T postgres pg_dump -U n8n -d n8n -Fc -f /tmp/backup.dump
docker compose cp postgres:/tmp/backup.dump "backups/n8n_$d.dump"
Write-Host "Saved backups/n8n_$d.dump"

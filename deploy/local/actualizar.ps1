# Actualiza Lanza en esta PC: respaldo, descarga, arranque y limpieza de versiones viejas.
# Conserva la version en uso y la anterior (etiqueta "anterior") por si hay que volver atras.
# Cada version pesa ~7 GB y, si no se borran, llenan el disco C:.
#   -SoloLimpiar  = no actualiza, solo borra las versiones viejas.
param([switch]$SoloLimpiar)

Set-Location $PSScriptRoot
$repo = 'ghcr.io/santiaguisimo90/lanza'

function Stop-SiFalla($mensaje) {
  if ($LASTEXITCODE -ne 0) { Write-Host "ERROR: $mensaje. No se borro nada."; exit 1 }
}

if (-not $SoloLimpiar) {
  $antes = docker inspect -f '{{.Image}}' lanza
  Stop-SiFalla 'Lanza no esta creada o Docker esta apagado'

  docker exec lanza-backup /usr/local/bin/backup.sh now
  Stop-SiFalla 'fallo el respaldo'

  docker compose pull lanza
  Stop-SiFalla 'no se pudo descargar la version nueva'

  $nueva = docker image inspect -f '{{.Id}}' "${repo}:latest"
  if ($nueva -ne $antes) { docker tag $antes "${repo}:anterior" }

  docker compose up -d
  Stop-SiFalla 'Lanza no arranco'

  Write-Host 'Esperando que Lanza responda...'
  $ok = $false
  foreach ($i in 1..40) {
    Start-Sleep -Seconds 10
    try {
      if ((Invoke-WebRequest 'https://lanza.inmobiliarioec.com/api/' -UseBasicParsing -TimeoutSec 15).StatusCode -eq 200) { $ok = $true; break }
    } catch {}
  }
  if (-not $ok) { Write-Host 'ERROR: Lanza no responde. No se borro nada.'; exit 1 }
  Write-Host 'Lanza responde.'
}

# Solo borra imagenes sin etiqueta que sean de Lanza; no toca las de otros proyectos.
$borradas = 0
foreach ($id in @(docker images -q --filter dangling=true)) {
  $cmd = docker image inspect -f '{{.Config.WorkingDir}} {{join .Config.Cmd \" \"}}' $id
  if ($cmd -eq '/app sh -c nginx && pnpm run pm2') {
    docker rmi $id | Out-Null
    if ($LASTEXITCODE -eq 0) { $borradas++ }
  }
}
Write-Host "Versiones viejas borradas: $borradas"

# Sirve el proyecto en http://localhost:8000 para probarlo antes de publicar.
#
#   powershell -ExecutionPolicy Bypass -File herramientas/servidor-local.ps1
#
# localhost cuenta como contexto seguro, asi que la camara funciona sin HTTPS.
# Abrir index.html con doble clic (file://) NO funciona: no da acceso a la camara.
#
# Para probar desde el telefono en la misma red Wi-Fi, esto NO basta: la IP local
# se sirve por HTTP plano y el navegador movil bloquea la camara. Publica en
# Netlify Drop (app.netlify.com/drop) que te da HTTPS en 30 segundos.

param([int]$Puerto = 8000)

$raiz = Split-Path -Parent $PSScriptRoot
Set-Location $raiz

$faltan = @()
foreach ($f in @("targets.mind", "overlay.mp4")) {
    if (-not (Test-Path (Join-Path $raiz $f))) { $faltan += $f }
}

if ($faltan.Count -gt 0) {
    Write-Host ""
    Write-Host "Faltan archivos: $($faltan -join ', ')" -ForegroundColor Yellow
    Write-Host "La pagina va a cargar pero no va a reconocer nada. Ver LEEME.md, pasos 1 y 2." -ForegroundColor Yellow
}

# En Windows, "python" suele ser el alias de la Microsoft Store y no funciona.
# El lanzador "py" es el que instala Python de verdad, asi que va primero.
$python = Get-Command py -ErrorAction SilentlyContinue
if (-not $python) { $python = Get-Command python -ErrorAction SilentlyContinue }

Write-Host ""
Write-Host "Sirviendo $raiz" -ForegroundColor Cyan
Write-Host "  ->  http://localhost:$Puerto" -ForegroundColor Green
Write-Host "Ctrl+C para detener."
Write-Host ""

if ($python) {
    & $python.Source -m http.server $Puerto
    exit $LASTEXITCODE
}

$npx = Get-Command npx -ErrorAction SilentlyContinue
if ($npx) {
    & npx --yes serve -l $Puerto .
    exit $LASTEXITCODE
}

Write-Host "No se encontro Python ni Node para levantar el servidor." -ForegroundColor Red
Write-Host "Instala uno de los dos, o publica directamente en app.netlify.com/drop"
exit 1

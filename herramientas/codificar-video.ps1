# Codifica un video al formato que reproducen igual iPhone y Android.
#
#   powershell -ExecutionPolicy Bypass -File herramientas/codificar-video.ps1 -Entrada "C:\ruta\video.mov"
#
# Parametros opcionales:
#   -Salida  nombre del archivo generado         (por defecto overlay.mp4)
#   -Crf     calidad: 22 alta ... 30 ligera      (por defecto 26)
#   -Ancho   ancho maximo en pixeles             (por defecto 1280)
#   -SinAudio  elimina la pista de audio y con ella todos los problemas de autoplay

param(
    [Parameter(Mandatory = $true)][string]$Entrada,
    [string]$Salida = "overlay.mp4",
    [int]$Crf = 26,
    [int]$Ancho = 1280,
    [switch]$SinAudio
)

$ErrorActionPreference = "Stop"

if (-not (Get-Command ffmpeg -ErrorAction SilentlyContinue)) {
    Write-Host "FFmpeg no esta instalado o no esta en el PATH." -ForegroundColor Red
    Write-Host "Descargalo en https://ffmpeg.org/download.html"
    Write-Host "O instalalo con:  winget install Gyan.FFmpeg"
    exit 1
}

if (-not (Test-Path $Entrada)) {
    Write-Host "No existe el archivo: $Entrada" -ForegroundColor Red
    exit 1
}

# El archivo de salida va a la raiz del proyecto, junto a index.html
$raiz = Split-Path -Parent $PSScriptRoot
$destino = Join-Path $raiz $Salida

Write-Host ""
Write-Host "Codificando..." -ForegroundColor Cyan
Write-Host "  entrada : $Entrada"
Write-Host "  salida  : $destino"
Write-Host "  crf     : $Crf   ancho: $Ancho px"
Write-Host ""

$argumentos = @(
    "-y", "-i", $Entrada,
    "-vf", "scale=${Ancho}:-2",
    "-c:v", "libx264", "-profile:v", "main", "-level", "4.0",
    "-crf", "$Crf", "-preset", "slow", "-pix_fmt", "yuv420p"
)

if ($SinAudio) { $argumentos += "-an" }
else { $argumentos += @("-c:a", "aac", "-b:a", "96k") }

$argumentos += @("-movflags", "+faststart", $destino)

& ffmpeg @argumentos

if ($LASTEXITCODE -ne 0) {
    Write-Host "FFmpeg fallo." -ForegroundColor Red
    exit 1
}

# Verificacion de peso y de dimensiones
$mb = [math]::Round((Get-Item $destino).Length / 1MB, 2)
Write-Host ""
Write-Host "Listo: $destino  ($mb MB)" -ForegroundColor Green

if ($mb -gt 8) {
    $sugerido = [math]::Min($Crf + 3, 30)
    Write-Host ""
    Write-Host "Pasa de los 8 MB recomendados. En 4G la espera se va a notar." -ForegroundColor Yellow
    Write-Host "Vuelve a intentarlo con:  -Crf $sugerido" -ForegroundColor Yellow
}

if (Get-Command ffprobe -ErrorAction SilentlyContinue) {
    $dim = & ffprobe -v error -select_streams v:0 -show_entries stream=width,height `
                     -of csv=p=0 $destino
    $p = $dim.Trim() -split ","
    if ($p.Count -eq 2 -and [int]$p[1] -ne 0) {
        $aspect = [math]::Round([double]$p[0] / [double]$p[1], 4)
        Write-Host ""
        Write-Host "Dimensiones: $($p[0]) x $($p[1])" -ForegroundColor Cyan
        Write-Host "Pon esto en el CONFIG de index.html ->  videoAspect: $aspect" -ForegroundColor Cyan
    }
}

Write-Host ""

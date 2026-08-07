# Convierte un video CON CANAL ALFA (MOV ProRes 4444 o WebM VP9) en un MP4 normal
# del doble de ancho: color a la izquierda, mascara en blanco y negro a la derecha.
# El shader de index.html las recombina en tiempo real.
#
# Es la unica forma de tener transparencia que funcione en iOS y Android a la vez.
#
#   powershell -ExecutionPolicy Bypass -File herramientas/codificar-transparente.ps1 -Entrada "video_alfa.mov"
#
# Despues pon  transparent: true  en la obra correspondiente del CONFIG.

param(
    [Parameter(Mandatory = $true)][string]$Entrada,
    [string]$Salida = "overlay.mp4",
    [int]$Crf = 24,
    [switch]$SinAudio
)

$ErrorActionPreference = "Stop"

if (-not (Get-Command ffmpeg -ErrorAction SilentlyContinue)) {
    Write-Host "FFmpeg no esta instalado o no esta en el PATH." -ForegroundColor Red
    Write-Host "Instalalo con:  winget install Gyan.FFmpeg"
    exit 1
}

if (-not (Test-Path $Entrada)) {
    Write-Host "No existe el archivo: $Entrada" -ForegroundColor Red
    exit 1
}

# Comprobacion previa: si no hay canal alfa, la mascara saldria toda blanca
if (Get-Command ffprobe -ErrorAction SilentlyContinue) {
    $fmt = (& ffprobe -v error -select_streams v:0 -show_entries stream=pix_fmt `
                      -of csv=p=0 $Entrada).Trim()
    Write-Host "Formato de pixel de entrada: $fmt"
    if ($fmt -notmatch "a|argb|rgba|abgr|bgra") {
        Write-Host ""
        Write-Host "Este video NO parece tener canal alfa." -ForegroundColor Yellow
        Write-Host "La mascara saldria opaca y no habria transparencia." -ForegroundColor Yellow
        Write-Host "Exporta desde tu editor como MOV ProRes 4444 o WebM VP9 con alfa." -ForegroundColor Yellow
        Write-Host ""
    }
}

$raiz = Split-Path -Parent $PSScriptRoot
$destino = Join-Path $raiz $Salida

Write-Host ""
Write-Host "Generando video de mascara lateral..." -ForegroundColor Cyan
Write-Host "  salida : $destino"
Write-Host ""

$filtro = "[0:v]format=rgba,split=2[c][a];" +
          "[c]format=yuv420p[color];" +
          "[a]alphaextract,format=yuv420p[alpha];" +
          "[color][alpha]hstack=inputs=2[out]"

$argumentos = @(
    "-y", "-i", $Entrada,
    "-filter_complex", $filtro,
    "-map", "[out]",
    "-c:v", "libx264", "-profile:v", "main", "-level", "4.0",
    "-crf", "$Crf", "-preset", "slow", "-pix_fmt", "yuv420p"
)

if ($SinAudio) { $argumentos += "-an" }
else { $argumentos += @("-map", "0:a?", "-c:a", "aac", "-b:a", "96k") }

$argumentos += @("-movflags", "+faststart", $destino)

& ffmpeg @argumentos

if ($LASTEXITCODE -ne 0) {
    Write-Host "FFmpeg fallo." -ForegroundColor Red
    exit 1
}

$mb = [math]::Round((Get-Item $destino).Length / 1MB, 2)
Write-Host ""
Write-Host "Listo: $destino  ($mb MB)" -ForegroundColor Green

if (Get-Command ffprobe -ErrorAction SilentlyContinue) {
    $dim = & ffprobe -v error -select_streams v:0 -show_entries stream=width,height `
                     -of csv=p=0 $destino
    $p = $dim.Trim() -split ","
    if ($p.Count -eq 2 -and [int]$p[1] -ne 0) {
        # El archivo es del doble de ancho; el aspect util es el de UNA mitad
        $aspect = [math]::Round(([double]$p[0] / 2) / [double]$p[1], 4)
        Write-Host ""
        Write-Host "Archivo: $($p[0]) x $($p[1])  (doble ancho, color + mascara)" -ForegroundColor Cyan
        Write-Host "En el CONFIG usa el aspect de UNA mitad:" -ForegroundColor Cyan
        Write-Host "  videoAspect: $aspect" -ForegroundColor Cyan
        Write-Host "  transparent: true" -ForegroundColor Cyan
    }
}

Write-Host ""

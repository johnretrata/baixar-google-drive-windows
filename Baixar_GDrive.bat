<# :
@echo off
chcp 65001 >nul
title Baixar do Google Drive (rclone)
set "SCRIPT_DIR=%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -Command "$linhas = Get-Content -LiteralPath '%~f0' -Encoding UTF8; $idx = [array]::IndexOf($linhas, '#>'); $codigo = $linhas[($idx+1)..($linhas.Count-1)] -join \"`n\"; Invoke-Expression $codigo"
pause
exit /b
#>

Clear-Host
$pastaBase = $env:SCRIPT_DIR.TrimEnd('\')
$dest = Join-Path $pastaBase "EXPORT"
$rcloneLocal = Join-Path $pastaBase "rclone.exe"

# 1. Verifica se o rclone existe na pasta ou no sistema; se nao existir, baixa o executavel portatil
if (Test-Path -LiteralPath $rcloneLocal) {
    Set-Alias -Name rclone -Value $rcloneLocal
} elseif (-not (Get-Command rclone -ErrorAction SilentlyContinue)) {
    Write-Host "O rclone nao foi encontrado. Baixando versao portatil automaticamente..." -ForegroundColor Cyan
    $ProgressPreference = 'SilentlyContinue'
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    $zip = Join-Path $env:TEMP "rclone_win.zip"
    $ext = Join-Path $env:TEMP "rclone_ext"
    Invoke-WebRequest -Uri "https://downloads.rclone.org/rclone-current-windows-amd64.zip" -OutFile $zip
    Expand-Archive -Path $zip -DestinationPath $ext -Force
    $exe = Get-ChildItem -Path $ext -Filter "rclone.exe" -Recurse | Select-Object -First 1
    Copy-Item $exe.FullName $rcloneLocal -Force
    Unblock-File -Path $rcloneLocal
    Remove-Item $zip, $ext -Recurse -Force
    Set-Alias -Name rclone -Value $rcloneLocal
}

# 2. Verifica se a conta Google (gdrive:) ja esta logada neste PC; se nao estiver, abre o navegador
$remotes = rclone listremotes 2>$null
if (-not ($remotes -match "^gdrive:")) {
    Write-Host "Conta Google ainda nao conectada neste PC!" -ForegroundColor Yellow
    Write-Host "Abrindo o navegador para voce fazer login e autorizar..." -ForegroundColor Cyan
    rclone config create gdrive drive scope=drive
    Write-Host "`nLogin concluido com sucesso!`n" -ForegroundColor Green
}

# 3. Cria a pasta EXPORT se nao existir
if (-not (Test-Path -LiteralPath $dest)) {
    New-Item -ItemType Directory -Path $dest -Force | Out-Null
}

$clip = Get-Clipboard
if ($clip -match "(folders|file/d)/([a-zA-Z0-9_-]+)" -or $clip -match "[?&]id=([a-zA-Z0-9_-]+)") {
    $padrao = $clip
    Write-Host "Link do Drive detectado no seu Ctrl+C:`n$padrao`n" -ForegroundColor Green
} else {
    $padrao = ""
}

$url = Read-Host "Cole o link do Drive (ou aperte Enter para usar o link do Ctrl+C)"
if ([string]::IsNullOrWhiteSpace($url)) { $url = $padrao }

# CASO 1: Link direto de um ARQUIVO unico (/file/d/ID ou ?id=ID)
if ($url -match "file/d/([a-zA-Z0-9_-]+)" -or $url -match "[?&]id=([a-zA-Z0-9_-]+)") {
    $id = $matches[1]
    Write-Host "`nBaixando arquivo unico ID [$id] direto para:`n$dest`n" -ForegroundColor Green
    rclone backend copyid "gdrive:" $id "$dest/" -P
    Write-Host "`nDownload concluido com sucesso! Abrindo a pasta..." -ForegroundColor Green
    explorer.exe "$dest"
    exit
}

# CASO 2: Link de uma PASTA (/folders/ID)
if ($url -match "folders/([a-zA-Z0-9_-]+)") {
    $id = $matches[1]
} else {
    $id = $url.Trim()
}

if ($id.Length -lt 15) {
    Write-Host "`nERRO: Link ou ID invalido!" -ForegroundColor Red
    exit
}

Write-Host "`nCarregando lista de arquivos da pasta [$id]..." -ForegroundColor Yellow
$arquivos = rclone lsf "gdrive:" --drive-root-folder-id $id

if (-not $arquivos) {
    Write-Host "Nenhum arquivo encontrado ou erro de acesso." -ForegroundColor Red
    exit
}

Write-Host ">> Uma janela abriu! Selecione nela qual(is) video(s) deseja baixar e clique em OK." -ForegroundColor Cyan

$selecionados = $arquivos | Out-GridView -Title "Digite no topo para filtrar, clique no video e aperte OK (Ctrl+A seleciona tudo)" -OutputMode Multiple

if (-not $selecionados) {
    Write-Host "`nNenhum arquivo selecionado. Operacao cancelada." -ForegroundColor Yellow
    exit
}

foreach ($item in $selecionados) {
    Write-Host "`nBaixando: $item" -ForegroundColor Green
    if ($item.EndsWith("/")) {
        $sub = $item.TrimEnd("/")
        rclone copy "gdrive:$sub" "$dest\$sub" --drive-root-folder-id $id -P --transfers 8
    } else {
        rclone copy "gdrive:$item" "$dest" --drive-root-folder-id $id -P --transfers 8
    }
}

Write-Host "`nDownload concluido na pasta EXPORT! Abrindo a pasta..." -ForegroundColor Green
explorer.exe "$dest"

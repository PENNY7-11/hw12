param(
    [Parameter(Mandatory = $true)]
    [string]$Name
)

$ErrorActionPreference = "Stop"

$ProjectRoot = Split-Path -Parent $PSScriptRoot
$HtmlPath = Join-Path $ProjectRoot "templates\${Name}_visual.html"
$PngDir = Join-Path $ProjectRoot "png"
$OutPng = Join-Path $PngDir "${Name}.png"

if (-not (Test-Path $HtmlPath)) {
    Write-Error "找不到視覺排版檔：$HtmlPath"
    exit 1
}

if (-not (Test-Path $PngDir)) {
    New-Item -ItemType Directory -Path $PngDir | Out-Null
}

$BrowserCandidates = @(
    "C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe",
    "C:\Program Files\Microsoft\Edge\Application\msedge.exe",
    "C:\Program Files\Google\Chrome\Application\chrome.exe",
    "C:\Program Files (x86)\Google\Chrome\Application\chrome.exe"
)

$Browser = $BrowserCandidates | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $Browser) {
    Write-Error "找不到 Microsoft Edge 或 Google Chrome，請確認安裝路徑。"
    exit 1
}

$FileUri = ([System.Uri]$HtmlPath).AbsoluteUri + "?export=1"

Write-Host "使用瀏覽器：$Browser"
Write-Host "來源網址：$FileUri"
Write-Host "輸出檔案：$OutPng"

& $Browser `
    --headless=new `
    --disable-gpu `
    --force-device-scale-factor=1 `
    --window-size=1240,1754 `
    --hide-scrollbars `
    --virtual-time-budget=5000 `
    "--screenshot=$OutPng" `
    $FileUri

if (Test-Path $OutPng) {
    Write-Host "匯出成功：$OutPng"
} else {
    Write-Error "匯出失敗，未產生檔案：$OutPng"
    exit 1
}

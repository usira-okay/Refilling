#requires -Version 5.1
if (-not (. (Join-Path $PSScriptRoot 'Common.ps1') -CallerPath $PSCommandPath)) { return }

Write-Host '透過 WinGet 安裝應用程式'

if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    throw '找不到 WinGet，請先完成第 0 階段，再重新開啟 PowerShell。'
}

$toolsJsonPath = Join-Path $PSScriptRoot 'Winget Package/Tools.json'
if (-not (Test-Path -LiteralPath $toolsJsonPath -PathType Leaf)) {
    throw "找不到套件清單：$toolsJsonPath"
}

Invoke-ExternalCommand -FilePath winget -ArgumentList @(
    'import', '-i', $toolsJsonPath, '--accept-package-agreements', '--accept-source-agreements'
)

Write-Host 'Visual Studio Build Tools'

# Rust 的 MSVC 工具鏈需要連結器與 Windows SDK，推薦元件會一併安裝。
Invoke-ExternalCommand -FilePath winget -ArgumentList @(
    'install', '--id', 'Microsoft.VisualStudio.BuildTools', '--exact', '--source', 'winget',
    '--override', '--wait --passive --add Microsoft.VisualStudio.Workload.VCTools --includeRecommended',
    '--accept-package-agreements', '--accept-source-agreements'
)

Pause

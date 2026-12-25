#requires -Version 5.1
if (-not (. (Join-Path $PSScriptRoot 'Common.ps1') -CallerPath $PSCommandPath -SkipAdminCheck)) { return }

if (-not (Get-Command fnm -ErrorAction SilentlyContinue)) {
    throw 'fnm 未安裝，請先執行第 2 階段安裝 fnm，再重新開啟一般權限的 PowerShell。'
}

Write-Host '透過 fnm 安裝並設定最新 LTS 版 Node.js'
Invoke-ExternalCommand -FilePath fnm -ArgumentList @('install', '--lts')
Invoke-ExternalCommand -FilePath fnm -ArgumentList @('default', 'lts-latest')

$fnmEnvJson = (Invoke-ExternalCommand -FilePath fnm -ArgumentList @('env', '--json')) -join "`n"
$fnmEnv = $fnmEnvJson | ConvertFrom-Json
try {
    if ([string]::IsNullOrWhiteSpace($fnmEnv.FNM_DIR)) {
        throw '無法從 fnm env --json 取得 FNM_DIR。'
    }
    $defaultAliasPath = Join-Path $fnmEnv.FNM_DIR 'aliases\default'
    $nodeExecutablePath = Join-Path $defaultAliasPath 'node.exe'
    if (-not (Test-Path -LiteralPath $nodeExecutablePath -PathType Leaf)) {
        throw "找不到 fnm 預設 Node.js 執行檔：$nodeExecutablePath"
    }
    Add-RefillingUserPathEntry -PathEntry $defaultAliasPath
} finally {
    if (-not [string]::IsNullOrWhiteSpace($fnmEnv.FNM_MULTISHELL_PATH) -and
        (Test-Path -LiteralPath $fnmEnv.FNM_MULTISHELL_PATH)) {
        [System.IO.Directory]::Delete($fnmEnv.FNM_MULTISHELL_PATH)
    }
}

Write-Host 'Node.js LTS 已設為預設並寫入使用者 PATH。請重新開啟一般權限的 PowerShell 後繼續第 5 階段。' -ForegroundColor Green
Pause

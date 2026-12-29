<#
.SYNOPSIS
    下载 SummerTTS 运行所需的模型文件到 models/ 目录。

.DESCRIPTION
    模型文件共约 375 MB，不随仓库分发，存放在 GitHub Release 附件中。
    已存在且 SHA256 校验通过的文件会被跳过，可重复执行。

.PARAMETER Tag
    Release 标签，默认 v1.0.0。

.PARAMETER BaseUrl
    自定义下载地址前缀，默认指向本项目 Release。
    GitHub 直连受限时可换用镜像。

.PARAMETER Dest
    输出目录，默认为仓库根目录下的 models/。

.PARAMETER Proxy
    下载使用的代理，例如 http://127.0.0.1:7890。

.PARAMETER Force
    即使文件已存在且校验通过也重新下载。

.EXAMPLE
    pwsh -File scripts/get_models.ps1

.EXAMPLE
    pwsh -File scripts/get_models.ps1 -Proxy http://127.0.0.1:7890
#>
[CmdletBinding()]
param(
    [string]$Tag     = 'v1.0.0',
    [string]$BaseUrl = '',
    [string]$Dest    = '',
    [string]$Proxy   = '',
    [switch]$Force
)

$ErrorActionPreference = 'Stop'

$Repo = 'yongwang-hub/summer-tts'
if (-not $BaseUrl) { $BaseUrl = "https://github.com/$Repo/releases/download/$Tag" }
if (-not $Dest)    { $Dest    = Join-Path (Split-Path -Parent $PSScriptRoot) 'models' }

$Models = @(
    @{ Name = 'multi_speakers.bin';             Sha256 = '15d24b35a7f2f8ecb94eae82e911e8f9c49d62fc54766e9d99b5f3def5189b9d' }
    @{ Name = 'single_speaker_mid.bin';         Sha256 = 'dcc8d8c573cb1bace38dd5e992304a4f5dca8f1fab7beac7ef521ba72c6068b5' }
    @{ Name = 'single_speaker_fast.bin';        Sha256 = '87b774813258a3636b3f1d9adddd3652ede503b4e8f4eb3c39065cba2a4951c4' }
    @{ Name = 'single_speaker_english.bin';     Sha256 = '2c08f863bd9b9fba638d8996d8f8ac1d9ddf13c91db46a682946212e1bba611b' }
    @{ Name = 'single_speaker_english_fast.bin'; Sha256 = '1370b4ea3f13a20e7579ebf5d452dfdd0719aa14827b4af9e88c53be3417f6ba' }
)

function Get-RemoteFile {
    param([string]$Url, [string]$OutFile)

    if (Get-Command curl.exe -ErrorAction SilentlyContinue) {
        $cargs = @('-fL', '--retry', '3', '--retry-delay', '2', '-o', $OutFile)
        if ($Proxy) { $cargs += @('--proxy', $Proxy) }
        $cargs += $Url
        & curl.exe @cargs
        if ($LASTEXITCODE -ne 0) { throw "下载失败（curl 退出码 $LASTEXITCODE）：检查网络，或用 -Proxy 指定代理" }
    }
    else {
        $p = @{ Uri = $Url; OutFile = $OutFile; UseBasicParsing = $true }
        if ($Proxy) { $p['Proxy'] = $Proxy }
        Invoke-WebRequest @p
    }
}

New-Item -ItemType Directory -Force -Path $Dest | Out-Null

foreach ($m in $Models) {
    $out = Join-Path $Dest $m.Name

    if ((Test-Path -LiteralPath $out) -and -not $Force) {
        $hash = (Get-FileHash -LiteralPath $out -Algorithm SHA256).Hash.ToLower()
        if ($hash -eq $m.Sha256) {
            Write-Host ("skip   {0}" -f $m.Name)
            continue
        }
        Write-Warning ("{0} 已存在但校验不一致，重新下载" -f $m.Name)
    }

    Write-Host ("get    {0}" -f $m.Name)
    $tmp = "$out.part"
    Get-RemoteFile -Url "$BaseUrl/$($m.Name)" -OutFile $tmp

    $hash = (Get-FileHash -LiteralPath $tmp -Algorithm SHA256).Hash.ToLower()
    if ($hash -ne $m.Sha256) {
        Remove-Item -LiteralPath $tmp -Force
        throw ("{0} 校验失败：期望 {1}，实际 {2}" -f $m.Name, $m.Sha256, $hash)
    }

    Move-Item -LiteralPath $tmp -Destination $out -Force
    Write-Host ("ok     {0}" -f $m.Name)
}

Write-Host ("模型已就绪：{0}" -f (Resolve-Path -LiteralPath $Dest).Path)

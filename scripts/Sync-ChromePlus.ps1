[CmdletBinding(DefaultParameterSetName = 'Browser')]
param(
    [Parameter(Mandatory, ParameterSetName = 'Browser')]
    [string]$BrowserDir,
    [Parameter(Mandatory, ParameterSetName = 'Browser')]
    [string]$PersistDir,
    [Parameter(Mandatory, ParameterSetName = 'ChromePlus')]
    [string]$ChromePlusDir,
    [Parameter(Mandatory)]
    [string]$Architecture,
    [switch]$GlobalInstall
)

$ErrorActionPreference = 'Stop'

function Set-ChromePlusFiles([string]$SourceDir, [string]$TargetDir, [string]$DataRoot) {
    $template = Join-Path $SourceDir 'App\chrome++.ini'
    $sourceDll = Join-Path $SourceDir 'App\version.dll'
    $targetDll = Join-Path $TargetDir 'version.dll'
    $targetIni = Join-Path $TargetDir 'chrome++.ini'
    $iniExists = Test-Path -LiteralPath $targetIni -PathType Leaf
    $iniSource = if ($iniExists) { $targetIni } else { $template }
    $ini = Get-Content -LiteralPath $iniSource -Raw
    $directories = @{ data_dir = 'User Data'; cache_dir = 'User Cache' }
    $currentDir = Join-Path (Split-Path -Parent $TargetDir) 'current'
    $updatedIni = [regex]::Replace($ini, '(?im)^(data_dir|cache_dir)[ \t]*=([^\r\n]*)', {
        param($match)
        $key = $match.Groups[1].Value
        $directory = $directories[$key]
        $value = $match.Groups[2].Value.Trim().Trim('"')
        $scoopDefaults = '{{DATA_DIR}}', '{{CACHE_DIR}}', (Join-Path $TargetDir $directory), (Join-Path $currentDir $directory)
        if (!$iniExists -or $value -in $scoopDefaults) {
            return '{0}="{1}"' -f $key, (Join-Path $DataRoot $directory)
        }
        return $match.Value
    })
    if (!$iniExists -or $updatedIni -cne $ini) {
        Set-Content -LiteralPath $targetIni -Value $updatedIni -Encoding Unicode -NoNewline
    }

    $dllExists = Test-Path -LiteralPath $targetDll -PathType Leaf
    if ($dllExists -and (Get-FileHash -LiteralPath $sourceDll).Hash -eq (Get-FileHash -LiteralPath $targetDll).Hash) {
        return
    }

    $stagedDll = Join-Path $TargetDir ("version.dll.{0}.tmp" -f [guid]::NewGuid())
    try {
        Copy-Item -LiteralPath $sourceDll -Destination $stagedDll
        if ($dllExists) {
            [System.IO.File]::Replace($stagedDll, $targetDll, [NullString]::Value)
        } else {
            [System.IO.File]::Move($stagedDll, $targetDll)
        }
        Write-Host "Synced Chrome++ to $TargetDir."
    } finally {
        if (Test-Path -LiteralPath $stagedDll -PathType Leaf) {
            Remove-Item -LiteralPath $stagedDll
        }
    }
}

if ($PSCmdlet.ParameterSetName -eq 'Browser') {
    $pluginGlobal = $GlobalInstall.IsPresent
    $pluginVersion = Select-CurrentVersion -AppName chromeplus -Global:$pluginGlobal
    if (!$pluginVersion -and !$pluginGlobal) {
        $pluginGlobal = $true
        $pluginVersion = Select-CurrentVersion -AppName chromeplus -Global
    }
    if (!$pluginVersion -or (install_info chromeplus $pluginVersion $pluginGlobal).architecture -ne $Architecture) {
        Write-Warning "No Chrome++ installation for architecture '$Architecture' is available for $BrowserDir."
        return
    }
    Set-ChromePlusFiles (versiondir chromeplus $pluginVersion $pluginGlobal) $BrowserDir $PersistDir
    return
}

$scopes = @($GlobalInstall.IsPresent)
if ($GlobalInstall -and !(Select-CurrentVersion -AppName chromeplus)) {
    $scopes += $false
}
foreach ($browserGlobal in $scopes) {
    foreach ($browser in 'chrome', 'chrome-beta', 'chrome-canary') {
        $browserVersion = Select-CurrentVersion -AppName $browser -Global:$browserGlobal
        if (!$browserVersion) { continue }

        $browserManifest = installed_manifest $browser $browserVersion $browserGlobal
        if ('pscoop/chromeplus' -notin @($browserManifest.depends)) { continue }

        $targetDir = versiondir $browser $browserVersion $browserGlobal
        $browserArchitecture = (install_info $browser $browserVersion $browserGlobal).architecture
        if ($browserArchitecture -ne $Architecture) {
            Write-Warning "Skipped Chrome++ sync for $browser ($browserArchitecture) at $targetDir. Plugin architecture is $Architecture."
            continue
        }
        if (!(Test-Path -LiteralPath (Join-Path $targetDir 'chrome.exe') -PathType Leaf)) { continue }

        try {
            Set-ChromePlusFiles $ChromePlusDir $targetDir (persistdir $browser $browserGlobal)
        } catch {
            $scopeArg = if ($GlobalInstall) { ' --global' } else { '' }
            Write-Warning "Chrome++ sync failed for $browser at $targetDir. $($_.Exception.Message) Close the browser if it is running and retry with 'scoop update chromeplus --force$scopeArg'."
        }
    }
}

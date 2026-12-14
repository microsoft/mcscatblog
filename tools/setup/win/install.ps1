$rubyPackageId = 'RubyInstallerTeam.RubyWithDevKit.3.2'
$wingetNoPackageFoundExitCode = -1978335212

$wingetCommand = Get-Command winget -ErrorAction SilentlyContinue
if (-not $wingetCommand) {
    throw 'WinGet is not installed. Install it from https://aka.ms/getwinget and re-run this script.'
}

$wingetOutput = & $wingetCommand.Source list --id $rubyPackageId --exact 2>&1
$wingetExitCode = $LASTEXITCODE
$packageIdPattern = '(?<![\w.-])' + [regex]::Escape($rubyPackageId) + '(?![\w.-])'
$rubyInstalled = $wingetExitCode -eq 0 -and (($wingetOutput -join "`n") -match $packageIdPattern)

if (-not $rubyInstalled) {
    if ($wingetExitCode -ne 0 -and $wingetExitCode -ne $wingetNoPackageFoundExitCode) {
        throw "WinGet failed to check for '$rubyPackageId' (exit code $wingetExitCode).`n$wingetOutput"
    }

    Write-Host "Installing Ruby with WinGet ($rubyPackageId)..."
    & $wingetCommand.Source install --id $rubyPackageId --exact --source winget --accept-source-agreements --accept-package-agreements
    if ($LASTEXITCODE -ne 0) {
        throw "WinGet failed to install '$rubyPackageId' (exit code $LASTEXITCODE)."
    }

    $wingetOutput = & $wingetCommand.Source list --id $rubyPackageId --exact 2>&1
    $wingetExitCode = $LASTEXITCODE
    $rubyInstalled = $wingetExitCode -eq 0 -and (($wingetOutput -join "`n") -match $packageIdPattern)
    if (-not $rubyInstalled) {
        throw "WinGet reported success, but does not list '$rubyPackageId' as installed."
    }
} else {
    Write-Host "Validated WinGet package: $rubyPackageId"
}

$pathEntries = @()
$pathEntries += $env:Path -split ';'
$pathEntries += [Environment]::GetEnvironmentVariable('Path', 'Machine') -split ';'
$pathEntries += [Environment]::GetEnvironmentVariable('Path', 'User') -split ';'
$env:Path = ($pathEntries | Where-Object { $_ } | Select-Object -Unique) -join ';'

$rubyCommand = Get-Command ruby.exe -ErrorAction SilentlyContinue
if (-not $rubyCommand) {
    throw "WinGet lists '$rubyPackageId', but ruby.exe is not on PATH. Restart PowerShell or repair the Ruby installation, then re-run this script."
}

$rubyVersion = & $rubyCommand.Source --version
if ($LASTEXITCODE -ne 0 -or ($rubyVersion -join ' ') -notmatch '^ruby 3\.2\.') {
    throw "Expected Ruby 3.2 at '$($rubyCommand.Source)', but got '$rubyVersion'."
}

$rubyBin = Split-Path -Parent $rubyCommand.Source
$env:Path = "$rubyBin;$env:Path"
Write-Host "Validated Ruby 3.2 at $($rubyCommand.Source)."

$gemCommand = Get-Command gem -ErrorAction SilentlyContinue
if (-not $gemCommand) {
    throw "Ruby was found at '$($rubyCommand.Source)', but gem is not on PATH."
}

$bundlerStatus = & $gemCommand.Source list bundler -i
if ($LASTEXITCODE -ne 0) {
    throw "Could not check Bundler using '$($gemCommand.Source)' (exit code $LASTEXITCODE)."
}
$bundlerStatus = ($bundlerStatus -join '').Trim()

if ($bundlerStatus -eq 'false') {
    Write-Host 'Installing Bundler...'
    & $gemCommand.Source install bundler --no-document
    if ($LASTEXITCODE -ne 0) {
        throw "Bundler installation failed (exit code $LASTEXITCODE)."
    }

    $bundlerStatus = & $gemCommand.Source list bundler -i
    if ($LASTEXITCODE -ne 0) {
        throw "Could not verify Bundler installation (exit code $LASTEXITCODE)."
    }
    $bundlerStatus = ($bundlerStatus -join '').Trim()
}

if ($bundlerStatus -ne 'true') {
    throw "Bundler verification returned '$bundlerStatus'; expected 'true'."
}
Write-Host 'Validated Bundler installation.'

$bundleCommand = Get-Command bundle -ErrorAction SilentlyContinue
if (-not $bundleCommand) {
    throw 'Bundler is installed, but bundle is not on PATH.'
}

Write-Host 'Running bundle install...'
& $bundleCommand.Source install --quiet
if ($LASTEXITCODE -ne 0) {
    throw "bundle install failed (exit code $LASTEXITCODE)."
}
Write-Host 'Bundle install completed.'

# Native PowerShell. Install as the signed-in user.
[CmdletBinding()]
param(
    [ValidateSet('Status','Install','Open')][string]$Action='Install',
    [switch]$NoOpen
)
Set-StrictMode -Version Latest
$ErrorActionPreference='Stop'
$root = Split-Path -Parent $PSScriptRoot
$release = Get-Content -LiteralPath (Join-Path $root 'release.json') -Raw | ConvertFrom-Json
$version = $release.windows.version
if ($version -notmatch '^\d+\.\d+\.\d+$') { throw 'Invalid release version.' }
$exe = 'TritonAI Dictation.exe'
function Assert-DictationFiles([string]$Folder, $Files = $release.windows.files) {
    if (-not (Test-Path -LiteralPath $Folder -PathType Container)) { throw 'Dictation folder is missing.' }
    $items = @(Get-ChildItem -Force -LiteralPath $Folder)
    $expected = @($Files.psobject.Properties)
    if ($items.Count -ne $expected.Count) { throw 'The app folder contains unexpected files. No changes made.' }
    foreach ($item in @((Get-Item -LiteralPath $Folder)) + $items) {
        if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) { throw 'Unexpected link in the app folder.' }
    }
    foreach ($entry in $expected) {
        $file = Join-Path $Folder $entry.Name
        if (-not (Test-Path -LiteralPath $file -PathType Leaf) -or
            (Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash -ne $entry.Value) {
            throw 'File verification failed. Existing installations are left untouched.'
        }
    }
}
function Get-DictationVersion([string]$Folder) {
    foreach ($item in @($release.windows) + @($release.windows.previous)) {
        try { Assert-DictationFiles $Folder $item.files; return $item.version } catch { continue }
    }
    throw 'Unrecognized installation. Existing files are unchanged.'
}
function Install-DictationFiles([string]$Parent,[string]$Archive,[string]$Previous = '') {
    $folder = Join-Path $Parent 'TritonAI Dictation'
    if (!$Previous -and (Test-Path -LiteralPath $folder)) { throw 'Installation already exists.' }
    $stage = Join-Path $Parent ('.dictation-stage-' + [guid]::NewGuid().ToString('N'))
    [void][IO.Directory]::CreateDirectory($stage)
    try {
        $zip = Join-Path $stage 'payload.zip'
        if ($Archive) {
            Copy-Item -LiteralPath $Archive -Destination $zip
        } else {
            if ($env:TRITONAI_INSTALL_OFFLINE -eq '1') { throw 'No local package. Network installation is disabled.' }
            if ($release.windows.sha256 -notmatch '^[0-9a-f]{64}$') { throw 'Invalid package fingerprint.' }
            $url = "https://github.com/bpollak/tritonai-dictation/releases/download/v$version/TritonAI-Dictation-Windows-x64.zip"
            Write-Output "Downloading the Windows x64 package for v$version from GitHub."
            Invoke-WebRequest -UseBasicParsing -Uri $url -MaximumRedirection 5 -TimeoutSec 180 -OutFile $zip
        }
        if ((Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash -ne $release.windows.sha256) {
            throw 'Package checksum mismatch. Nothing installed.'
        }
        $expanded = Join-Path $stage 'expanded'
        Expand-Archive -LiteralPath $zip -DestinationPath $expanded
        $src = Join-Path $expanded 'Windows'
        Assert-DictationFiles $src
        $backup = $null
        if ($Previous) {
            if ((Get-DictationVersion $folder) -ne $Previous -or $Previous -eq $version) { throw 'Installation changed.' }
            if (Get-Process -Name 'TritonAI Dictation' -ErrorAction SilentlyContinue) { throw 'Finish recording and quit Dictation before updating.' }
            $backup = Join-Path $Parent ('.tritonai-backup-' + $Previous + '-' + [guid]::NewGuid().ToString('N'))
            [IO.Directory]::Move($folder,$backup)
            Write-Output "Previous installation saved at $backup"
        }
        try {
            [IO.Directory]::Move($src,$folder)
            Assert-DictationFiles $folder
        } catch {
            if ($backup -and !(Test-Path -LiteralPath $folder)) { [IO.Directory]::Move($backup,$folder) }
            throw
        }
    } finally {
        if (Test-Path -LiteralPath $stage) { Remove-Item -LiteralPath $stage -Recurse -Force }
    }
}
if ($env:OS -ne 'Windows_NT' -or -not [Environment]::Is64BitOperatingSystem) { throw 'Requires 64-bit Windows.' }
$local = [Environment]::GetFolderPath('LocalApplicationData')
$parent = Join-Path $local 'Programs'
$folder = Join-Path $parent 'TritonAI Dictation'
$executable = Join-Path $folder $exe
$installed = ''
if (Test-Path -LiteralPath $folder) { $installed = Get-DictationVersion $folder }
if ($installed -and ($installed -eq $version -or $Action -ne 'Install')) {
    Write-Output "Verified TritonAI Dictation $installed."
    if ($installed -ne $version) { Write-Output "Update available to $version." }
} else {
    if ($Action -ne 'Install') { throw 'TritonAI Dictation is not installed for this user.' }
    $name = 'TritonAI Dictation - Windows x64.zip'
    $options = @(
        (Join-Path (Split-Path -Parent $root) "packages\$name"),
        (Join-Path $local "TritonAI Dictation Installer\$version\$name")
    )
    $archive = $options | Where-Object { Test-Path -LiteralPath $_ -PathType Leaf } | Select-Object -First 1
    Install-DictationFiles $parent $archive $installed
    Write-Output "Installed and verified TritonAI Dictation $version in $folder."
}
if ($Action -eq 'Install') {
    $shortcut = Join-Path ([Environment]::GetFolderPath('Programs')) 'TritonAI Dictation.lnk'
    if (-not (Test-Path -LiteralPath $shortcut)) {
        try {
            $link = (New-Object -ComObject WScript.Shell).CreateShortcut($shortcut)
            $link.TargetPath = $executable
            $link.WorkingDirectory = $folder
            $link.Save()
        } catch { Write-Warning "Could not create Start menu shortcut. Launch $executable manually." }
    }
}
if ($Action -ne 'Status' -and -not $NoOpen) {
    Start-Process -FilePath $executable -WorkingDirectory $folder
    Write-Output 'Requested launch of the standalone app.'
}

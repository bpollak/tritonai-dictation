# Native PowerShell. Install as the signed-in user.
[CmdletBinding()]
param(
    [ValidateSet('Status','Install','Open')][string]$Action='Install',
    [switch]$NoOpen,
    [switch]$NoKey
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
# Give Dictation the signed-in user's own TritonAI key from the Harness session.
# The key is read only from this process's environment and is never printed,
# logged or passed as an argument. It goes to the same Windows Credential
# Manager entry Dictation uses for a key entered in the app. An existing saved
# key and an explicit Disconnect are left unchanged. A problem here never fails
# the install: the user can still choose Connect in Dictation.
function Set-DictationKey(
    [string]$Target = 'campus-gateway.edu.ucsd.tritonai.dictation.preview',
    [string]$Config = (Join-Path ([Environment]::GetFolderPath('ApplicationData')) 'edu.ucsd.tritonai.dictation.preview')
) {
    $key = $env:TRITONAI_API_KEY
    if (-not $key) { $key = $env:TRITONAI_ONPREM_API_KEY }
    if (-not $key) { return 'No Harness TritonAI key in this session. Choose Connect in Dictation if it asks.' }
    if ($key.Length -gt 1024 -or $key -cnotmatch '^[\x21-\x7E]+$') {
        return 'The Harness TritonAI key could not be reused. Choose Connect in Dictation.'
    }
    $connection = Join-Path $Config 'connection.json'
    $choice = ''
    if (Test-Path -LiteralPath $connection -PathType Leaf) {
        $choice = (Get-Content -LiteralPath $connection -Raw -ErrorAction SilentlyContinue)
        if ($null -eq $choice) { $choice = '' }
        $choice = $choice.Trim()
    }
    if ($choice -eq '"off"') { return 'Dictation was disconnected on purpose. Choose Connect in Dictation to use a key.' }
    try {
        if (-not ('TritonAI.DictationCredential' -as [type])) {
            Add-Type -Namespace TritonAI -Name DictationCredential -MemberDefinition @'
[System.Runtime.InteropServices.StructLayout(System.Runtime.InteropServices.LayoutKind.Sequential, CharSet = System.Runtime.InteropServices.CharSet.Unicode)]
public struct Credential {
    public int Flags; public int Type; public string TargetName; public string Comment;
    public long LastWritten; public int CredentialBlobSize; public System.IntPtr CredentialBlob;
    public int Persist; public int AttributeCount; public System.IntPtr Attributes;
    public string TargetAlias; public string UserName;
}
[System.Runtime.InteropServices.DllImport("advapi32.dll", EntryPoint = "CredReadW", CharSet = System.Runtime.InteropServices.CharSet.Unicode, SetLastError = true)]
public static extern bool Read(string target, int type, int flags, out System.IntPtr credential);
[System.Runtime.InteropServices.DllImport("advapi32.dll", EntryPoint = "CredWriteW", CharSet = System.Runtime.InteropServices.CharSet.Unicode, SetLastError = true)]
public static extern bool Write(ref Credential credential, int flags);
[System.Runtime.InteropServices.DllImport("advapi32.dll", EntryPoint = "CredFree")]
public static extern void Free(System.IntPtr buffer);
'@
        }
        $existing = [IntPtr]::Zero
        if ([TritonAI.DictationCredential]::Read($Target, 1, 0, [ref]$existing)) {
            [TritonAI.DictationCredential]::Free($existing)
            if (-not $choice) {
                [void][IO.Directory]::CreateDirectory($Config)
                [IO.File]::WriteAllText($connection, '"native"')
            }
            return 'Dictation already has a saved TritonAI key. Left unchanged.'
        }
        # Dictation reads this entry as UTF-16, like any key saved in the app.
        $bytes = [Text.Encoding]::Unicode.GetBytes($key)
        $blob = [Runtime.InteropServices.Marshal]::AllocHGlobal($bytes.Length)
        try {
            [Runtime.InteropServices.Marshal]::Copy($bytes, 0, $blob, $bytes.Length)
            $entry = New-Object TritonAI.DictationCredential+Credential
            $entry.Type = 1
            $entry.TargetName = $Target
            $entry.UserName = 'campus-gateway'
            $entry.Comment = 'Saved by the TritonAI Dictation installer'
            $entry.CredentialBlobSize = $bytes.Length
            $entry.CredentialBlob = $blob
            $entry.Persist = 3
            if (-not [TritonAI.DictationCredential]::Write([ref]$entry, 0)) { throw 'write' }
        } finally {
            [Runtime.InteropServices.Marshal]::Copy((New-Object byte[] $bytes.Length), 0, $blob, $bytes.Length)
            [Runtime.InteropServices.Marshal]::FreeHGlobal($blob)
            [Array]::Clear($bytes, 0, $bytes.Length)
        }
        if (-not $choice) {
            [void][IO.Directory]::CreateDirectory($Config)
            [IO.File]::WriteAllText($connection, '"native"')
        }
        $note = 'Dictation will connect with your own TritonAI key from Harness. It is saved in Windows Credential Manager.'
        if (Get-Process -Name 'TritonAI Dictation' -ErrorAction SilentlyContinue) { $note += ' Quit and reopen Dictation to connect.' }
        return $note
    } catch {
        return 'The Harness TritonAI key could not be saved. Choose Connect in Dictation.'
    } finally {
        $key = $null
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
if ($Action -ne 'Status' -and -not $NoKey) { Write-Output (Set-DictationKey) }
if ($Action -ne 'Status' -and -not $NoOpen) {
    Start-Process -FilePath $executable -WorkingDirectory $folder
    Write-Output 'Requested launch of the standalone app.'
}

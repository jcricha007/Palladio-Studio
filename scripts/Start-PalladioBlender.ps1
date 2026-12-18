[CmdletBinding()]
param(
    [ValidateSet('Install','Serve','Launch','Doctor','ClientConfig')]
    [string]$Mode = 'Doctor',
    [string]$BlenderPath = "$env:ProgramFiles\Blender Foundation\Blender 5.3\blender.exe",
    [ValidateRange(0,2147483647)][int]$BlenderPid = 0
)
$ErrorActionPreference = 'Stop'
$version = '0.6.0'
$stem = 'rust-blender-mcp-x86_64-pc-windows-msvc'
$root = Join-Path $env:LOCALAPPDATA "Palladio Studio\Tools\rust-blender-mcp\$version"
$release = Join-Path $root 'release'
$folder = Join-Path $release $stem
$server = Join-Path $folder 'rust-blender-mcp.exe'
$bridge = Join-Path $folder 'bmcp_bridge.dll'
$exeHash = 'B6FB86D905CC464381E8B02DBF4CDD368C798CB321574DEE01BA43DCC170AE89'
$dllHash = '0364CFBE66F77B350799388B9E25340D2D9E579A315B1C990AE7B867AD27945C'
$zipHash = 'FD6F2D98D7C35DF77E82A8ADF676139DEB606B3ACB1335A458F166E59DFC4937'

function Confirm-Hash([string]$Path, [string]$Expected) {
    if (-not [IO.File]::Exists($Path)) { throw "Missing file: $Path. Run Install first." }
    $stream = [IO.File]::OpenRead($Path)
    $sha = [Security.Cryptography.SHA256]::Create()
    try { $actual = [BitConverter]::ToString($sha.ComputeHash($stream)).Replace('-', '') }
    finally { $sha.Dispose(); $stream.Dispose() }
    if ($actual -ne $Expected) { throw "Unexpected file digest: $Path. Move the invalid release folder aside first." }
}

if ($Mode -eq 'Install' -and -not (Test-Path -LiteralPath $release)) {
    [void](New-Item -ItemType Directory -Path $root -Force)
    $stage = Join-Path $root ('install-' + [guid]::NewGuid().ToString('N'))
    [void](New-Item -ItemType Directory -Path $stage)
    $zip = Join-Path $stage "$stem.zip"
    $expanded = Join-Path $stage 'expanded'
    $url = "https://github.com/EL4CTEO/rust-blender-mcp/releases/download/v$version/$stem.zip"
    Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $zip
    Confirm-Hash $zip $zipHash
    Expand-Archive -LiteralPath $zip -DestinationPath $expanded
    Confirm-Hash (Join-Path $expanded "$stem\rust-blender-mcp.exe") $exeHash
    Confirm-Hash (Join-Path $expanded "$stem\bmcp_bridge.dll") $dllHash
    [IO.Directory]::Move($expanded, $release)
    Remove-Item -LiteralPath $zip
    Remove-Item -LiteralPath $stage
}
Confirm-Hash $server $exeHash
Confirm-Hash $bridge $dllHash
if ($Mode -eq 'Install') { "Verified Rust Blender MCP $version in $folder"; return }
if (-not (Test-Path -LiteralPath $BlenderPath -PathType Leaf)) {
    throw 'Blender 5.3 was not found at the default path. Pass -BlenderPath with the full path to blender.exe.'
}
$BlenderPath = (Resolve-Path -LiteralPath $BlenderPath).ProviderPath

if ($Mode -eq 'ClientConfig') {
    $clientArgs = @('-NoProfile','-File',$PSCommandPath,'-Mode','Serve','-BlenderPath',$BlenderPath)
    if ($BlenderPid) { $clientArgs += @('-BlenderPid',"$BlenderPid") }
    @{ mcpServers = @{ palladio_blender = @{ command = (Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'); args = $clientArgs } } } | ConvertTo-Json -Depth 6
    return
}
if ($Mode -eq 'Launch' -and $BlenderPid) { throw 'Launch creates a new Blender process; omit -BlenderPid.' }
$serverArgs = @('--read-only','--exec','off','--factory-startup','--blender',$BlenderPath)
if ($BlenderPid) { $serverArgs += @('--pid',"$BlenderPid") }
$serverArgs += $Mode.ToLowerInvariant()
$envBefore = @(Get-ChildItem Env: | Where-Object Name -like 'BMCP_*')
try {
    foreach ($entry in $envBefore) { [Environment]::SetEnvironmentVariable($entry.Name, $null, 'Process') }
    & $server @serverArgs
    if ($LASTEXITCODE -ne 0) { throw "Rust Blender MCP $Mode exited with code $LASTEXITCODE." }
} finally {
    foreach ($entry in $envBefore) { [Environment]::SetEnvironmentVariable($entry.Name, $entry.Value, 'Process') }
}

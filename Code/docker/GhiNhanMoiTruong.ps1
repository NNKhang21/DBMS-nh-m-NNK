param(
    [Parameter(Mandatory = $true)]
    [string]$TenContainer,
    [Parameter(Mandatory = $true)]
    [string]$TepKetQua
)

$ErrorActionPreference = 'Stop'

function Run-DockerReadOnly {
    param([string[]]$DockerArgs)
    $ketQua = & docker @DockerArgs 2>&1
    if ($LASTEXITCODE -ne 0) {
        throw ($ketQua -join [Environment]::NewLine)
    }
    return $ketQua
}

$ketQuaMoiTruong = @()
$ketQuaMoiTruong += ('Thoi diem: ' + (Get-Date -Format o))
$ketQuaMoiTruong += 'Docker version'
$ketQuaMoiTruong += Run-DockerReadOnly -DockerArgs @('version')
$ketQuaMoiTruong += 'Docker Compose version'
$ketQuaMoiTruong += Run-DockerReadOnly -DockerArgs @('compose', 'version')
$ketQuaMoiTruong += 'Container name, configured image and actual image id'
$ketQuaMoiTruong += Run-DockerReadOnly -DockerArgs @(
    'inspect', '--format', '{{.Name}} | {{.Config.Image}} | {{.Image}}', $TenContainer
)
$ketQuaMoiTruong += 'Ports'
$ketQuaMoiTruong += Run-DockerReadOnly -DockerArgs @(
    'inspect', '--format', '{{json .NetworkSettings.Ports}}', $TenContainer
)
$ketQuaMoiTruong += 'Mounts'
$ketQuaMoiTruong += Run-DockerReadOnly -DockerArgs @(
    'inspect', '--format', '{{json .Mounts}}', $TenContainer
)

# Chỉ lấy các trường cần thiết; không xuất Config.Env chứa mật khẩu.
$ketQuaMoiTruong | Set-Content -LiteralPath $TepKetQua -Encoding UTF8
Write-Output ('Da luu thong tin thuc te vao: ' + $TepKetQua)

<#
.SYNOPSIS
    Collects hardware, OS, network, and monitor inventory from a Windows workstation and exports it to CSV.
.PARAMETER OutputDir
    Directory where the CSV report will be saved. Defaults to the current folder.
#>
[CmdletBinding()]
param (
    [string]$OutputDir = "."
)

$computer = $env:COMPUTERNAME
$os       = Get-CimInstance -ClassName Win32_OperatingSystem
$bios     = Get-CimInstance -ClassName Win32_BIOS
$cpu      = Get-CimInstance -ClassName Win32_Processor | Select-Object -First 1
$ramGB    = [math]::Round((Get-CimInstance -ClassName Win32_ComputerSystem).TotalPhysicalMemory / 1GB, 2)
$disk     = Get-CimInstance -ClassName Win32_LogicalDisk -Filter "DeviceID='C:'"
$diskFree = if ($disk) { [math]::Round($disk.FreeSpace / 1GB, 2) } else { "N/A" }

$adapter = Get-NetAdapter | Where-Object { $_.Status -eq "Up" } | Select-Object -First 1
$ipv4    = if ($adapter) {
    (Get-NetIPAddress -InterfaceIndex $adapter.ifIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue).IPAddress -join ", "
} else { "Disconnected" }

$monitors = try {
    $monList = Get-CimInstance -Namespace root\wmi -ClassName WmiMonitorID -ErrorAction Stop | ForEach-Object {
        $model  = ($_.UserFriendlyName | Where-Object { $_ -ne 0 } | ForEach-Object { [char]$_ }) -join ""
        $serial = ($_.SerialNumberID   | Where-Object { $_ -ne 0 } | ForEach-Object { [char]$_ }) -join ""
        if ($model -or $serial) { "$model ($serial)" }
    }
    if ($monList) { $monList -join " | " } else { "EDID unavailable" }
} catch {
    "EDID unavailable"
}

$report = [PSCustomObject]@{
    Timestamp      = (Get-Date -Format "yyyy-MM-dd HH:mm:ss")
    Hostname       = $computer
    OS             = $os.Caption
    BIOS_Serial    = $bios.SerialNumber
    CPU            = $cpu.Name.Trim()
    RAM_GB         = $ramGB
    Free_C_GB      = $diskFree
    Active_Adapter = if ($adapter) { $adapter.Name } else { "None" }
    MAC_Address    = if ($adapter) { $adapter.MacAddress } else { "N/A" }
    IPv4_Address   = $ipv4
    Monitors       = $monitors
}

$report | Format-List

if (-not (Test-Path $OutputDir)) {
    New-Item -ItemType Directory -Path $OutputDir | Out-Null
}

$csvPath = Join-Path $OutputDir "inventory_$computer.csv"
$report | Export-Csv -Path $csvPath -NoTypeInformation -Encoding UTF8
Write-Host "Inventory exported to: $csvPath" -ForegroundColor Green
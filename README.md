# Windows IT Toolkit

Lightweight PowerShell scripts for Help Desk (L1/L2) asset inventory and workstation diagnostics on Windows environments.

## Scripts Included

### `scripts/Get-WorkstationInventory.ps1`
Gathers core endpoint details in a single pass and exports a structured UTF-8 CSV file ready for Excel or asset management imports:

- Hostname, OS edition, and BIOS serial number
- CPU model, total RAM (GB), and free space on `C:`
- Active network adapter, MAC address, and IPv4 address
- Connected monitor models and serial numbers via WMI/EDID (with safe fallback when EDID is unavailable)

## Requirements

- Windows 10 / 11 or Windows Server
- Windows PowerShell 5.1+ (built-in)

## Usage

Run directly from PowerShell without changing system-wide execution policies:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\Get-WorkstationInventory.ps1
# Get-DeviceInfo

PowerShell inventory script (`Get-DeviceInfo.ps1`) that queries remote Windows machines listed in a CSV file via WMI and exports hardware, operating system, monitor, and network details to a CSV report. Works best in an Active Directory domain environment.

## Overview

`Get-DeviceInfo.ps1` reads computer names from an input CSV file, loops through each target machine using `Get-WmiObject`, collects system and network attributes into a custom object, and writes the sorted results to an output CSV file. It is designed to run smoothly in an Active Directory environment where domain credentials, name resolution, and remote WMI/DCOM access are centrally managed.

## Collected Inventory Fields

| Output Column | Source / Logic | 
| ----- | ----- | 
| `Computer Name` | `Win32_ComputerSystem.Name` | 
| `Make` | `Win32_ComputerSystem.Manufacturer` | 
| `Model` | `Win32_ComputerSystem.Model` | 
| `Serial Number` | `Win32_BIOS.SerialNumber` | 
| `Monitor Make` | `WmiMonitorID.ManufacturerName` (`root\wmi`) decoded from ASCII | 
| `Monitor Serial` | `WmiMonitorID.SerialNumberID` (`root\wmi`) decoded from ASCII | 
| `Memory` | `Win32_ComputerSystem.TotalPhysicalMemory` rounded to GB | 
| `Operating System` | `Win32_OperatingSystem.Caption` | 
| `Version` | `Win32_OperatingSystem.Version` | 
| `O.S Serial Number` | `Win32_OperatingSystem.SerialNumber` | 
| `Architecture` | `Win32_OperatingSystem.OSArchitecture` | 
| `Processor` | `Win32_Processor.Name` | 
| `IP Address` | Active IP addresses from `Win32_NetworkAdapterConfiguration` (`IPAddress -ne $null`), comma-joined | 
| `MAC Address` | `Win32_NetworkAdapterConfiguration.MACAddress` | 

## Prerequisites

- **OS & Runtime:** Windows PowerShell with `Get-WmiObject` support.

- **Environment & Permissions:** Works best in an **Active Directory** environment with domain DNS name resolution, WMI/DCOM reachability, and local administrative privileges on target computers.

- **Input CSV:** A CSV file with a `ComputerName` column containing computer names (hostnames or FQDNs) of target machines.

Example `comps.csv`:

```csv
ComputerName
PC-WORKSTATION-01
PC-WORKSTATION-02
```

## Usage

```powershell
.\Get-DeviceInfo.ps1 C:\Users\Kitaa\Desktop\comps.csv C:\Users\Kitaa\Desktop\comps-info.csv
```

### Parameters

- `infile` (Position `0`, Mandatory): Path to the input CSV file containing computer names under a `ComputerName` column.

- `outfile` (Position `1`, Mandatory): Path where the output inventory CSV will be saved.

## Project Structure

```text
Get-DeviceInfo/
├── Get-DeviceInfo.ps1
└── README.md
```

## Notes & Known Limitations

- **Active Directory reliance:** While usable outside a domain if hostnames resolve and WMI/firewall rules permit, the script works best in an Active Directory environment where domain authentication and remote management policies are already aligned.

- **CSV export placement:** `Export-CSV` runs inside the `foreach` loop, rewriting `$outfile` after each host is processed.

- **Single-adapter assumption:** `$net` filters adapters with `IPAddress -ne $null`; if a host returns multiple active adapters, `MAC Address` may contain multiple values depending on pipeline behavior.

- **Legacy WMI cmdlet:** `Get-WmiObject` is used rather than `Get-CimInstance`, and `Monitor Model` is currently commented out in the script.

## Author & Release

- **Author:** Alex Kyalo

- **Release Date:** 10-05-2019

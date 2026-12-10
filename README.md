# Get-DeviceInfo

PowerShell inventory script (`Get-DeviceInfo.ps1`) that queries remote Windows machines listed in a CSV file via WMI and exports hardware, operating system, monitor, and network details to a CSV report.

## Overview

`Get-DeviceInfo.ps1` reads target hostnames from an input CSV file, loops through each machine using `Get-WmiObject`, collects system and network attributes into a custom object, and writes the sorted results to an output CSV file.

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

* **OS & Runtime:** Windows PowerShell with `Get-WmiObject` support.

* **Network & Permissions:** WMI/DCOM reachability and sufficient administrative privileges on target computers.

* **Input CSV:** A CSV file containing a `ComputerName` column.

Example `comps.csv`:

```
ComputerName
PC-WORKSTATION-01
PC-WORKSTATION-02

```

## Usage

```
.\Get-DeviceInfo.ps1 C:\Users\Kitaa\Desktop\comps.csv C:\Users\Kitaa\Desktop\comps-info.csv

```

### Parameters

* `infile` (Position `0`, Mandatory): Path to the input CSV containing a `ComputerName` column.

* `outfile` (Position `1`, Mandatory): Path where the output inventory CSV will be saved.

## Project Structure

```
computer-inform/
├── Get-DeviceInfo.ps1
└── README.md

```

## Notes & Known Limitations

* **CSV export placement:** `Export-CSV` runs inside the `foreach` loop, rewriting `$outfile` after each host is processed.

* **Single-adapter assumption:** `$net` filters adapters with `IPAddress -ne $null`; if a host returns multiple active adapters, `MAC Address` may contain multiple values depending on pipeline behavior.

* **Legacy WMI cmdlet:** `Get-WmiObject` is used rather than `Get-CimInstance`, and `Monitor Model` is currently commented out in the script.

## Author & Release

* **Author:** Alex Kyalo

* **Release Date:** 10-05-2019

## License

Add a `LICENSE` file or specify your preferred license terms here.

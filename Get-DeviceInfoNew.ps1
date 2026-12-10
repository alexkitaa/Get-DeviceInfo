$out = [System.Collections.Generic.List[PSObject]]::new()
$failed = [System.Collections.Generic.List[PSObject]]::new()
$logfile = Join-Path -Path (Split-Path -Path $outfile -Parent) -ChildPath "failed-hosts.csv"

foreach ($object in $HostList) {
    $target = $object.("ComputerName")

    if ([string]::IsNullOrWhiteSpace($target)) { continue }

    if (-not (Test-Connection -ComputerName $target -Count 1 -Quiet -ErrorAction SilentlyContinue)) {
        $failed.Add([PSCustomObject]@{
            Timestamp    = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
            ComputerName = $target
            Reason       = "Offline or ICMP-blocked"
        })
        continue
    }

    try {
        $comp = Get-WmiObject -ComputerName $target -Class Win32_ComputerSystem -ErrorAction Stop
        $mont = Get-WmiObject -ComputerName $target WmiMonitorID -Namespace root\wmi -ErrorAction SilentlyContinue
        $bios = Get-WmiObject -ComputerName $target -Class Win32_BIOS -ErrorAction SilentlyContinue
        $os   = Get-WmiObject -ComputerName $target -Class Win32_OperatingSystem -ErrorAction SilentlyContinue
        $proc = Get-WmiObject -ComputerName $target -Class Win32_Processor -ErrorAction SilentlyContinue
        $net  = Get-WmiObject -ComputerName $target -Class Win32_NetworkAdapterConfiguration -ErrorAction SilentlyContinue |
                Where-Object { $_.IPAddress -ne $null }

        $DeviceInfo = @{
            'Computer Name'     = $comp.Name
            'Make'              = $comp.Manufacturer
            'Model'             = $comp.Model
            'Serial Number'     = $bios.SerialNumber
            'Monitor Make'      = ($mont.ManufacturerName -notmatch 0 | ForEach-Object { [char]$_ }) -join ""
            #'Monitor Model'    = ($mont.UserFriendlyName -notmatch 0 | ForEach { [char]$_ }) -join ""
            'Monitor Serial'    = ($mont.SerialNumberID -notmatch 0 | ForEach-Object { [char]$_ }) -join ""
            'Memory'            = ([math]::round($comp.TotalPhysicalMemory / 1GB))
            'Operating System'  = $os.Caption
            'Version'           = $os.Version
            'O.S Serial Number' = $os.SerialNumber
            'Architecture'      = $os.OSArchitecture
            'Processor'         = $proc.Name
            'IP Address'        = ($net.IPAddress -join ", ")
            'MAC Address'       = $net.MACAddress
        }

        $out.Add([PSCustomObject]$DeviceInfo)
    }
    catch {
        $failed.Add([PSCustomObject]@{
            Timestamp    = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
            ComputerName = $target
            Reason       = $_.Exception.Message
        })
        continue
    }
}

$out | Sort-Object 'Computer Name' | Export-CSV -Path $outfile -NoTypeInformation

if ($failed.Count -gt 0) {
    $failed | Sort-Object ComputerName | Export-CSV -Path $logfile -NoTypeInformation
}

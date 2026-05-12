Write-Output "Infrastructure Health Check Starting"

function Get-SystemHealth {

    param (
        [string]$serverName
    )

    $result = @()
    $result += "-----------------------------"
    $result += "Checking $serverName"
    $result += "Time: $(Get-Date)"

    try {
        $cpu = Get-CimInstance Win32_Processor -ComputerName $serverName -ErrorAction Stop
        $cpuLoad = $cpu.LoadPercentage
        $result += "CPU Load: $cpuLoad %"
    }
    catch {
        $result += "CPU check failed for $serverName"
    }

    try {
        $ram = Get-CimInstance Win32_OperatingSystem -ComputerName $serverName -ErrorAction Stop
        $freeRAM = [math]::Round($ram.FreePhysicalMemory / 1024, 2)
        $result += "Free RAM: $freeRAM MB"
    }
    catch {
        $result += "RAM check failed for $serverName"
    }

    try {
        $disk = Get-PSDrive C -ErrorAction Stop
        $freeDisk = [math]::Round($disk.Free / 1GB, 2)
        $result += "Disk Free: $freeDisk GB"
        $result += "Disk Free Percentage: $([math]::Round(($disk.Free / ($disk.Used + $disk.Free)) * 100, 2)) %"
    }
    catch {
        $result += "Disk check failed for $serverName"
    }

    return $result
}

$date = Get-Date -Format "yyyy-MM-dd_HH-mm"
$output = @()

$servers = @("localhost", "ServerA", "ServerB")

$healthCheck = {
    param($server)

    Get-SystemHealth -serverName $server
}

foreach ($server in $servers) {
    $output += & $healthCheck $server
}
$fileName = "health-report-$date.txt"

$output | Out-File $fileName

Write-Output "Report saved as $fileName"
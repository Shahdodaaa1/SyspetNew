$$blocks = @()

try {
    for ($i = 1; $i -le 14; $i++) {
        $os = Get-CimInstance Win32_OperatingSystem
        $free = $os.FreePhysicalMemory / 1MB

        if ($free -lt 7) {
            Write-Host "Memory safety limit reached."
            break
        }

        $block = New-Object byte[] (1GB)

        for ($j = 0; $j -lt $block.Length; $j += 4096) {
            $block[$j] = 1
        }

        $blocks += ,$block

        Write-Host "Allocated $i GiB"

        Start-Sleep -Seconds 5
    }

    Write-Host "Holding memory for 60 seconds..."
    Start-Sleep -Seconds 60
}
finally {
    $blocks = $null
    $block = $null
    [GC]::Collect()
    Write-Host "Memory released."
}blocks = @()

try {
    for ($i = 1; $i -le 14; $i++) {
        $os = Get-CimInstance Win32_OperatingSystem
        $free = $os.FreePhysicalMemory / 1MB

        if ($free -lt 7) {
            Write-Host "Memory safety limit reached."
            break
        }

        $block = New-Object byte[] (1GB)

        for ($j = 0; $j -lt $block.Length; $j += 4096) {
            $block[$j] = 1
        }

        $blocks += ,$block

        Write-Host "Allocated $i GiB"

        Start-Sleep -Seconds 5
    }

    Write-Host "Holding memory for 60 seconds..."
    Start-Sleep -Seconds 60
}
finally {
    $blocks = $null
    $block = $null
    [GC]::Collect()
    Write-Host "Memory released."
}

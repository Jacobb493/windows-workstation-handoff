#Requires -Version 5.1
[CmdletBinding()]
param(
    [ValidateRange(1, 65535)]
    [int]$MinimumFreeGB = 20,

    [ValidateNotNullOrEmpty()]
    [string]$RequiredApp = 'Microsoft Edge'
)

if ($env:OS -ne 'Windows_NT') {
    throw 'Run this check on the Windows PC being prepared for handoff.'
}

$needsReview = $false
"Workstation handoff | $env:COMPUTERNAME | $(Get-Date -Format 'yyyy-MM-dd HH:mm')"
try {
    $windows = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion' -ErrorAction Stop
    if (-not $windows.CurrentBuildNumber) { throw 'Build number unavailable.' }
    "[INFO] Windows release: $($windows.DisplayVersion) (build $($windows.CurrentBuildNumber))"
}
catch {
    '[REVIEW] Windows build could not be read. Verify with winver.'
    $needsReview = $true
}

try {
    $drive = [IO.DriveInfo]::new($env:SystemDrive)
    $available = $drive.AvailableFreeSpace
    $diskStatus = 'PASS'
    if ($available -lt ($MinimumFreeGB * 1GB)) {
        $diskStatus = 'REVIEW'
        $needsReview = $true
    }
    '[{0}] System drive {1}: {2:N1} GiB available (minimum {3} GiB).' -f $diskStatus, $drive.Name, ($available / 1GB), $MinimumFreeGB
}
catch {
    '[REVIEW] Free space could not be read. Check the system drive manually.'
    $needsReview = $true
}

# Inspect machine-wide desktop app registrations in both registry views.
$views = @([Microsoft.Win32.RegistryView]::Registry32)
if ([Environment]::Is64BitOperatingSystem) {
    $views += [Microsoft.Win32.RegistryView]::Registry64
}
$found = $false
$partialScan = $false
try {
    foreach ($view in $views) {
        $base = [Microsoft.Win32.RegistryKey]::OpenBaseKey('LocalMachine', $view)
        try {
            $apps = $base.OpenSubKey('SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall')
            if ($null -eq $apps) { continue }
            try {
                foreach ($name in $apps.GetSubKeyNames()) {
                    try { $entry = $apps.OpenSubKey($name) }
                    catch {
                        $partialScan = $true
                        continue
                    }
                    if ($null -eq $entry) { continue }
                    try {
                        if ($entry.GetValue('DisplayName') -eq $RequiredApp) {
                            $found = $true
                            break
                        }
                    }
                    finally { $entry.Dispose() }
                }
            }
            finally { $apps.Dispose() }
        }
        finally { $base.Dispose() }
        if ($found) { break }
    }
    if ($found) {
        "[PASS] Machine-wide app registration found: $RequiredApp."
    }
    elseif ($partialScan) {
        "[REVIEW] No match in readable registrations: $RequiredApp. Some entries were inaccessible."
        $needsReview = $true
    }
    else {
        "[REVIEW] No matching machine-wide registration: $RequiredApp. Verify installation manually."
        $needsReview = $true
    }
}
catch {
    "[REVIEW] App registrations could not be read. Verify $RequiredApp manually."
    $needsReview = $true
}
if ($needsReview) { 'Next step: resolve REVIEW items and complete the handoff checklist.' }
else { 'Next step: complete the handoff checklist.' }

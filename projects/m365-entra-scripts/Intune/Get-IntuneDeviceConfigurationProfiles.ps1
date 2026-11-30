<#
.SYNOPSIS
    Lists Intune device configuration profiles with assignment counts.

.DESCRIPTION
    Inventories device configuration profiles (Windows, iOS, Android, etc.)
    and counts their assignments.

.PARAMETER OutputPath
    Directory for the CSV report.

.EXAMPLE
    .\Get-IntuneDeviceConfigurationProfiles.ps1 -OutputPath .\reports

.NOTES
    Required Graph permissions:
      DeviceManagementConfiguration.Read.All
    Connect-MgGraph -Scopes "DeviceManagementConfiguration.Read.All"
#>

[CmdletBinding()]
param(
    [string]$OutputPath = "."
)

$ErrorActionPreference = 'Stop'

if (-not (Get-MgContext)) {
    Write-Error "Not connected to Microsoft Graph. Run: Connect-MgGraph -Scopes 'DeviceManagementConfiguration.Read.All'"
    return
}

Write-Host "Retrieving device configuration profiles..." -ForegroundColor Cyan
$profiles = Get-MgDeviceManagementDeviceConfiguration -All

$results = foreach ($p in $profiles) {
    $assignments = @(Get-MgDeviceManagementDeviceConfigurationAssignment -DeviceConfigurationId $p.Id -ErrorAction SilentlyContinue)
    [pscustomobject]@{
        DisplayName     = $p.DisplayName
        Id              = $p.Id
        Platform        = $p.AdditionalProperties.'@odata.type' -replace '#microsoft.graph.','' -replace 'Configuration',''
        Created         = if ($p.CreatedDateTime) { $p.CreatedDateTime.ToString("yyyy-MM-dd") } else { "" }
        LastModified    = if ($p.LastModifiedDateTime) { $p.LastModifiedDateTime.ToString("yyyy-MM-dd") } else { "" }
        AssignmentCount = $assignments.Count
    }
}

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$csvPath = Join-Path $OutputPath "Intune-DeviceConfigurationProfiles_$timestamp.csv"
$results | Export-Csv -Path $csvPath -NoTypeInformation -Encoding UTF8

Write-Host "`nRetrieved $($results.Count) device configuration profile(s)." -ForegroundColor Green
Write-Host "Report: $csvPath"

<#
.SYNOPSIS
    Lists Intune mobile apps with assignment counts.

.DESCRIPTION
    Inventories mobile apps (Win32, MSI, Store, etc.) and counts their assignments.

.PARAMETER OutputPath
    Directory for the CSV report.

.EXAMPLE
    .\Get-IntuneAppInventory.ps1 -OutputPath .\reports

.NOTES
    Required Graph permissions:
      DeviceManagementApps.Read.All
    Connect-MgGraph -Scopes "DeviceManagementApps.Read.All"
#>

[CmdletBinding()]
param(
    [string]$OutputPath = "."
)

$ErrorActionPreference = 'Stop'

if (-not (Get-MgContext)) {
    Write-Error "Not connected to Microsoft Graph. Run: Connect-MgGraph -Scopes 'DeviceManagementApps.Read.All'"
    return
}

Write-Host "Retrieving Intune mobile apps..." -ForegroundColor Cyan
$apps = Get-MgDeviceAppManagementMobileApp -All

$results = foreach ($app in $apps) {
    $assignments = @(Get-MgDeviceAppManagementMobileAppAssignment -MobileAppId $app.Id -ErrorAction SilentlyContinue)
    [pscustomobject]@{
        DisplayName     = $app.DisplayName
        Id              = $app.Id
        AppType         = $app.AdditionalProperties.'@odata.type' -replace '#microsoft.graph.','' -replace 'App',''
        Publisher       = $app.Publisher
        Created         = if ($app.CreatedDateTime) { $app.CreatedDateTime.ToString("yyyy-MM-dd") } else { "" }
        LastModified    = if ($app.LastModifiedDateTime) { $app.LastModifiedDateTime.ToString("yyyy-MM-dd") } else { "" }
        AssignmentCount = $assignments.Count
    }
}

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$csvPath = Join-Path $OutputPath "Intune-AppInventory_$timestamp.csv"
$results | Export-Csv -Path $csvPath -NoTypeInformation -Encoding UTF8

Write-Host "`nInventoried $($results.Count) mobile app(s)." -ForegroundColor Green
Write-Host "Report: $csvPath"

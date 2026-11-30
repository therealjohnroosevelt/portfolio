<#
.SYNOPSIS
    Summarizes Intune device compliance policies and their assignment counts.

.DESCRIPTION
    Lists device compliance policies with platform, name, and a count of
    assignments (groups or All Users / All Devices).

.PARAMETER OutputPath
    Directory for the CSV report.

.EXAMPLE
    .\Get-IntuneCompliancePolicySummary.ps1 -OutputPath .\reports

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

Write-Host "Retrieving device compliance policies..." -ForegroundColor Cyan
$policies = Get-MgDeviceManagementDeviceCompliancePolicy -All

$results = foreach ($p in $policies) {
    $assignments = @(Get-MgDeviceManagementDeviceCompliancePolicyAssignment -DeviceCompliancePolicyId $p.Id -ErrorAction SilentlyContinue)
    [pscustomobject]@{
        DisplayName     = $p.DisplayName
        Id              = $p.Id
        Platform        = $p.AdditionalProperties.'@odata.type' -replace '#microsoft.graph.','' -replace 'CompliancePolicy',''
        Created         = if ($p.CreatedDateTime) { $p.CreatedDateTime.ToString("yyyy-MM-dd") } else { "" }
        LastModified    = if ($p.LastModifiedDateTime) { $p.LastModifiedDateTime.ToString("yyyy-MM-dd") } else { "" }
        AssignmentCount = $assignments.Count
    }
}

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$csvPath = Join-Path $OutputPath "Intune-CompliancePolicySummary_$timestamp.csv"
$results | Export-Csv -Path $csvPath -NoTypeInformation -Encoding UTF8

Write-Host "`nRetrieved $($results.Count) compliance policy/policies." -ForegroundColor Green
Write-Host "Report: $csvPath"

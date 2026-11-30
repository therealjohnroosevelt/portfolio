<#
.SYNOPSIS
    Lists Intune compliance policies assigned to a specific group or all policies with assignments.

.DESCRIPTION
    Expands on the summary script by showing which groups are targeted by each compliance policy.

.PARAMETER OutputPath
    Directory for the CSV report.

.EXAMPLE
    .\Get-IntuneCompliancePolicyAssignments.ps1 -OutputPath .\reports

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

Write-Host "Retrieving compliance policy assignments..." -ForegroundColor Cyan
$policies = Get-MgDeviceManagementDeviceCompliancePolicy -All

$results = [System.Collections.Generic.List[object]]::new()

foreach ($p in $policies) {
    $assignments = Get-MgDeviceManagementDeviceCompliancePolicyAssignment -DeviceCompliancePolicyId $p.Id -ErrorAction SilentlyContinue
    if (-not $assignments) {
        $results.Add([pscustomobject]@{
            PolicyName = $p.DisplayName
            PolicyId   = $p.Id
            TargetType = "None"
            TargetId   = ""
            TargetName = ""
        })
        continue
    }
    foreach ($a in $assignments) {
        $target = $a.Target
        $results.Add([pscustomobject]@{
            PolicyName = $p.DisplayName
            PolicyId   = $p.Id
            TargetType = $target.AdditionalProperties.'@odata.type' -replace '#microsoft.graph.',''
            TargetId   = $target.AdditionalProperties.groupId
            TargetName = ""
        })
    }
}

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$csvPath = Join-Path $OutputPath "Intune-CompliancePolicyAssignments_$timestamp.csv"
$results | Export-Csv -Path $csvPath -NoTypeInformation -Encoding UTF8

Write-Host "`nExported $($results.Count) assignment row(s)." -ForegroundColor Green
Write-Host "Report: $csvPath"

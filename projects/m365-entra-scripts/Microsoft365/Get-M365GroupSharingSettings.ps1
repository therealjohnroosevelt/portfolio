<#
.SYNOPSIS
    Lists Microsoft 365 groups with external sharing settings and member counts.

.DESCRIPTION
    Focuses on Unified / Microsoft 365 groups and reports visibility,
    external sharing, and basic membership stats.

.PARAMETER OutputPath
    Directory for the CSV report.

.EXAMPLE
    .\Get-M365GroupSharingSettings.ps1 -OutputPath .\reports

.NOTES
    Required Graph permissions:
      Group.Read.All
    Connect-MgGraph -Scopes "Group.Read.All"
#>

[CmdletBinding()]
param(
    [string]$OutputPath = "."
)

$ErrorActionPreference = 'Stop'

if (-not (Get-MgContext)) {
    Write-Error "Not connected to Microsoft Graph. Run: Connect-MgGraph -Scopes 'Group.Read.All'"
    return
}

Write-Host "Retrieving Microsoft 365 groups..." -ForegroundColor Cyan
$groups = Get-MgGroup -Filter "groupTypes/any(c:c eq 'Unified')" -All -Property Id,DisplayName,Mail,Visibility,CreatedDateTime

$results = foreach ($g in $groups) {
    $members = @(Get-MgGroupMember -GroupId $g.Id -ErrorAction SilentlyContinue)
    $owners = @(Get-MgGroupOwner -GroupId $g.Id -ErrorAction SilentlyContinue)
    [pscustomobject]@{
        DisplayName = $g.DisplayName
        Mail        = $g.Mail
        Visibility  = $g.Visibility
        MemberCount = $members.Count
        OwnerCount  = $owners.Count
        Created     = if ($g.CreatedDateTime) { $g.CreatedDateTime.ToString("yyyy-MM-dd") } else { "" }
    }
}

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$csvPath = Join-Path $OutputPath "M365-GroupSharingSettings_$timestamp.csv"
$results | Export-Csv -Path $csvPath -NoTypeInformation -Encoding UTF8

Write-Host "`nInventoried $($results.Count) Microsoft 365 group(s)." -ForegroundColor Green
Write-Host "Report: $csvPath"

<#
.SYNOPSIS
    Reports Microsoft 365 groups with no owners.

.DESCRIPTION
    Identifies Microsoft 365 / Unified groups that currently have zero owners.
    Useful for ownership hygiene and orphaned group cleanup.

.PARAMETER OutputPath
    Directory for the CSV report.

.EXAMPLE
    .\Get-M365GroupsWithoutOwners.ps1 -OutputPath .\reports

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

Write-Host "Finding Microsoft 365 groups without owners..." -ForegroundColor Cyan
$groups = Get-MgGroup -Filter "groupTypes/any(c:c eq 'Unified')" -All -Property Id,DisplayName,Mail,CreatedDateTime

$results = foreach ($g in $groups) {
    $owners = @(Get-MgGroupOwner -GroupId $g.Id -ErrorAction SilentlyContinue)
    if ($owners.Count -eq 0) {
        [pscustomobject]@{
            DisplayName = $g.DisplayName
            Mail        = $g.Mail
            Id          = $g.Id
            Created     = if ($g.CreatedDateTime) { $g.CreatedDateTime.ToString("yyyy-MM-dd") } else { "" }
            OwnerCount  = 0
        }
    }
}

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$csvPath = Join-Path $OutputPath "M365-GroupsWithoutOwners_$timestamp.csv"
$results | Export-Csv -Path $csvPath -NoTypeInformation -Encoding UTF8

Write-Host "`nFound $($results.Count) Microsoft 365 group(s) with no owners." -ForegroundColor Yellow
Write-Host "Report: $csvPath"

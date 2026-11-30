<#
.SYNOPSIS
    Lists Entra ID groups with owner and member counts.

.DESCRIPTION
    Inventories security and Microsoft 365 groups, including owner count,
    member count, and whether the group is mail-enabled or dynamic.

.PARAMETER OutputPath
    Directory for the CSV report.

.EXAMPLE
    .\Get-EntraGroupInventory.ps1 -OutputPath .\reports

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

Write-Host "Retrieving groups..." -ForegroundColor Cyan
$groups = Get-MgGroup -All -Property Id,DisplayName,GroupTypes,MailEnabled,SecurityEnabled,Mail,CreatedDateTime

$results = foreach ($g in $groups) {
    $owners = @(Get-MgGroupOwner -GroupId $g.Id -ErrorAction SilentlyContinue)
    $members = @(Get-MgGroupMember -GroupId $g.Id -ErrorAction SilentlyContinue)
    [pscustomobject]@{
        DisplayName      = $g.DisplayName
        Id               = $g.Id
        Mail             = $g.Mail
        GroupTypes       = ($g.GroupTypes -join "; ")
        MailEnabled      = $g.MailEnabled
        SecurityEnabled  = $g.SecurityEnabled
        OwnerCount       = $owners.Count
        MemberCount      = $members.Count
        Created          = if ($g.CreatedDateTime) { $g.CreatedDateTime.ToString("yyyy-MM-dd") } else { "" }
    }
}

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$csvPath = Join-Path $OutputPath "Entra-GroupInventory_$timestamp.csv"
$results | Export-Csv -Path $csvPath -NoTypeInformation -Encoding UTF8

Write-Host "`nInventoried $($results.Count) group(s)." -ForegroundColor Green
Write-Host "Report: $csvPath"

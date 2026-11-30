<#
.SYNOPSIS
    Lists Active Directory groups with member counts and group category.

.DESCRIPTION
    Inventories security and distribution groups, including member count
    and whether the group is mail-enabled.

.PARAMETER OutputPath
    Directory for the CSV report.

.EXAMPLE
    .\Get-ADGroupInventory.ps1 -OutputPath .\reports

.NOTES
    Requires ActiveDirectory module (RSAT).
#>

[CmdletBinding()]
param(
    [string]$OutputPath = "."
)

if (-not (Get-Module -ListAvailable -Name ActiveDirectory)) {
    Write-Error "ActiveDirectory module not available."
    return
}
Import-Module ActiveDirectory

Write-Host "Querying AD groups..." -ForegroundColor Cyan
$groups = Get-ADGroup -Filter * -Properties Members,GroupCategory,GroupScope,Mail,ManagedBy,WhenCreated

$results = foreach ($g in $groups) {
    [pscustomobject]@{
        Name          = $g.Name
        SamAccountName = $g.SamAccountName
        GroupCategory = $g.GroupCategory
        GroupScope    = $g.GroupScope
        Mail          = $g.Mail
        MemberCount   = @($g.Members).Count
        ManagedBy     = $g.ManagedBy
        WhenCreated   = if ($g.WhenCreated) { $g.WhenCreated.ToString("yyyy-MM-dd") } else { "" }
        DistinguishedName = $g.DistinguishedName
    }
}

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$csvPath = Join-Path $OutputPath "AD-GroupInventory_$timestamp.csv"
$results | Export-Csv -Path $csvPath -NoTypeInformation -Encoding UTF8

Write-Host "`nInventoried $($results.Count) group(s)." -ForegroundColor Green
Write-Host "Report: $csvPath"

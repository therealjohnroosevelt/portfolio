<#
.SYNOPSIS
    Inventories Active Directory users with key attributes.

.DESCRIPTION
    Exports enabled (or all) AD users with common attributes useful for
    audits: last logon, password last set, department, title, etc.

.PARAMETER EnabledOnly
    Only return enabled accounts. Default: true.

.PARAMETER OutputPath
    Directory for the CSV report.

.EXAMPLE
    .\Get-ADUserInventory.ps1 -EnabledOnly $true -OutputPath .\reports

.NOTES
    Requires ActiveDirectory module (RSAT).
#>

[CmdletBinding()]
param(
    [bool]$EnabledOnly = $true,
    [string]$OutputPath = "."
)

if (-not (Get-Module -ListAvailable -Name ActiveDirectory)) {
    Write-Error "ActiveDirectory module not available."
    return
}
Import-Module ActiveDirectory

$filter = if ($EnabledOnly) { "Enabled -eq `$true" } else { "*" }
Write-Host "Querying AD users (EnabledOnly=$EnabledOnly)..." -ForegroundColor Cyan

$users = Get-ADUser -Filter $filter -Properties DisplayName,EmailAddress,Department,Title,Manager,LastLogonDate,PasswordLastSet,PasswordNeverExpires,WhenCreated,EmployeeID

$results = $users | Select-Object `
    SamAccountName, DisplayName, EmailAddress, Department, Title, `
    @{Name="Manager"; Expression={ if ($_.Manager) { (Get-ADUser $_.Manager -ErrorAction SilentlyContinue).Name } else { "" } }}, `
    Enabled, PasswordNeverExpires, `
    @{Name="PasswordLastSet"; Expression={ if ($_.PasswordLastSet) { $_.PasswordLastSet.ToString("yyyy-MM-dd") } else { "" } }}, `
    @{Name="LastLogonDate"; Expression={ if ($_.LastLogonDate) { $_.LastLogonDate.ToString("yyyy-MM-dd") } else { "" } }}, `
    @{Name="WhenCreated"; Expression={ if ($_.WhenCreated) { $_.WhenCreated.ToString("yyyy-MM-dd") } else { "" } }}, `
    EmployeeID

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$csvPath = Join-Path $OutputPath "AD-UserInventory_$timestamp.csv"
$results | Export-Csv -Path $csvPath -NoTypeInformation -Encoding UTF8

Write-Host "`nExported $($results.Count) user(s)." -ForegroundColor Green
Write-Host "Report: $csvPath"

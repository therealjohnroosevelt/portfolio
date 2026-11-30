<#
.SYNOPSIS
    Reports Entra ID users who are members of privileged roles but have not signed in recently.

.DESCRIPTION
    Combines role membership with sign-in activity to surface potentially stale privileged accounts.

.PARAMETER DaysInactive
    Inactive threshold. Default: 90.

.PARAMETER OutputPath
    Directory for the CSV report.

.EXAMPLE
    .\Get-EntraStalePrivilegedUsers.ps1 -DaysInactive 60 -OutputPath .\reports

.NOTES
    Required Graph permissions:
      RoleManagement.Read.Directory, User.Read.All, AuditLog.Read.All
    Connect-MgGraph -Scopes "RoleManagement.Read.Directory","User.Read.All","AuditLog.Read.All"
#>

[CmdletBinding()]
param(
    [int]$DaysInactive = 90,
    [string]$OutputPath = "."
)

$ErrorActionPreference = 'Stop'

if (-not (Get-MgContext)) {
    Write-Error "Not connected to Microsoft Graph."
    return
}

$cutoff = (Get-Date).AddDays(-$DaysInactive)
Write-Host "Identifying stale privileged users..." -ForegroundColor Cyan

$roles = Get-MgDirectoryRole -All
$privilegedUserIds = [System.Collections.Generic.HashSet[string]]::new()

foreach ($role in $roles) {
    $members = Get-MgDirectoryRoleMember -DirectoryRoleId $role.Id -All -ErrorAction SilentlyContinue
    foreach ($m in $members) {
        if ($m.AdditionalProperties.'@odata.type' -eq '#microsoft.graph.user') {
            [void]$privilegedUserIds.Add($m.Id)
        }
    }
}

$results = foreach ($uid in $privilegedUserIds) {
    $u = Get-MgUser -UserId $uid -Property DisplayName,UserPrincipalName,SignInActivity,AccountEnabled -ErrorAction SilentlyContinue
    if (-not $u) { continue }
    $last = $u.SignInActivity.LastSignInDateTime
    if ($null -eq $last -or $last -lt $cutoff) {
        [pscustomobject]@{
            DisplayName       = $u.DisplayName
            UserPrincipalName = $u.UserPrincipalName
            AccountEnabled    = $u.AccountEnabled
            LastSignIn        = if ($last) { $last.ToString("yyyy-MM-dd") } else { "Never" }
            DaysSinceSignIn   = if ($last) { [math]::Round(((Get-Date) - $last).TotalDays) } else { "N/A" }
        }
    }
}

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$csvPath = Join-Path $OutputPath "Entra-StalePrivilegedUsers_$timestamp.csv"
$results | Export-Csv -Path $csvPath -NoTypeInformation -Encoding UTF8

Write-Host "`nFound $($results.Count) potentially stale privileged user(s)." -ForegroundColor Yellow
Write-Host "Report: $csvPath"

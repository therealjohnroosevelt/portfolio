<#
.SYNOPSIS
    Inventory of privileged role assignments in Entra ID.

.DESCRIPTION
    Lists role definitions and their active assignments (users, groups, service principals).
    Focuses on high-privilege roles by default but can return all.

.PARAMETER RoleNameFilter
    Optional wildcard filter on role display name (e.g. "*Admin*").

.PARAMETER OutputPath
    Directory for CSV output.

.EXAMPLE
    .\Get-EntraAdminRoleHolders.ps1 -RoleNameFilter "*Admin*" -OutputPath .\reports

.NOTES
    Required Graph permissions:
      RoleManagement.Read.Directory
    Connect-MgGraph -Scopes "RoleManagement.Read.Directory"
#>

[CmdletBinding()]
param(
    [string]$RoleNameFilter = "*",
    [string]$OutputPath = "."
)

$ErrorActionPreference = 'Stop'

if (-not (Get-MgContext)) {
    Write-Error "Not connected to Microsoft Graph. Run: Connect-MgGraph -Scopes 'RoleManagement.Read.Directory'"
    return
}

Write-Host "Retrieving directory roles and assignments..." -ForegroundColor Cyan
$roles = Get-MgDirectoryRole -All

$results = [System.Collections.Generic.List[object]]::new()

foreach ($role in $roles | Where-Object { $_.DisplayName -like $RoleNameFilter }) {
    $members = Get-MgDirectoryRoleMember -DirectoryRoleId $role.Id -All -ErrorAction SilentlyContinue
    foreach ($member in $members) {
        $type = $member.AdditionalProperties.'@odata.type' -replace '#microsoft.graph.',''
        $results.Add([pscustomobject]@{
            RoleDisplayName = $role.DisplayName
            RoleId          = $role.Id
            MemberId        = $member.Id
            MemberType      = $type
            MemberDisplayName = $member.AdditionalProperties.displayName
            MemberUPN       = $member.AdditionalProperties.userPrincipalName
            MemberAppId     = $member.AdditionalProperties.appId
        })
    }
}

if ($results.Count -eq 0) {
    Write-Host "No matching role assignments found." -ForegroundColor Yellow
    return
}

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$csvPath = Join-Path $OutputPath "Entra-AdminRoleHolders_$timestamp.csv"
$results | Sort-Object RoleDisplayName, MemberDisplayName | Export-Csv -Path $csvPath -NoTypeInformation -Encoding UTF8

Write-Host "`nFound $($results.Count) role assignment(s)." -ForegroundColor Green
Write-Host "Report: $csvPath"
$results | Group-Object RoleDisplayName | Select-Object Name, Count | Format-Table -AutoSize

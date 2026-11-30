<#
.SYNOPSIS
    Exports members of a specified Entra ID / Microsoft 365 group.

.DESCRIPTION
    Retrieves all members (users, groups, service principals) of a group
    identified by display name or object ID.

.PARAMETER GroupName
    Display name of the group (exact match preferred).

.PARAMETER GroupId
    Object ID of the group (alternative to GroupName).

.PARAMETER OutputPath
    Directory for the CSV report.

.EXAMPLE
    .\Get-EntraGroupMembers.ps1 -GroupName "IT Admins" -OutputPath .\reports

.NOTES
    Required Graph permissions:
      GroupMember.Read.All
    Connect-MgGraph -Scopes "GroupMember.Read.All"
#>

[CmdletBinding()]
param(
    [string]$GroupName,
    [string]$GroupId,
    [string]$OutputPath = "."
)

$ErrorActionPreference = 'Stop'

if (-not (Get-MgContext)) {
    Write-Error "Not connected to Microsoft Graph. Run: Connect-MgGraph -Scopes 'GroupMember.Read.All'"
    return
}

if (-not $GroupId -and $GroupName) {
    $group = Get-MgGroup -Filter "displayName eq '$GroupName'" -Property Id,DisplayName
    if (-not $group) { Write-Error "Group '$GroupName' not found."; return }
    $GroupId = $group.Id
    $GroupDisplayName = $group.DisplayName
} elseif ($GroupId) {
    $group = Get-MgGroup -GroupId $GroupId -Property DisplayName
    $GroupDisplayName = $group.DisplayName
} else {
    Write-Error "Provide either -GroupName or -GroupId."
    return
}

Write-Host "Retrieving members of '$GroupDisplayName'..." -ForegroundColor Cyan
$members = Get-MgGroupMember -GroupId $GroupId -All

$results = foreach ($m in $members) {
    $type = $m.AdditionalProperties.'@odata.type' -replace '#microsoft.graph.',''
    [pscustomobject]@{
        GroupName         = $GroupDisplayName
        MemberId          = $m.Id
        MemberType        = $type
        DisplayName       = $m.AdditionalProperties.displayName
        UserPrincipalName = $m.AdditionalProperties.userPrincipalName
        Mail              = $m.AdditionalProperties.mail
    }
}

$safeName = ($GroupDisplayName -replace '[\\/:*?"<>|]','_')
$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$csvPath = Join-Path $OutputPath "Entra-GroupMembers_${safeName}_$timestamp.csv"
$results | Export-Csv -Path $csvPath -NoTypeInformation -Encoding UTF8

Write-Host "`nExported $($results.Count) member(s)." -ForegroundColor Green
Write-Host "Report: $csvPath"

<#
.SYNOPSIS
    Reports application role assignments across enterprise applications.

.DESCRIPTION
    Lists users and groups assigned to app roles on service principals.
    Useful for access reviews and least-privilege checks.

.PARAMETER OutputPath
    Directory for the CSV report.

.EXAMPLE
    .\Get-EntraAppRoleAssignments.ps1 -OutputPath .\reports

.NOTES
    Required Graph permissions:
      Application.Read.All, Directory.Read.All
    Connect-MgGraph -Scopes "Application.Read.All","Directory.Read.All"
#>

[CmdletBinding()]
param(
    [string]$OutputPath = "."
)

$ErrorActionPreference = 'Stop'

if (-not (Get-MgContext)) {
    Write-Error "Not connected to Microsoft Graph. Run: Connect-MgGraph -Scopes 'Application.Read.All','Directory.Read.All'"
    return
}

Write-Host "Retrieving service principals and app role assignments..." -ForegroundColor Cyan
$sps = Get-MgServicePrincipal -All -Property Id,AppId,DisplayName

$results = [System.Collections.Generic.List[object]]::new()

foreach ($sp in $sps) {
    $assignments = Get-MgServicePrincipalAppRoleAssignedTo -ServicePrincipalId $sp.Id -All -ErrorAction SilentlyContinue
    foreach ($a in $assignments) {
        $results.Add([pscustomobject]@{
            AppDisplayName   = $sp.DisplayName
            AppId            = $sp.AppId
            PrincipalDisplayName = $a.PrincipalDisplayName
            PrincipalId      = $a.PrincipalId
            PrincipalType    = $a.PrincipalType
            AppRoleId        = $a.AppRoleId
            Created          = if ($a.CreatedDateTime) { $a.CreatedDateTime.ToString("yyyy-MM-dd") } else { "" }
        })
    }
}

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$csvPath = Join-Path $OutputPath "Entra-AppRoleAssignments_$timestamp.csv"
$results | Export-Csv -Path $csvPath -NoTypeInformation -Encoding UTF8

Write-Host "`nFound $($results.Count) app role assignment(s)." -ForegroundColor Green
Write-Host "Report: $csvPath"

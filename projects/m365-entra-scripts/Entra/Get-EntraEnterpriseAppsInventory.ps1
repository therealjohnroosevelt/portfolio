<#
.SYNOPSIS
    Inventory of Entra ID enterprise applications (service principals).

.DESCRIPTION
    Lists enterprise applications with key metadata including app roles, reply URLs,
    and whether they are enabled.

.PARAMETER OutputPath
    Directory for CSV report.

.EXAMPLE
    .\Get-EntraEnterpriseAppsInventory.ps1 -OutputPath .\reports

.NOTES
    Required Graph permissions:
      Application.Read.All
    Connect-MgGraph -Scopes "Application.Read.All"
#>

[CmdletBinding()]
param(
    [string]$OutputPath = "."
)

$ErrorActionPreference = 'Stop'

if (-not (Get-MgContext)) {
    Write-Error "Not connected to Microsoft Graph. Run: Connect-MgGraph -Scopes 'Application.Read.All'"
    return
}

Write-Host "Retrieving enterprise applications..." -ForegroundColor Cyan
$apps = Get-MgServicePrincipal -All -Property Id,AppId,DisplayName,AccountEnabled,AppRoles,ReplyUrls,ServicePrincipalType,Tags

$results = foreach ($app in $apps) {
    [pscustomobject]@{
        DisplayName           = $app.DisplayName
        AppId                 = $app.AppId
        ObjectId              = $app.Id
        AccountEnabled        = $app.AccountEnabled
        ServicePrincipalType  = $app.ServicePrincipalType
        AppRoleCount          = @($app.AppRoles).Count
        ReplyUrlCount         = @($app.ReplyUrls).Count
        Tags                  = ($app.Tags -join "; ")
    }
}

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$csvPath = Join-Path $OutputPath "Entra-EnterpriseAppsInventory_$timestamp.csv"
$results | Export-Csv -Path $csvPath -NoTypeInformation -Encoding UTF8

Write-Host "`nInventoried $($results.Count) enterprise application(s)." -ForegroundColor Green
Write-Host "Report: $csvPath"

<#
.SYNOPSIS
    This script is provided As Is with no support. You can contact me on github or linkedin if you have any question or remark.

.DESCRIPTION
	Proactive remediation to install application update with winget

.PARAMETER Type

.NOTES
    Version: 1.2
    Author: Nicolas CHEYMOL
    Created: 22/07/2022
    Updated: 14/05/2024

.HISTORY 
    1.0 - Script created
    1.1 - manage PopUp & kill code.exe
    1.2 - manage multiple packages and skip popup when running system

.LINK 
    https://github.com/ncheymol

.COPYRIGHT
Copyright (c) Nicolas CHEYMOL. All rights reserved.
#>

$date = Get-Date -Format yyyyMMdd
Start-Transcript -Path "C:\ProgramData\Microsoft\IntuneManagementExtension\Logs\Cursor_Update_Detect_$env:username.log"
$packages = @("Romanitho.Winget-AutoUpdate")

## isSystem ?
write-host "************************** Install **************************"
$whoami = (WHOAMI /ALL /FO LIST | select-string "SID")
$whoami.GetValue(0)
if (($whoami.GetValue(0) | select-string "S-1-5-18") -ne $null)
   {
   $wingetdir = (Resolve-Path "C:\Program Files\WindowsApps\Microsoft.DesktopAppInstaller_*_*__8wekyb3d8bbwe" | Sort-Object -Property Path | Select-Object -Last 1)
   Write-Host $wingetdir
   cd "$wingetdir"
   $list = .\winget list --accept-source-agreements
   $wingetupdates = .\winget upgrade 
    }
Else 
    {
    $list = winget list --accept-source-agreements
    $wingetupdates = winget upgrade 
    }

# Obtain  

$updates = @()
$exitcodes = @()

foreach ($package in $packages)
    {
    if ($list -like "*$package*")
        {
        $installed += 1
        $updates += ($wingetupdates -like "*$package*")
        $exitcodes += $LASTEXITCODE
        }

    }


# Check for returned values, if null, write output and exit 1
if ($updates.Length -eq 0) 
    {
    Stop-Transcript
    if ($installed -gt 0)
        {
        Write-Output "OK : $(Get-Date) "
        }
    else
        {
        Write-Output "NotInstalled : $(Get-Date) "
        }   
    Exit 0
    }
else 
    {
	Stop-Transcript
    Write-Output "$updates | NOK : $(Get-Date) "
    Exit 1
    }







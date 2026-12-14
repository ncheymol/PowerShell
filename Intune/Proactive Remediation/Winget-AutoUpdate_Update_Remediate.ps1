<#
.SYNOPSIS
    This script is provided As Is with no support. You can contact me on github or linkedin if you have any question or remark.

.DESCRIPTION
	Proactive remediation to install application update with winget

.PARAMETER Type

.NOTES
    Version: 1.3
    Author: Nicolas CHEYMOL
    Created: 22/07/2022
    Updated: 11/08/2025

.HISTORY 
    1.0 - Script created
    1.1 - manage PopUp & kill code.exe
    1.2 - manage multiple packages and skip popup when running system
    1.3 - manage install technology is different

.LINK 
    https://github.com/ncheymol

.COPYRIGHT
Copyright (c) Nicolas CHEYMOL. All rights reserved.

#>
$date = Get-Date -Format yyyyMMdd
Start-Transcript -Path "C:\ProgramData\Microsoft\IntuneManagementExtension\Logs\Cursor_Update_Remediate_$env:username.log" -Append
$process = "" #set process value to "" if you want to skip process check

$packages = @("Romanitho.Winget-AutoUpdate")

# Chargement des assemblies
[void][System.Reflection.Assembly]::LoadWithPartialName("System.Windows.Forms")

# Obtain  
## isSystem ?
write-host "************************** Install **************************"
$whoami = (WHOAMI /ALL /FO LIST | select-string "SID")
$whoami.GetValue(0)
if (($whoami.GetValue(0) | select-string "S-1-5-18") -ne $null)
   {
   $wingetdir = (Resolve-Path "C:\Program Files\WindowsApps\Microsoft.DesktopAppInstaller_*_*__8wekyb3d8bbwe" | Sort-Object -Property Path | Select-Object -Last 1)
   Write-Host $wingetdir
   cd "$wingetdir"
   $wingetupdates = .\winget upgrade 
    }
Else 
    {
    $wingetupdates = winget upgrade 
    }

$exit = $LASTEXITCODE
Write-Host $wingetupdates

$upgradelist = @()
$upgradable = $null

foreach ($package in $packages)
    {
    if ($wingetupdates -like "*$package*")
        {
            $package
        $upgradable += 1
        $upgradelist += $package
        }
    }
Write-Host $upgradelist
# Check for returned values, if null, write output and exit 1
if ($upgradable -eq $null) 
    {
    Stop-Transcript
    Write-Output "no update | OK : $(Get-Date) "
    Exit 0
    }
else 
    {
    if ($process -ne "")
        {
        #check if the application is running
        $procstat = get-process | where ProcessName -contains $process
            if ((get-process | select-string $process) -ne $null)
                {
                if (($whoami.GetValue(0) | select-string "S-1-5-18") -eq $null)
                    {
                    Do {
                        [Windows.Forms.MessageBox]::Show("Please close $package to update", "Update", [Windows.Forms.MessageBoxButtons]::OK, [Windows.Forms.MessageBoxIcon]::Warning)
                        } 
                    While ((get-process | select-string $process) -ne $null)
                    }
                }

        if ($procstat -ne $null)
            {
            Write-Output "$($procstat.Id) | $($procstat.ProcessName) | Running : $(Get-Date) "
            Stop-Transcript
            Write-Output "$($procstat.Id) | $($procstat.ProcessName) | Running : $(Get-Date) "
            Exit 1
            }
        }
    # upgrade application
    foreach ($uppackage in $upgradelist)
        {
        if (($whoami.GetValue(0) | select-string "S-1-5-18") -ne $null)
            {
            $wingetdir = (Resolve-Path "C:\Program Files\WindowsApps\Microsoft.DesktopAppInstaller_*_*__8wekyb3d8bbwe" | Sort-Object -Property Path | Select-Object -Last 1)
            Write-Host $wingetdir
            cd "$wingetdir"
            # Après l'exécution de winget upgrade
            $wingetOutput = .\winget upgrade --id $uppackage
            $exitCode = $LASTEXITCODE

            # Vérifier si c'est un problème de technologie d'installation
            if ($wingetOutput -like "*install technology is different*") 
                {
                .\winget uninstall --id $uppackage
                .\winget install --id $uppackage
                $exit += $LASTEXITCODE
                }
            #Report update status  
            $list = .\winget list $uppackage
            Write-Output "$list | OK : $(Get-Date) "
            }
        Else 
            {
            winget upgrade --id $uppackage
            $exit += $LASTEXITCODE
            #Report update status  
            $list = winget list $uppackage
            Write-Output "$list | OK : $(Get-Date) "
            }
        
        }
	Stop-Transcript
    if ($exit -eq 0)
        {
        }
    else 
        {
        Write-Output "$uppackage | ERROR : $(Get-Date) "
        }
    Exit $exit
    }

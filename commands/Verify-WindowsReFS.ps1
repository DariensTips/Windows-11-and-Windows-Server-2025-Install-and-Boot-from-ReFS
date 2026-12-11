<#
Title: Windows 11: Install and Boot from ReFS (24H2 and Later)
Author: Darien Hawkins
Channel: Darien's Tips
Purpose: Reference commands for identifying the Windows release, volume file system, and current Windows boot partition.
Source: WIN11BREFS_Title-Script_20261211.txt
Preparation date: 2026-12-11
Tested environment: Darien's recorded Windows 11 24H2 build 26100.1742 installation in an isolated Hyper-V Generation 2 VM; additional Windows releases are identified in README.md.
Usage: Run the displayed blocks in order in one Windows PowerShell session after booting the installed Windows OS. The video also reports compatibility with PowerShell 7 on Windows. Executing this file runs the same read-only queries and opens winver.
Prerequisites: Windows registry and Storage module access. A standard session is used in the primary recording; another environment's access policy may require elevation.
Warnings: This file does not format disks, modify recovery configuration, or restart Windows. It reports properties; it does not certify support, servicing compatibility, or complete file-system integrity.
Evidence: These are the source video's commands. They were not executed against a Windows test VM during package preparation.
#>

# Section C: Windows version and build.
$SelObjProperties = @(
"EditionID"
"DisplayVersion"
"CurrentBuild"
"UBR"
)
Get-ItemProperty `
    'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion' |
    Select-Object $SelObjProperties

# Section C: About Windows dialog.
winver

# Section C: Current Windows volume.
$WindowsDrive = $env:SystemDrive.TrimEnd(':')
Get-Volume -DriveLetter $WindowsDrive |
    Format-List DriveLetter,FileSystemType,FileSystemLabel,Path

# Section C: Corresponding Windows partition; reuses the same variable.
Get-Partition -DriveLetter $WindowsDrive |
    Format-List DiskNumber,PartitionNumber,DriveLetter,IsBoot,AccessPaths

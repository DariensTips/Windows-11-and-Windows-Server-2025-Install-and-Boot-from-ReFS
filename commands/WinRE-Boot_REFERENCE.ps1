<#
Title: Windows 11: Install and Boot from ReFS (24H2 and Later)
Author: Darien Hawkins
Channel: Darien's Tips
Purpose: Passive reference for deliberately starting the configured Windows Recovery Environment.
Source: WIN11BREFS_Title-Script_20261211.txt
Preparation date: 2026-12-11
Tested environment: Darien's recorded Windows 11 24H2 build 26100.1742 ReFS installation; Windows RE Enabled on the prepared recovery partition.
Usage: Save work, inspect WinRE-Status.ps1, then enter the two commands individually in an administrative PowerShell session. Confirm that the first succeeds before restarting.
Prerequisites: Run as administrator from the installed Windows OS. Windows RE must be correctly configured.
Warnings: The first command changes the next boot target; the second restarts the computer. Both are intentionally commented, so running this file unchanged performs no action.
Evidence: The recording reaches Troubleshoot > Advanced options. That demonstrates recovery startup, not every individual repair or reset operation. No reboot was performed during package preparation.
#>

# reagentc /boottore
# Restart-Computer

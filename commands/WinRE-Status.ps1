<#
Title: Windows 11: Install and Boot from ReFS (24H2 and Later)
Author: Darien Hawkins
Channel: Darien's Tips
Purpose: Inspect the installed operating system's Windows RE configuration.
Source: WIN11BREFS_Title-Script_20261211.txt
Preparation date: 2026-12-11
Tested environment: Darien's recorded Windows 11 24H2 build 26100.1742 ReFS installation; separately prepared NTFS recovery partition.
Usage: Run in PowerShell as administrator from the installed Windows system. Inspect Windows RE status and location.
Prerequisites: The installed Windows system and its native REAgentC utility.
Warnings: This is a read-only configuration query. It does not enable Windows RE or verify that recovery actually starts. The deliberate boot test is in WinRE-Boot_REFERENCE.ps1.
Evidence: The recording shows Enabled and partition 4. Actual values in another system may differ. No Windows execution was performed during package preparation.
#>

reagentc /info

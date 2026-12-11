REM Title: Windows 11: Install and Boot from ReFS (24H2 and Later)
REM Author: Darien Hawkins
REM Channel: Darien's Tips
REM Purpose: Query the installed Windows volume from a Windows Recovery Environment Command Prompt.
REM Source: WIN11BREFS_Title-Script_20261211.txt
REM Preparation date: 2026-12-11
REM Tested environment: Darien's recorded Windows 11 24H2 build 26100.1742 ReFS installation and its Windows RE session.
REM Usage: Open Command Prompt from Windows RE Advanced options. Confirm the installed Windows volume's drive letter, then enter the command below or run this reference file from an accessible location.
REM Prerequisites: C: is the installed Windows volume in the recording. Substitute its actual recovery-session letter if different.
REM Warnings: This command is read-only. It reports volume information; it does not repair the file system or prove that all recovery operations work. The recovery environment's own system drive is not necessarily the installed Windows volume.
REM Evidence: The recording reports File System Name: ReFS. The query was not executed during package preparation.
fsutil fsinfo volumeinfo c:

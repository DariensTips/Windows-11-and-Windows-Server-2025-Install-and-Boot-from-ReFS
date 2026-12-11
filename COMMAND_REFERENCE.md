<!--
Title: Windows 11: Install and Boot from ReFS (24H2 and Later)
Author: Darien Hawkins
Channel: Darien's Tips
Purpose: Command reference preserving the final video's demonstrated syntax, order, and execution contexts.
Source: WIN11BREFS_Title-Script_20261211.txt
Preparation date: 2026-12-11
Tested environment: Recorded isolated Hyper-V Generation 2 lab, including the primary Windows 11 24H2 build 26100.1742 installation.
Usage: Copy the relevant example into its stated shell after confirming environment-specific values.
Warnings: DiskPart formats erase the selected partition. Recovery boot commands change boot behavior and restart Windows. No unattended deployment is provided.
-->

# Command reference

**Video:** Windows 11: Install and Boot from ReFS (24H2 and Later)

**Author:** Darien Hawkins | **Channel:** Darien's Tips | **Prepared:** 2026-12-11

This reference follows the final video script. Commands are grouped by target, shell, and required permissions. The disk layout is an example from the recorded VM; the Windows verification commands are sequential checks. The recovery boot commands are a separate, deliberate operation. They are not part of a single unattended script.

## Execution map

| Section | Target | Shell | Permission and effect |
| --- | --- | --- | --- |
| 1. Partition preparation | Blank target virtual disk during Windows Setup | Command Prompt, then DiskPart | Setup administrative environment; changes partitions and erases formatted targets |
| 2. Windows version | Installed Windows | Windows PowerShell; PowerShell 7 on Windows also reported tested | Read-only query and `winver` dialog |
| 3. Windows volume and partition | Installed Windows | Same PowerShell session | Read-only storage queries |
| 4. Recovery status | Installed Windows | Administrative PowerShell | Read-only REAgentC configuration query |
| 5. Recovery boot | Installed Windows | Administrative PowerShell | Changes next boot and restarts the computer |
| 6. Volume check in recovery | Installed Windows volume, viewed from Windows RE | Windows RE Command Prompt | Read-only volume query |

## 1. Prepare the ReFS Windows and NTFS recovery partitions

**Scope:** The primary walkthrough is Windows 11 24H2, build 26100.1742, in a Generation 2 Hyper-V VM with a blank 480 GB virtual disk. Windows Setup has created the initial GPT layout. The target is **Disk 0, Partition 3** in this VM.

**Before proceeding:** Formatting erases the selected partition. Confirm the intended disk and Windows target. The partition numbers are examples; the recovery type GUID and attribute mask are technical constants.

Open Command Prompt with **Shift+F10** at the installation target screen. Start DiskPart:

```text
DISKPART
```

The following is the exact DiskPart command order from the final script:

```text
SELECT DISK 0
SELECT PARTITION 3
DETAIL PART
SHRINK DESIRED=2560
FORMAT FS=REFS QUICK
DETAIL PART
CREATE PART PRIMARY
FORMAT FS=NTFS QUICK
SET ID="DE94BBA4-06D1-4D40-A16A-BFD50179D6AC"
GPT ATTRIBUTES=0X8000000000000001
DETAIL PART
```

| Command | Purpose and expected behavior |
| --- | --- |
| `SELECT DISK 0` | Gives focus to the demonstrated target disk. Substitute the verified target number if yours differs. |
| `SELECT PARTITION 3` | Selects the existing Windows target in this VM. Its related volume also receives focus. |
| `DETAIL PART` | Displays the selected partition and associated volume information. Initially, the Windows volume is NTFS. The script uses the accepted `PART` abbreviation. |
| `SHRINK DESIRED=2560` | Requests a reduction of 2,560 MB while the Windows volume is still NTFS, leaving space for recovery. ReFS cannot be shrunk. |
| `FORMAT FS=REFS QUICK` | Quick-formats the selected Windows volume as ReFS. This is destructive. |
| `CREATE PART PRIMARY` | Creates the new primary partition in the available region and moves focus to it. In this layout, that region is the approximately 2.5 GB space just reserved. |
| `FORMAT FS=NTFS QUICK` | Quick-formats the new recovery volume as NTFS. This is destructive to that selected volume. |
| `SET ID=...` | Sets the GPT partition type to the Windows Recovery GUID. |
| `GPT ATTRIBUTES=0X8000000000000001` | Applies platform-required and no-default-drive-letter attributes. This is not a file-system setting. |
| Final `DETAIL PART` | Confirms the new recovery partition's details. |

The `CREATE PART PRIMARY` command deliberately has no `SIZE=` argument because that is the recorded command. Its size comes from the available region, not from a built-in 2.5 GB default. A different disk layout can produce a different result.

The 2 GB recovery guidance discussed in the narration is attributed to **Windows Server 2028 Preview**. It is not a universal Windows 11 minimum. The demonstrated reservation is **2,560 MB**; the required practical capacity depends on the recovery image and servicing space. See the [README's recovery-size clarification](README.md#2-reserve-recovery-space-before-formatting-as-refs).

Return to Windows Setup and refresh the drive list. Select the prepared Windows partition, **Partition 3 in this VM**, and continue the installation using its ReFS format.

**Downloadable reference:** [DiskPart-ReFS-Layout_REFERENCE.txt](commands/DiskPart-ReFS-Layout_REFERENCE.txt). Every line is prefixed with `REM` so it cannot perform this procedure if supplied directly to DiskPart. Use it as a reference for deliberate interactive entry.

## 2. Verify the installed operating system

**Target:** The newly installed Windows system. **Shell:** Windows PowerShell, standard session as demonstrated. The video also reports these checks working in PowerShell 7 on Windows.

```powershell
$SelObjProperties = @(
"EditionID"
"DisplayVersion"
"CurrentBuild"
"UBR"
)
Get-ItemProperty `
    'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion' |
    Select-Object $SelObjProperties
```

The requested properties show the edition, displayed release, build number, and update build revision. For the primary walkthrough, `CurrentBuild` and `UBR` identify **26100.1742**. Preserve the PowerShell backtick at the end of `Get-ItemProperty` when copying that multiline example.

Open the About Windows dialog:

```powershell
winver
```

The script uses these individual checks; it does not supply a consolidated verification function.

## 3. Verify the Windows file system and boot partition

**Target:** The running Windows installation. **Shell:** Continue in the same PowerShell session.

```powershell
$WindowsDrive = $env:SystemDrive.TrimEnd(':')
Get-Volume -DriveLetter $WindowsDrive |
    Format-List DriveLetter,FileSystemType,FileSystemLabel,Path
```

`$env:SystemDrive` identifies the running Windows system drive. `TrimEnd(':')` removes the colon for the `-DriveLetter` parameter. The recorded file-system result is **ReFS**. A blank file-system label is not by itself an error; the shown format command does not assign a label.

```powershell
Get-Partition -DriveLetter $WindowsDrive |
    Format-List DiskNumber,PartitionNumber,DriveLetter,IsBoot,AccessPaths
```

The same `$WindowsDrive` variable must already exist in the session. The recorded `IsBoot` value is **True**, and `AccessPaths` includes **C:\**. `IsBoot` refers to the current Windows boot partition. The separate EFI System Partition remains FAT32 and holds the UEFI startup files.

**Downloadable reference:** [Verify-WindowsReFS.ps1](commands/Verify-WindowsReFS.ps1). It preserves sections 2 and 3 in the demonstrated order. It performs no disk formatting, recovery enablement, or restart.

## 4. Query the recovery configuration

**Target:** Installed Windows. **Shell:** PowerShell **run as administrator**.

```powershell
reagentc /info
```

Inspect both **Windows RE status** and **Windows RE location**. The primary recording reports **Enabled** and a location on **partition 4**, matching the prepared recovery partition. A successful query only reports the configuration; the subsequent recovery boot is the separate startup check.

**Downloadable reference:** [WinRE-Status.ps1](commands/WinRE-Status.ps1).

## 5. Start Windows Recovery Environment

**Target:** Installed Windows. **Shell:** Continue in administrative PowerShell.

**Save work first.** These commands are not read-only. The first schedules Windows RE for the next start, and the second restarts the computer. Confirm the first command's successful result before running the second.

```powershell
reagentc /boottore
Restart-Computer
```

After restart, choose **Troubleshoot > Advanced options**. The recorded result verifies that Windows RE starts; it does not represent a test of every individual repair or reset option.

**Downloadable reference:** [WinRE-Boot_REFERENCE.ps1](commands/WinRE-Boot_REFERENCE.ps1). Both commands are commented to prevent accidental execution. No boot change or restart occurs if that reference file is executed unchanged.

## 6. Query the Windows volume from Windows RE

**Target:** The installed Windows volume. **Shell:** Command Prompt opened from Windows RE Advanced options.

```cmd
fsutil fsinfo volumeinfo c:
```

The recorded **File System Name** is **ReFS**. Here `c:` identifies the installed Windows volume in the demonstrated recovery session. Drive letters may differ in another Windows RE session; identify the intended Windows volume and substitute its actual letter if necessary.

This is a Command Prompt example, so it does not use PowerShell's `$env:` variable syntax. The running recovery environment's own system drive is not a substitute for identifying the installed Windows volume.

**Downloadable reference:** [Verify-WindowsVolume-In-WinRE.cmd](commands/Verify-WindowsVolume-In-WinRE.cmd).

## Validation boundaries and source references

- DiskPart preparation is reproduced as reference material; it was not executed during preparation of this package.
- Darien's recorded installation and recovery outcomes are the evidence for the tested configurations.
- No parameters were added to the supplied commands, and no new automation or repair procedure is introduced.
- The `REM` and `#` prefixes in the two potentially disruptive reference files are delivery safeguards; the underlying command text and order are preserved.
- The final script's `fsutil` command is `fsinfo volumeinfo`; no additional `refsinfo` query from an earlier draft has been introduced.
- See [README.md](README.md#official-references) for the complete verified Microsoft reference list and support-scope discussion.

<!--
Title: Windows 11: Install and Boot from ReFS (24H2 and Later)
Author: Darien Hawkins
Channel: Darien's Tips
Purpose: Technical companion documentation for the recorded ReFS installation walkthrough.
Source: WIN11BREFS_Title-Script_20261211.txt
Preparation date: 2026-12-11
Tested environment: Darien's isolated Hyper-V Generation 2 lab; original Microsoft evaluation and Insider Preview media.
Usage: Read the prerequisites and choose the command reference for the correct environment.
Warnings: Formatting erases the selected partition. Reboot commands change the next boot and restart Windows. Observed functionality is not a statement of Microsoft support.
-->

# Windows 11: Install and Boot from ReFS (24H2 and Later)

**Accompanying video:** https://www.youtube.com/watch?v=pnL-JHmpdqc

**Repository:** https://github.com/DariensTips/Windows-11-and-Windows-Server-2025-Install-and-Boot-from-ReFS

**Author:** Darien Hawkins | **Channel:** [Darien's Tips](https://www.youtube.com/@darienstips9409) | **Prepared:** December 11, 2026

## Overview

This walkthrough demonstrates installing Windows 11 on a Resilient File System (ReFS) Windows volume using original, unmodified Microsoft installation media and the native DiskPart utility. The primary installation uses Windows 11 24H2, build **26100.1742**, in an isolated Hyper-V virtual machine. The procedure reserves a separate NTFS recovery partition before formatting the Windows partition as ReFS, then continues through normal interactive Windows Setup.

After installation, the video verifies the operating system build, the Windows volume's file system, and the partition's `IsBoot` property. It also starts Windows Recovery Environment (Windows RE), opens its Command Prompt, and queries the installed Windows volume from that recovery environment. Additional recorded results cover other Windows 11 releases, Windows Server 2025, and Setup limitations observed with Windows 11 23H2 and Windows Server 2022.

**Evidence and support are separate.** The successful client and Windows Server 2025 installations described here are Darien's recorded lab observations. Microsoft's general [ReFS overview](https://learn.microsoft.com/en-us/windows-server/storage/refs/refs-overview) still lists bootability as unavailable, while separate [Windows Server Insider Preview deployment guidance](https://learn.microsoft.com/en-us/windows-server/storage/refs/refs-boot-windows-server-unattend) documents ReFS boot for that preview product. The preview guidance does not establish official ReFS boot support for the Windows 11 or Server 2025 configurations demonstrated here.

## Video chapters

| Time | Chapter |
| --- | --- |
| 00:00 | Introduction |
| 01:15 | Format the Windows Partition as ReFS |
| 03:07 | Verify the Windows Version and File System |
| 04:22 | Test Windows Recovery Environment |
| 05:20 | Other Tested Releases |
| 06:18 | ReFS Installation Limitations on Earlier Windows Releases |
| 07:06 | Test Environment |
| 07:39 | Thank you for watching |

## Companion files

| File | Purpose and execution context |
| --- | --- |
| [COMMAND_REFERENCE.md](COMMAND_REFERENCE.md) | Full command sequences, parameter explanations, execution environments, and expected observations. |
| [DiskPart-ReFS-Layout_REFERENCE.txt](commands/DiskPart-ReFS-Layout_REFERENCE.txt) | The demonstrated disk preparation sequence, with every line commented using `REM`. It is a passive reference, not an unattended partitioning script. |
| [Verify-WindowsReFS.ps1](commands/Verify-WindowsReFS.ps1) | The demonstrated Windows PowerShell version, volume, and partition queries. Opens `winver`; does not format a disk or change boot configuration. |
| [WinRE-Status.ps1](commands/WinRE-Status.ps1) | The demonstrated administrative `reagentc /info` query. |
| [WinRE-Boot_REFERENCE.ps1](commands/WinRE-Boot_REFERENCE.ps1) | The two demonstrated recovery boot commands, commented to prevent an accidental restart. |
| [Verify-WindowsVolume-In-WinRE.cmd](commands/Verify-WindowsVolume-In-WinRE.cmd) | The demonstrated `fsutil` query for the installed Windows volume from a Windows RE Command Prompt. |

The files preserve the final video's command syntax and order. Commands for disk preparation, ordinary verification, administrative recovery inspection, rebooting, and the recovery shell remain separate. There is no added deployment automation or consolidated function.

## Recorded applicability and results

The title's “24H2 and Later” describes the tested release range below. It does not establish compatibility with every edition, later build, hardware platform, or deployment method.

| Operating system or edition | Recorded build information | Recorded observation |
| --- | --- | --- |
| Windows 11 24H2 | **26100.1742**, original GA baseline | Primary walkthrough: installation and boot from ReFS; version and volume verification; Windows RE startup; ReFS volume query from Windows RE. |
| Windows 11 25H2 | Exact build not specified in the final script | ReFS installation and boot confirmed by Darien. |
| Windows 11 26H1 Insider Beta Preview | **28020.3562** | ReFS installation and boot confirmed. This particular demonstration uses an Insider Preview build. |
| Windows 11 26H2 | **26300.9457** | ReFS installation and boot confirmed using original Microsoft media. |
| Windows 11 Enterprise LTSC 2024 | Exact build not specified in the final script | ReFS installation and boot confirmed. |
| Windows Server 2025 GA | Base build family **26100**; full tested revision not stated in the final script | Original GA media successfully installed and booted from ReFS in Darien's testing. |
| Windows 11 23H2 | Exact build not specified in the final script | Interactive Windows Setup rejected the ReFS target and required an NTFS-formatted partition. |
| Windows Server 2022 | Exact build not specified in the final script | The same NTFS requirement appeared in interactive Windows Setup. |

The two unsuccessful cases describe the **same installation methodology used in the video**. They do not establish what every alternative deployment method might do. Similarly, the Server 2025 result does not establish that every client recovery test in this walkthrough was repeated on Server 2025.

Microsoft describes [Windows 11 26H1](https://learn.microsoft.com/en-us/windows/whats-new/windows-11-version-26h1) as a release for selected new hardware, including Snapdragon X2 Series devices. The VM result above specifically concerns the identified **Insider Beta** build. Microsoft also maps [Windows 11 Enterprise LTSC 2024](https://learn.microsoft.com/en-us/windows/whats-new/ltsc/overview) to version **24H2**.

Microsoft's [Windows 11 release information](https://learn.microsoft.com/en-us/windows/release-health/windows11-release-information) identifies the 24H2 GA baseline and the demonstrated 26H2 build. [Windows Server release information](https://learn.microsoft.com/en-us/windows/release-health/windows-server-release-info) confirms the Server 2025 build family. Those release records identify versions and builds; they do not document the ReFS boot results. The [26H1 build 28020.3562 release notes](https://learn.microsoft.com/en-us/windows-insider/release-notes/beta-26h1/preview-build-28020-3562) identify the preview build shown in the video.

## Lab environment and prerequisites

- Hyper-V **Generation 2** virtual machines using UEFI.
- A blank **480 GB virtual disk** for the primary installation walkthrough.
- Original, unmodified Microsoft **evaluation and Insider Preview installation media**, as applicable to the tested release.
- The virtual network adapter was **removed**. Windows Setup could not obtain newer components or updates over the network during the installation tests.
- Native Microsoft tools: Windows Setup, DiskPart, Windows PowerShell, `winver`, REAgentC, and `fsutil`.
- The video also reports that its verification commands work unchanged in **PowerShell 7 on Windows**. PowerShell 7 is not required for the installation procedure.

Use an empty lab target whose contents may be erased. Identify the intended disk and Windows partition before formatting. Disk numbers and partition numbers are properties of the demonstrated layout, not universal identifiers.

| Task | Environment | Permissions |
| --- | --- | --- |
| Prepare partitions | Command Prompt opened with Shift+F10 during Windows Setup, then DiskPart | Windows Setup's administrative environment |
| Inspect version, volume, and partition | Installed Windows; Windows PowerShell | Standard session as demonstrated; local policy/provider access may require elevation in another environment |
| Inspect recovery configuration | Installed Windows; PowerShell | Run as administrator |
| Schedule recovery boot and restart | Installed Windows; PowerShell | Run as administrator; save work before restarting |
| Query the installed Windows volume from recovery | Windows RE; Command Prompt | Recovery command environment |

## Partition roles and example values

The demonstration starts with Windows Setup creating its default partitions on a blank GPT disk. The Windows partition is then shrunk while it is still NTFS, reformatted as ReFS, and followed by a separately created NTFS recovery partition.

| Partition in this VM | Role | File system |
| --- | --- | --- |
| 1 | EFI System Partition (ESP), containing UEFI startup files | FAT32 |
| 2 | Microsoft Reserved (MSR) partition | No file system |
| 3 | Installed Windows operating system | ReFS after the demonstrated format |
| 4 | Windows RE tools | NTFS |

The Windows volume is ReFS; the disk does not have one file system shared by all partitions. The [UEFI/GPT deployment guidance](https://learn.microsoft.com/en-us/windows-hardware/manufacture/desktop/configure-uefigpt-based-hard-drive-partitions?view=windows-11) specifies FAT32 for the ESP. In Windows terminology, the running Windows partition is the **boot partition**, which is the partition identified by `IsBoot`. It is distinct from the EFI system partition.

| Example value | Meaning | How to adapt it |
| --- | --- | --- |
| `DISK 0` | The target virtual disk in this VM | Use the disk identified in your Setup screen; verify its selected partition details. |
| `PARTITION 3` | The Windows target in the recorded GPT layout | Use the actual Windows target partition. Do not format the ESP, MSR, or an unrelated partition. |
| `2560` | The requested shrink amount in DiskPart MB | This is the video's allocation, approximately 2.5 GB as displayed by Windows. It is not a universal minimum. |
| `PARTITION 4` in recovery output | The recovery partition created in this VM | Compare the reported Windows RE location with your actual layout. |
| `C:` in the recovery query | The installed Windows volume's letter in this VM's Windows RE session | Confirm the installed Windows volume's current letter before substituting a different one. |
| Recovery type GUID and GPT attributes | Technical constants identifying the recovery partition and its attributes | Preserve them exactly as shown. |

## Walkthrough

### 1. Create the initial layout with Windows Setup

Boot the original Microsoft media and advance to **Select location to install Windows 11**. On the blank target disk, choose **Create Partition** so that Setup creates the initial layout. In the primary VM, the Windows target is **Disk 0, Partition 3**.

Press **Shift+F10** to open Command Prompt, then start DiskPart:

```text
DISKPART
```

Select and inspect the demonstrated target:

```text
SELECT DISK 0
SELECT PARTITION 3
DETAIL PART
```

The selected Windows partition is initially NTFS. The selection must correspond to the empty target intended for this installation.

### 2. Reserve recovery space before formatting as ReFS

**Formatting in the following steps erases the selected partition. These are interactive reference commands for the blank lab installation.** The downloadable DiskPart reference is deliberately commented and should not be used as an unattended `diskpart /s` script.

Run the demonstrated sequence:

```text
SHRINK DESIRED=2560
FORMAT FS=REFS QUICK
DETAIL PART
```

`SHRINK DESIRED=2560` requests 2,560 MB of space from the end of the selected NTFS volume. DiskPart's [shrink documentation](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/shrink) explains the MB parameter and its NTFS/unformatted-volume limitation. ReFS does not support volume shrink, so the space is reserved **before** the ReFS format.

**Recovery-size clarification:** The video refers to the 2 GB guidance for **Windows Server 2028 Preview**. Microsoft's [Server preview ReFS setup guide](https://learn.microsoft.com/en-us/windows-server/storage/refs/refs-boot-windows-server-unattend) recommends 2 GB, and its [Server 2028 feature page](https://learn.microsoft.com/en-us/windows-server/get-started/whats-new-windows-server-2028) describes a recovery partition of at least 2 GB. These preview statements are not a universal Windows 11 minimum. The actual demonstration reserves **2,560 MB**. General Windows deployment guidance sizes recovery storage for the WinRE image, customizations, and free space for servicing; future image growth can still require additional capacity.

### 3. Create the separate NTFS recovery partition

Continue in the same DiskPart session:

```text
CREATE PART PRIMARY
FORMAT FS=NTFS QUICK
SET ID="DE94BBA4-06D1-4D40-A16A-BFD50179D6AC"
GPT ATTRIBUTES=0X8000000000000001
DETAIL PART
```

In this particular blank-disk layout, `CREATE PART PRIMARY` uses the trailing unallocated region produced by the shrink. Without a `SIZE=` argument, it uses the available space in its selected region; it does not intrinsically mean “create a 2.5 GB partition.” Creating the partition also moves DiskPart's focus to it. See [create partition primary](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/create-partition-primary).

The recovery type GUID identifies a Windows Recovery partition. The GPT attributes combine **platform required** and **no default drive letter**, as documented in [Deploy Windows RE](https://learn.microsoft.com/en-us/windows-hardware/manufacture/desktop/deploy-windows-re?view=windows-11). The recovery partition remains NTFS even though the Windows partition is ReFS.

Close the command environment, return to Windows Setup, and refresh the drive list. Verify that the resized Windows partition and the new recovery partition are visible. Select **Partition 3, the prepared Windows target in this VM**, and continue the installation. Keep its prepared ReFS format.

### 4. Verify the installed Windows version

After installation and sign-in, open Windows PowerShell and use the exact displayed query:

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

`CurrentBuild` and `UBR` identify the build and update revision. In the primary recording, they correspond to **26100.1742**. Open the About Windows dialog as a second visible check:

```powershell
winver
```

### 5. Verify the Windows volume and boot partition

Query the drive hosting the current Windows installation:

```powershell
$WindowsDrive = $env:SystemDrive.TrimEnd(':')
Get-Volume -DriveLetter $WindowsDrive |
    Format-List DriveLetter,FileSystemType,FileSystemLabel,Path
```

The recorded `FileSystemType` is **ReFS**. The variable derives the drive letter from the running Windows environment instead of hardcoding C: for these online queries.

Inspect the corresponding partition:

```powershell
Get-Partition -DriveLetter $WindowsDrive |
    Format-List DiskNumber,PartitionNumber,DriveLetter,IsBoot,AccessPaths
```

In the recording, `IsBoot` is **True**, and `AccessPaths` includes the **C:\** path. Microsoft's [MSFT_Partition reference](https://learn.microsoft.com/en-us/windows-hardware/drivers/storage/msft-partition) defines `IsBoot` as identifying the current boot partition. This is evidence about the running Windows partition; the ESP still uses FAT32.

The video also checks **Settings > System > Storage > Advanced storage settings > Disks & Volumes**, then the Windows volume's **Properties**. The recorded file system is ReFS and the reported volume status is Healthy. UI labels can vary by build. A Healthy status is the provider's reported state, not an exhaustive test of every file or recovery operation.

### 6. Inspect Windows RE and start it

Open **PowerShell as administrator** in the installed Windows system:

```powershell
reagentc /info
```

The recorded result reports **Enabled**, with a Windows RE location on **partition 4**, matching the separate partition created during Setup. Check the location as well as the status. [REAgentC documentation](https://learn.microsoft.com/en-us/windows-hardware/manufacture/desktop/reagentc-command-line-options?view=windows-11) describes `/info` as a query of the recovery configuration.

**The next two commands change the next boot and restart the computer. Save work and run them deliberately from the administrative session.** They are commented in the downloadable recovery-boot reference so opening or executing that file cannot unexpectedly restart the system.

```powershell
reagentc /boottore
Restart-Computer
```

`/boottore` schedules Windows RE for the next system start; `Restart-Computer` performs the restart. Confirm that REAgentC completes successfully before restarting.

Choose **Troubleshoot > Advanced options**. The recorded screen confirms that Windows RE has successfully started. From there, open **Command Prompt**.

### 7. Check the installed Windows volume from Windows RE

The Windows volume is assigned **C:** in the recorded recovery session:

```cmd
fsutil fsinfo volumeinfo c:
```

The displayed **File System Name** is **ReFS**. This is the exact query in the video; [fsutil fsinfo](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/fsutil-fsinfo) documents the volume-information operation.

Confirm the installed Windows volume's letter in your recovery session. [Windows PE drive-letter assignments can differ](https://learn.microsoft.com/en-us/windows-hardware/manufacture/desktop/winpe-identify-drive-letters?view=windows-11) from the installed operating system, so C: is not universal. The running recovery environment and the installed Windows volume are also separate targets; do not assume the recovery environment's system drive points to the installed OS.

This demonstration confirms recovery-environment startup and a successful query of the ReFS Windows volume. It does not claim that every repair, reset, restore, encryption, or update scenario was exercised.

## Earlier-release behavior and limits

Windows 11 **23H2** and Windows Server **2022** were tested with the same approach: a ReFS Windows target and a separate NTFS recovery partition. After refreshing the installation target list, Setup displayed a warning that Windows could not be installed to the selected partition. The details required an **NTFS-formatted partition**.

These are observed Setup results for the tested releases and media. Do not infer the exact build in which ReFS boot was first implemented from these comparisons alone. The demonstrated successful baseline is Windows 11 24H2 build 26100.1742.

Successful installation and boot also do not establish performance gains, support for every edition, future servicing behavior, third-party backup compatibility, or a generally supported production configuration. The video documents what was tested; Microsoft's documentation defines its stated support and preview scope.

## Troubleshooting

| Symptom or question | What to check |
| --- | --- |
| The disk or partition numbers differ from the video | Identify the intended Windows target in Setup and inspect the selected partition. The examples `0` and `3` belong to the recorded VM. |
| Shrink fails or is unavailable | The demonstrated shrink happens while the empty Windows volume is still NTFS. ReFS cannot be shrunk; repeat the intended preparation on a fresh lab target if the layout was already changed. |
| A new primary partition is larger than expected | `CREATE PART PRIMARY` has no explicit size in the video. It uses the available region; confirm that the intended trailing region is the one being used. |
| Setup requires NTFS on 23H2 or Server 2022 | This matches the recorded limitation of the standard installation method. Do not treat the walkthrough as support for those earlier releases. |
| The installed Windows volume is NTFS | Recheck the selected installation target and whether its prepared file system was subsequently changed. The recorded target remains ReFS when Setup continues. |
| `IsBoot` is False for the queried partition | Confirm that you queried the current Windows drive and the corresponding partition, rather than a separate data volume. |
| Windows RE is Disabled or points to another partition | Inspect the actual recovery location and layout. Follow [Microsoft's WinRE deployment guidance](https://learn.microsoft.com/en-us/windows-hardware/manufacture/desktop/deploy-windows-re?view=windows-11) for remediation; an Enabled state is not guaranteed simply by creating a partition. |
| The restart returns to normal Windows | Check the administrative REAgentC command's result and the recovery configuration before repeating the boot request. |
| C: does not show ReFS in Windows RE | Confirm the installed Windows volume's recovery-session drive letter before querying it. |
| A verification query is denied | Use the required local permissions. REAgentC operations in the walkthrough run from an administrative session. |
| A PowerShell 7 session is on another operating system | These verification commands rely on Windows components and storage providers. The recorded PowerShell 7 result is specifically on Windows. |

## Operational mindset

Identify the Windows, EFI, and recovery partitions by their roles before changing file systems. Verify both the installed OS volume and the recovery path after installation. Treat a successful controlled test as evidence for that configuration, while assessing support, servicing, and compatibility separately for any deployment decision.

## Official references

### ReFS and release scope

- [Resilient File System overview](https://learn.microsoft.com/en-us/windows-server/storage/refs/refs-overview)
- [Announcing ReFS Boot for Windows Server Insiders — preview announcement](https://techcommunity.microsoft.com/blog/WindowsServerNewsandBestPractices/announcing-refs-boot-for-windows-server-insiders/4496592)
- [Deploy Windows Server on a ReFS boot volume using Setup unattend — preview](https://learn.microsoft.com/en-us/windows-server/storage/refs/refs-boot-windows-server-unattend)
- [Windows Server 2028 Preview features](https://learn.microsoft.com/en-us/windows-server/get-started/whats-new-windows-server-2028)
- [Windows 11 release information](https://learn.microsoft.com/en-us/windows/release-health/windows11-release-information)
- [Windows Server release information](https://learn.microsoft.com/en-us/windows/release-health/windows-server-release-info)
- [Windows 11 26H1 Beta Preview build 28020.3562](https://learn.microsoft.com/en-us/windows-insider/release-notes/beta-26h1/preview-build-28020-3562)
- [Windows 11 26H1 Beta Preview build 28020.3711 — later build, not the recorded example](https://learn.microsoft.com/en-us/windows-insider/release-notes/beta-26h1/preview-build-28020-3711)
- [What to know about Windows 11, version 26H1 — Microsoft Windows IT Pro Blog](https://techcommunity.microsoft.com/blog/windows-itpro-blog/what-to-know-about-windows-11-version-26h1/4491941)
- [Windows 11 version 26H1 for IT professionals](https://learn.microsoft.com/en-us/windows/whats-new/windows-11-version-26h1)
- [Windows Enterprise LTSC overview](https://learn.microsoft.com/en-us/windows/whats-new/ltsc/overview)

### Partitioning and verification

- [UEFI/GPT-based hard drive partitions](https://learn.microsoft.com/en-us/windows-hardware/manufacture/desktop/configure-uefigpt-based-hard-drive-partitions?view=windows-11)
- [DiskPart](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/diskpart)
- [DiskPart shrink](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/shrink)
- [Create partition primary](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/create-partition-primary)
- [GPT attributes](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/gpt)
- [Get-Volume](https://learn.microsoft.com/en-us/powershell/module/storage/get-volume)
- [Get-Partition](https://learn.microsoft.com/en-us/powershell/module/storage/get-partition)
- [MSFT_Partition class](https://learn.microsoft.com/en-us/windows-hardware/drivers/storage/msft-partition)

### Recovery

- [Deploy Windows RE](https://learn.microsoft.com/en-us/windows-hardware/manufacture/desktop/deploy-windows-re?view=windows-11)
- [REAgentC command-line options](https://learn.microsoft.com/en-us/windows-hardware/manufacture/desktop/reagentc-command-line-options?view=windows-11)
- [WinPE drive-letter identification](https://learn.microsoft.com/en-us/windows-hardware/manufacture/desktop/winpe-identify-drive-letters?view=windows-11)
- [Fsutil fsinfo](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/fsutil-fsinfo)

## Related Darien's Tips playlists

- [Windows 11](https://www.youtube.com/playlist?list=PLLmyrX1SggDBGRUM_K7ZdFxiwjofSqEGc)
- [Storage](https://www.youtube.com/playlist?list=PLLmyrX1SggDA0NSBLx-0eDO7iC3eSpgZq)
- [Windows Server](https://www.youtube.com/playlist?list=PLLmyrX1SggDCZTHKsEdHEVojSv-rIW2lL)

## Validation and disclaimer

The lab results are attributed to Darien Hawkins's recorded walkthrough and reported testing. Preparing this companion documentation involved reviewing the final script and relevant official documentation; it did **not** involve independently running Windows Setup, modifying a virtual disk, or reproducing the recovery tests.

DiskPart formatting destroys data on the selected partition. Use the examples only after confirming the correct target and preserving any data you need. ReFS boot observed in these installations should not be represented as official Windows 11 or Windows Server 2025 support; the documented Server preview feature has its own scope and requirements.

Questions, corrections, and reproducible observations are welcome in the video comments or the repository. When reporting a result, include the operating system, edition, full build, media source, installation method, and the specific behavior observed.

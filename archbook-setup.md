# Asus Zenbook 14 (UX3405CA) Dual-Boot Master Setup Guide

**Configuration:** Windows 11 & Arch Linux (BTRFS) with Automated Snapper Rollbacks, Unified UEFI Secure Boot, and a Shared NTFS Data Drive on a 4TB NVMe SSD.

### Phase 1: Pre-Installation & Windows Configuration

**1\. Backup Factory Assets** Before touching the factory drive, copy the following to a safe external drive (like your Ventoy USB):

* C:\\eSupport\\eDriver\\Software\\SmartAMP\\Cirrus (Contains the firmware needed for Linux audio).  
* C:\\Windows\\System32\\spool\\drivers\\color\\AsusICM (Contains the factory OLED color calibration profile). 

**2\. Windows 11 Installation & Prep** Install Windows normally, but only allocate your desired space (e.g., \~2TB) for the C: partition, leaving the rest of the 4TB drive unallocated. Once in Windows, open an Administrator PowerShell and run:

| \# Disable Windows Fast StartupSet-ItemProperty \-Path "HKLM:\\SYSTEM\\CurrentControlSet\\Control\\Session Manager\\Power" \-Name HiberbootEnabled \-Value 0\# Force Windows Hardware Clock to UTCreg add "HKEY\_LOCAL\_MACHINE\\System\\CurrentControlSet\\Control\\TimeZoneInformation" /v RealTimeIsUniversal /d 1 /t REG\_DWORD /f |
| :---- |

*Verify BitLocker is suspended or disabled in the Control Panel.*

### Phase 2: Arch Linux Partitioning

Boot into the Arch Linux Live ISO via Ventoy. Connect to Wi-Fi (iwctl) and sync the system clock immediately to prevent PGP key errors:

| timedatectl set-ntp true |
| :---- |

**1\. Create Partitions (cfdisk /dev/nvme0n1)** Allocate the remaining unallocated space into three new partitions:

* **Linux Swap:** 32GB (Type: Linux swap)  
* **Arch Root:** 1TB (Type: Linux filesystem)  
* **Shared Data:** 1.7TB (Type: Microsoft basic data) *(Assuming layout: p1=EFI, p2/p3/p4=Windows, p5=Swap, p6=Arch BTRFS, p7=Shared NTFS).* 

**2\. Format Partitions**

| mkswap /dev/nvme0n1p5swapon /dev/nvme0n1p5mkfs.btrfs \-f /dev/nvme0n1p6mkfs.ntfs \-f \-L SharedData /dev/nvme0n1p7 |
| :---- |

### Phase 3: BTRFS Subvolumes & Mounting

Create the subvolumes required for safe Snapper rollbacks.

| \# Temporarily mount the BTRFS rootmount /dev/nvme0n1p6 /mnt\# Create standard subvolumesbtrfs subvolume create /mnt/@btrfs subvolume create /mnt/@homebtrfs subvolume create /mnt/@snapshotsbtrfs subvolume create /mnt/@var\_logbtrfs subvolume create /mnt/@pkg\# Unmount the temporary rootumount /mnt\# Remount with optimized BTRFS compression flagsmount \-o noatime,compress=zstd,space\_cache=v2,subvol=@ /dev/nvme0n1p6 /mntmkdir \-p /mnt/{boot,home,.snapshots,var/log,var/cache/pacman/pkg,media/shared}\# Mount subvolumesmount \-o noatime,compress=zstd,space\_cache=v2,subvol=@home /dev/nvme0n1p6 /mnt/homemount \-o noatime,compress=zstd,space\_cache=v2,subvol=@snapshots /dev/nvme0n1p6 /mnt/.snapshotsmount \-o noatime,compress=zstd,space\_cache=v2,subvol=@var\_log /dev/nvme0n1p6 /mnt/var/logmount \-o noatime,compress=zstd,space\_cache=v2,subvol=@pkg /dev/nvme0n1p6 /mnt/var/cache/pacman/pkg\# Mount Windows EFI and Shared NTFS drivemount \--mkdir /dev/nvme0n1p1 /mnt/bootmount \-t ntfs3 /dev/nvme0n1p7 /mnt/media/shared |
| :---- |

### Phase 4: Base System Installation

Ensure the Arch Linux PGP keyring is up to date, then install the core OS along with the specific drivers for the Zenbook's hardware (Intel Arc 140T, NumberPad, etc.).

| \# Refresh Keyringpacman-key \--initpacman-key \--populate archlinuxpacman \-Sy archlinux-keyring\# Install Base System and Driverspacstrap \-K /mnt base base-devel linux linux-headers linux-firmware nano networkmanager grub efibootmgr sbctl intel-ucode intel-media-driver vulkan-intel i2c-tools colord btrfs-progs snapper snap-pac grub-btrfs inotify-tools ntfs-3g os-prober |
| :---- |

### Phase 5: System Configuration

**1\. Generate fstab and enter the new OS**

| genfstab \-U /mnt \>\> /mnt/etc/fstabarch-chroot /mnt |
| :---- |

**2\. Basic Setup**

| \# Timezone & Clockln \-sf /usr/share/zoneinfo/Asia/Kolkata /etc/localtimehwclock \--systohc\# Localeecho "en\_US.UTF-8 UTF-8" \> /etc/locale.genlocale-genecho "LANG=en\_US.UTF-8" \> /etc/locale.conf\# Hostnameecho "zenbook-arch" \> /etc/hostname |
| :---- |

### Phase 6: Snapper Initialization

Trick Snapper into using the independent @snapshots subvolume (preventing snapshots from wiping themselves during a system restore).

| umount /.snapshotsrm \-rf /.snapshots snapper \--no-dbus \-c root create-config / btrfs subvolume delete /.snapshots mkdir /.snapshotsmount \-achmod 750 /.snapshots |
| :---- |

### Phase 7: Bootloader & Secure Boot Configuration

Configure GRUB to recognize BTRFS snapshots and Windows 11, then sign the bootloader cryptographically. **1\. Enable os-prober for Windows detection:** Edit /etc/default/grub and uncomment/add: GRUB\_DISABLE\_OS\_PROBER=false **2\. Install and Sign Bootloader:**

| \# Create custom keyssbctl create-keys\# Install GRUBgrub-install \--target=x86\_64-efi \--efi-directory=/boot \--bootloader-id=GRUB \--modules="tpm" \--disable-shim-lock\# Take baseline snapshot before generating the menusnapper \-c root create \-d "Base System Setup Complete"\# Generate GRUB Menugrub-mkconfig \-o /boot/grub/grub.cfg\# Cryptographically sign the binariessbctl sign \-s /boot/vmlinuz-linuxsbctl sign \-s /boot/EFI/GRUB/grubx64.efi |
| :---- |

**3\. Enable Services:**

| systemctl enable NetworkManager snapper-timeline.timer snapper-cleanup.timer grub-btrfsd |
| :---- |

### Phase 8: User Configuration

Create the primary user account and grant sudo privileges.

| useradd \-m \-G wheel \-s /bin/bash nilanjanpasswd nilanjan\# Uncomment %wheel ALL=(ALL:ALL) ALL in the following:EDITOR=nano visudo  |
| :---- |

### Phase 9: Secure Boot BIOS Lockdown

1. Set the root password (passwd), exit the chroot, umount \-R /mnt, and reboot.  
2. Boot directly into the Asus UEFI/BIOS (F2).  
3. Navigate to **Security \> Secure Boot** and select **Delete All Secure Boot Variables** (Resets to Setup Mode).  
4. Save and reboot into Arch Linux.  
5. Open a terminal as your user, and inject the keys:

| sudo sbctl enroll-keys \-msudo sbctl status |
| :---- |

6. Reboot into the BIOS one final time, and switch Secure Boot to **Enabled**.


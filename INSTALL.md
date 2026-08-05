# Manual Installation Guide (NixOS Flake, Sway + Home Manager)

This guide walks through a fresh install from the NixOS minimal ISO using this flake, targeting a laptop with hybrid Intel/NVIDIA graphics.

## I. Boot the Installer

Boot the NixOS minimal ISO and log in as root.

Check network connectivity:

```bash
ping -c 3 google.com
```

Install git so you can pull the flake:

```bash
nix-env -iA nixos.git
```

## II. Partition the Disk (EFI/GPT)

The examples below assume your disk is `/dev/sda`. Check your own device name first:

```bash
lsblk
```

Partition with `gdisk`:

```bash
gdisk /dev/sda
```

Layout:
- P1 (EFI): 512M, type `EF00`
- P2 (swap): 8G, type `8200`
- P3 (root): remaining space, type `8300`

`gdisk` commands:

```
o          # create a new GPT table
n          # new partition
1          # partition number
[Enter]    # first sector (default)
+512M      # size
EF00       # EFI System type
n          # new partition
2          # partition number
[Enter]    # first sector (default)
+8G        # size
8200       # Linux swap type
n          # new partition
3          # partition number
[Enter]    # first sector (default)
[Enter]    # last sector (remaining space)
8300       # Linux filesystem type
w          # write changes and exit
y          # confirm
```

Create the filesystems:

```bash
mkfs.fat -F 32 /dev/sda1   # EFI partition
mkswap /dev/sda2           # swap partition
mkfs.ext4 -L nixos /dev/sda3  # root partition
```

Enable swap:

```bash
swapon /dev/sda2
```

## III. Mount the Filesystems

```bash
mount /dev/sda3 /mnt
mkdir -p /mnt/boot
mount /dev/sda1 /mnt/boot
```

Verify:

```bash
mount | grep /mnt
```

## IV. Copy the Flake to Disk

```bash
cd /mnt
git clone https://github.com/aethrox/swaynix.git nixos
cd nixos
```

Using your own fork instead:

```bash
git clone https://github.com/YOUR_USERNAME/swaynix.git nixos
cd nixos
```

### Check hardware bus IDs (critical step)

For hybrid NVIDIA graphics to work, verify and adjust the bus IDs:

```bash
lspci -k | grep -A 3 -E "(VGA|3D)"
```

Example output:

```
00:02.0 VGA compatible controller: Intel Corporation UHD Graphics 630
01:00.0 VGA compatible controller: NVIDIA Corporation TU116M [GeForce GTX 1660 Ti Mobile]
```

In this case:
- Intel: `PCI:0:2:0` (converted from `00:02.0`)
- NVIDIA: `PCI:1:0:0` (converted from `01:00.0`)

Edit the bus IDs:

```bash
nano nixos/hardware.nix
```

```nix
hardware.nvidia.prime = {
  offload.enable = true;
  nvidiaBusId = "PCI:1:0:0";      # your NVIDIA bus ID
  intelBusId = "PCI:0:2:0";       # your Intel bus ID
};
```

Bus ID format: `lspci` reports `01:00.0` → NixOS expects `PCI:1:0:0` (and similarly `00:02.0` → `PCI:0:2:0`). Wrong bus IDs can prevent the system from booting correctly or cause graphics issues.

### Change the username (optional)

To replace the default `user` username:

```bash
nano nixos/users.nix
```

```nix
users.users.YOUR_USERNAME = {
  isNormalUser = true;
  description = "Your description";
  extraGroups = [ "wheel" "video" "audio" "networkmanager" ];
  shell = pkgs.zsh;
};
```

Update the username in `flake.nix` and `home/home.nix` as well.

## V. Run the Installer

Generate baseline hardware config (optional — filesystems are managed by the flake, but this can be useful for some hardware settings):

```bash
nixos-generate-config --root /mnt --no-filesystems
```

Run the install:

```bash
nixos-install --flake /mnt/nixos#nixos-laptop
```

This will:
1. Fetch flake dependencies
2. Build the system configuration
3. Install the system to `/mnt`

You'll be prompted for a root password during install. Set the user password too:

```bash
passwd user
```

Or, if you changed the username:

```bash
passwd YOUR_USERNAME
```

## VI. Finish Up

Reboot and remove the installation media:

```bash
reboot
```

### First login

Start Sway manually:

```bash
sway
```

Update the system later:

```bash
cd ~/nixos  # or wherever your flake lives
sudo nixos-rebuild switch --flake .#nixos-laptop
```

Update Home Manager:

```bash
home-manager switch --flake ~/nixos#user
```

## VII. Troubleshooting

**Flake errors:**

```bash
cd /mnt/nixos
nix flake update
```

**NVIDIA bus ID errors:** re-check bus IDs with `lspci`, fix `hardware.nix`, retry.

**Network issues during install:**

```bash
systemctl start NetworkManager
```

**System won't boot:**
- Graphics issues: re-check bus IDs, review `hardware.nix`, or try booting with Intel graphics only.
- Boot issues: confirm the EFI partition is mounted correctly and `boot.loader.systemd-boot.enable = true`.

## VIII. Notes

**Security:** the default config sets `security.sudo.wheelNeedsPassword = false` (passwordless sudo). For multi-user systems, set this to `true` in `nixos/users.nix`.

**Unfree packages:** `allowUnfree = true` is already set in `flake.nix` for Google Chrome and similar packages.

**Config location:** after install, your flake lives wherever you cloned it (e.g. `/etc/nixos` or `~/nixos`).

**Starting Sway:** there's no display manager, so Sway doesn't start automatically. Run `sway` manually each session, or add this to `~/.zprofile` / `~/.bash_profile`:

```bash
if [ -z "$DISPLAY" ] && [ "$(tty)" = "/dev/tty1" ]; then
  exec sway
fi
```

## IX. Quick Reference

```bash
# View disk partitions
lsblk

# Check bus IDs
lspci -k | grep -A 3 -E "(VGA|3D)"

# Clone the flake
git clone https://github.com/aethrox/swaynix.git nixos

# Run the installer
nixos-install --flake /mnt/nixos#nixos-laptop

# Rebuild the system
sudo nixos-rebuild switch --flake .#nixos-laptop

# Update Home Manager
home-manager switch --flake .#user
```

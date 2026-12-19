# negineri dotfiles

dotfiles powerd by [chezmoi](https://www.chezmoi.io/)

## ドキュメント

- [設定・ゲームセーブのバックアップ](docs/backup.md)

## Requirements

- for mac
  - Xcode Command Line Tools
- for linux
  - curl
  - git
  - unzip (for client)

## setup

### for mac client

```text
PATH="$HOME/bin:$HOME/.local/bin:$PATH" sh -c "$(curl -fsLS get.chezmoi.io)" -- init --apply https://github.com/negineri/dotfiles.git
open ~/.config/chrome-extensions
```

#### mac client after

- [Installation :: Better BibTeX for Zotero](https://retorque.re/zotero-better-bibtex/installation/)
- [Bitwarden (Browser Integration)](https://apps.apple.com/jp/app/bitwarden/id1352778147?mt=12)
- [Amphetamine](https://apps.apple.com/jp/app/amphetamine/id937984704?mt=12)
- [Battery Monitor](https://apps.apple.com/jp/app/battery-monitor-health-info/id836505650?mt=12)
- [LINE](https://apps.apple.com/jp/app/line/id539883307?mt=12)

### for linux server

```text
PATH="$HOME/bin:$HOME/.local/bin:$PATH" sh -c "$(curl -fsLS get.chezmoi.io)" -- init --promptDefaults --apply https://github.com/negineri/dotfiles.git
```

### for windows client

Run the following in an **elevated (administrator) PowerShell**. The install scripts then run
without any UAC prompt; from a non-elevated shell each elevated step shows a UAC prompt, and a
missed prompt stalls `chezmoi init` until the step times out.

```text
winget install -e --id twpayne.chezmoi
winget install -e --id Git.Git
# restart shell (elevated PowerShell again)
chezmoi init --apply https://github.com/negineri/dotfiles.git
```

#### installing a package whose installer hash does not match

When a vendor replaces an installer before its winget manifest is updated, `winget install` fails
with `Installer hash does not match` and the install script exits 1. Verify the installer from
the vendor's site first, then skip the hash check for that package only, for one run:

winget refuses `--ignore-security-hash` in an elevated shell (`this cannot be overridden when
running as admin`), so enabling the setting needs an elevated PowerShell but the install itself
must run from a **normal (non-elevated) PowerShell**. Packages that need elevation
(`elevate: true`) still show a UAC prompt there.

```text
# 1. elevated PowerShell: allow the override
winget settings --enable InstallerHashOverride

# 2. normal (non-elevated) PowerShell: install only that package, skipping the check
$env:CHEZMOI_WINGET_IGNORE_HASH = "LeawoSoftware.Blu-rayPlayer"   # comma-separated package ids
chezmoi apply
Remove-Item Env:CHEZMOI_WINGET_IGNORE_HASH

# 3. elevated PowerShell: restore the default
winget settings --disable InstallerHashOverride
```

- the variable only applies to the shell it is set in, and only to the listed ids; every other package stays verified
- the script prints a `WARNING` line for each package installed without verification

#### windows client after

- mount the network drive N: on WSL Debian at `/mnt/n` (`nofail` keeps WSL booting while N: is disconnected; run `sudo mount /mnt/n` after reconnecting)

```text
wsl -d Debian -u root -- sh -c 'mkdir -p /mnt/n && grep -q "^N: " /etc/fstab || echo "N: /mnt/n drvfs defaults,uid=1000,gid=1000,nofail 0 0" >> /etc/fstab'
wsl -d Debian -u root -- mount /mnt/n
```

## profiles

- windows_client
- darwin_client
- debian_client
- debian_server

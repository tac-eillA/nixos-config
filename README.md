<p align="center">
  <img src="img/readme/nixos-logo.png" alt="NixOS logo" width="180">
</p>

<h1 align="center">NixOS Configuration</h1>

<p align="center">
  A modular NixOS configuration for workstations and servers.
</p>

This repository uses Nix flakes to define each host. The flake discovers each
`hosts/<name>/configuration.nix` file, derives the hostname from its directory,
and imports the adjacent hardware configuration. Each host selects a profile
and supplies its address, roles, firewall rules, and overrides. Shared
modules are in `modules/`.

> [!IMPORTANT]
> This repository contains personal host configurations and encrypted secrets.
> Use the share-safe host template for a new system. The template does not
> contain SOPS secrets and is not a host output.

## Start here

- [Install a new or existing host](INSTALLATION.md).
- [Configure role-based hosts and services](ROLE-BASED-HOSTS.md).
- [Configure the GNOME desktop](modules/home/gnome.nix).

## Features

- NixOS configurations for workstations and servers.
- Per-host configuration in each host folder.
- Workstation and server profiles with shared module imports.
- GNOME with declarative desktop settings and keybindings.
- SOPS and Age secret management for configured hosts.
- Service roles for Authentik, DNS, Forgejo, Caddy proxying, and Vaultwarden.
- Source-restricted firewall rules for server services and administration.

![GNOME desktop with a browser, terminal, media player, and audio controls](img/readme/fullscreen_browser_cider_terminal.png)

![GNOME desktop with a browser and the Zed editor](img/readme/fullscreen_browser_zed.png)

## Repository map

| Path | Content |
| --- | --- |
| `flake.nix` | Flake inputs and automatic host discovery |
| `hosts/` | Per-host configuration and hardware files |
| `templates/host/` | Share-safe host template |
| `modules/core/` | Settings shared by every host |
| `modules/profiles/` | Server, DNS and workstation profiles |
| `modules/desktop/` | GNOME, login, audio, gaming, printing and hardware support |
| `modules/development/` | CLI tools, workstation development, LM Studio and remote access |
| `modules/packages/` | Desktop apps, Flatpaks and pinned AppImages |
| `modules/networking/` | Source-restricted firewall policy |
| `modules/home/` | Home Manager and desktop settings |
| `modules/roles/` | Directory-based server workload roles |
| `modules/secrets/` | SOPS declarations and Age settings |
| `scripts/` | Installation and administration scripts |

## Common operations

Evaluate every host and run the firewall assertions without building the systems:

```console
nix flake check --no-build --show-trace
```

Activate the current host configuration:

```console
sudo nixos-rebuild switch --flake ~/nixos-config#$(hostname)
```

Build the current host configuration for the next boot:

```console
sudo nixos-rebuild boot --flake ~/nixos-config#$(hostname)
```

After the first configuration, open a new shell session. The configuration
provides `update`, `rebuild`, `rebuild-boot`, and `garbage` aliases. The
`update` alias updates `flake.lock`; it does not rebuild the system.

## Secrets

This repository uses `sops-nix` with the Age key at:

```text
/var/lib/sops-nix/age-key.txt
```

Do not commit an unencrypted secret or an Age private key. Role modules declare
their SOPS files and restart targets.

## Desktop documentation

Press **Super + Shift + W** to pick a wallpaper in GNOME Appearance.
Add JPEG, PNG, or WebP files directly to `img/wallpaper/`, run
`git add img/wallpaper/<filename>`, and rebuild to include them in the picker.
GNOME remembers the selection across rebuilds. Keep the selected file's name
stable. New profiles start with `oilPainting.jpg`. You can also run
`set-wallpaper FILE` to use an image outside the gallery.

The two additional Monets are [Autumn on the Seine, Argenteuil](https://commons.wikimedia.org/wiki/File:Autumn_on_the_Seine,_Argenteuil_by_Claude_Monet,_High_Museum_of_Art.jpg)
and [Garden at Sainte-Adresse](https://commons.wikimedia.org/wiki/File:Garden_at_Sainte-Adresse_MET_DT48.jpg).

### Desktop app updates

Run `update-apps` to refresh ChatGPT with Codex, OpenCode Desktop, Helium,
LM Studio (Pythia only), and T3 Code stable and nightly. The command defaults
to `~/nixos-config` and accepts an optional repository path. Before the first
rebuild, run `./scripts/update-apps .` from the repository instead.

Commit or stash pending edits to [the pins](modules/packages/app-versions.json)
before updating. Review the resulting diff and rebuild to apply it.

OpenCode Desktop and ChatGPT use nixpkgs when its version matches or exceeds
the pinned release. Otherwise OpenCode uses its upstream AppImage and ChatGPT
uses the stable amd64 package from [OpenAI’s Debian repository](https://persistent.oaistatic.com/codex-app-prod/linux/deb/dists/stable/main/binary-amd64/Packages)
with the nixpkgs launcher. The standalone `codex` and `opencode` commands
follow the flake lock.

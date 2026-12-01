<p align="center">
  <img src="img/readme/nixos-logo.png" alt="Scylla NixOS logo" width="180">
</p>

<h1 align="center">Scylla</h1>

<p align="center">
  A NixOS configuration for workstations and Podman servers.
</p>

Scylla uses Nix flakes to define each host. The flake discovers each
`hosts/<name>/configuration.nix` file. Each host imports one profile and its
hardware configuration. Shared modules are in `modules/`.

## Profiles

The workstation profile provides KDE Plasma and Hyprland with Noctalia Shell.
SDDM starts KDE by default. Select Hyprland from the session menu when required.
The shared wallpaper configures both desktops, both lock screens, and SDDM.

Every workstation installs NVIDIA and AMD graphics support. This common
configuration supports each workstation without a host-specific GPU option.
The workstation profile also includes development tools, games, desktop
applications, Home Manager, Flatpak, and Tailscale.

The server profile provides OpenSSH, Tailscale, Podman, and Podman Compose.
It declares no application containers or other workload roles. Add workloads
to a separate configuration when required.

## Hosts

- `athena`: Framework laptop.
- `artemis`: workstation.
- `pythia`: remote KDE workstation with Sunshine.

Pythia uses the common workstation profile. Its Sunshine module adds automatic
login, remote-session locking, and Tailscale access. See its host README for
connection instructions.

## Start here

- [Install a new or existing host](INSTALLATION.md).
- [Connect to Pythia](hosts/pythia/README.md).

## Repository map

| Path | Content |
| --- | --- |
| `flake.nix` | Flake inputs and automatic host discovery |
| `hosts/` | Host selection and generated hardware files |
| `templates/host/` | Template for a new host |
| `modules/core/` | Settings shared by every host |
| `modules/profiles/` | Workstation and server composition |
| `modules/desktop/` | Desktop sessions, graphics, and hardware support |
| `modules/features/` | Development, gaming, Sunshine, and system features |
| `modules/packages/` | Applications, browsers, and Flatpak packages |
| `modules/home/scylla/` | Home Manager and desktop settings |
| `scripts/` | Installation script |

## Common operations

Check every configured host without building it:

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

Open a new shell after the first configuration. The configuration provides
`update`, `rebuild`, `rebuild-boot`, and `garbage` aliases. The `update` alias
updates `flake.lock`. It does not rebuild the system.

## GitHub authentication

Authenticate GitHub CLI separately on each workstation:

```console
gh auth login
gh auth setup-git
```

The repository does not manage credentials or encrypted secrets.

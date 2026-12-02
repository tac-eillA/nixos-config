# Scylla

NixOS workstations and Podman servers. Hosts are discovered from
`hosts/<name>/configuration.nix`; each imports a profile, its hardware config,
and a graphics module.

## Hosts

| Host | Role | Graphics |
| --- | --- | --- |
| `athena` | Framework laptop | AMD |
| `artemis` | Workstation | NVIDIA |
| `pythia` | Remote KDE workstation (Sunshine) | AMD |

## Profiles

- `workstation`: KDE Plasma and Hyprland/Noctalia, development, games, Flatpak,
  Tailscale.
- `server`: OpenSSH, Tailscale, Podman. Not currently used by a host.

## Add a host

1. Create `hosts/<name>/configuration.nix` importing a profile and a graphics
   module.
2. Generate the hardware file:

   ```console
   sudo nixos-generate-config --show-hardware-config > hosts/<name>/hardware-configuration.nix
   ```

3. Install:

   ```console
   sudo nixos-rebuild boot --install-bootloader --flake ~/nixos-config#<name>
   ```

## Commands

```console
nix flake check --no-build
sudo nixos-rebuild switch --flake ~/nixos-config#$(hostname)
sudo nixos-rebuild boot --flake ~/nixos-config#$(hostname)
nix flake update
```

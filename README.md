# NixOS configuration

My NixOS flake for GNOME workstations and servers. Each machine has its own
[host configuration](hosts/). Shared settings live in [modules](modules/).

## Setup

On an existing NixOS system, run `./scripts/install.sh` from the repo root.
Choose **Default** for a new host or **Other** for an existing one.
Workstations and some server roles need the host’s Age key at
`/var/lib/sops-nix/age-key.txt`.

The script installs the bootloader and builds the next boot configuration.
Reboot after it succeeds.

## Rebuild

Stage any new host files with `git add`, then run this from the repo root.

```sh
sudo nixos-rebuild switch --flake ".#$(hostname)"
```

See [server roles](ROLE-BASED-HOSTS.md) and [GNOME settings](modules/home/gnome.nix).

# Pythia

Pythia is a remote KDE workstation for the GMKtec EVO-X2.

## Hardware

Generate `hardware-configuration.nix` on Pythia with `nixos-generate-config`.
Do not copy a hardware file from another host.

## Remote desktop

Set the primary user's password before the first reboot. Use the local console
if this is a new account:

```console
sudo passwd allison
```

Pythia starts KDE automatically and logs in the primary user.
Sunshine captures the KDE session with KMS and encodes with VAAPI.
Sunshine accepts connections only on the Tailscale interface.

## First connection

Join the Tailscale network:

```console
sudo tailscale up
```

Open `https://pythia:47990` from the tailnet.
Create a Sunshine account.
Add `pythia` to Moonlight and complete pairing.

## Scope

Pythia does not run LM Studio or T3 Code.

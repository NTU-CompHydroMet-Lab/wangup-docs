# Troubleshooting

## Access

??? question "The Portal opens but refuses my account after sign-in"
    Check the username on the sign-in page. If it is yours, send the [administrator](../maintainer/team.md) your username, the time and the error message.

??? question "I cannot receive a code or I lost my MFA device"
    Check your university inbox and spam folder. For email changes, use the newest code. If you lost access to your mailbox or device, [contact a maintainer](../maintainer/team.md#maintainer).

??? question "DSM times out with both One-Click VPN and Tailscale connected"
    If you can safely pause Tailscale, retry DSM with One-Click alone. Need both VPNs? [Compare the DNS results](onboard/access.md#check-vpn-dns) before [setting up split DNS for MagicDNS and Tailscale Serve](onboard/access.md#keep-tailscale-serve-and-magicdns).

??? question "SSH fails on the way to a compute host"
    If `wangup-jump` rejects the key, [upload your public key](onboard/account.md#upload-your-ssh-key) and check the username and key in [both SSH entries](onboard/access.md#ssh). If only the container fails, check its [published port](onboard/development.md#containers).

??? question "SSH reports a changed host key"
    Stop. Ask a maintainer to verify the hostname and fingerprint independently. Update the affected known-host entry only after confirmation.

## Storage and compute

??? question "My project disappeared when I switched hosts"
    Compare `hostname` and `pwd -P`. Each host has a separate local home. Check [the NAS paths](storage/overview.md#locations) and run `findmnt -T "/home/NAS/house/$USER-$(id -u)"` before creating a new directory.

??? question "A container cannot read a file that the host can"
    Check the paths and `keep-groups` in the [lab Compose file](containers/lab-images.md#recommended-compose-file). If only the container fails, send the host name, container name and path to a [maintainer](../maintainer/team.md).

??? question "Which host has enough GPU memory?"
    Check the [hardware table](../infrastructures/computing-specs.md) and use `nvidia-smi` on the selected machine. For multi-node or scheduled work use [HPC](../hpc/overview.md).

## Stale image { #stale-image }

Check the image digest with `podman image inspect IMAGE --format '{{.Digest}}'`. Pull the exact registry reference and compare its digest with Harbor. A running container keeps the image it started with. Save work to a mounted directory before recreating the affected service.

# Troubleshooting

## Access

??? question "The Portal opens but refuses my account after sign-in"
    Confirm you selected your own lab account. Ask the administrator to check `team` membership, directory status and any identity conflict. Include your username and time of failure. Do not forward the callback URL.

??? question "I cannot receive a code or I lost my MFA device"
    Check the destination and spam folder. For a Portal email change, use the latest code. If you cannot access your registered mailbox or any enrolled factor, contact the [maintainer](../maintainer/team.md#maintainer) for account recovery.

??? question "Lab names resolve publicly while VPN is connected"
    Compare the [system lookup and lab resolver](onboard/access.md#vpn). Test a full MagicDNS name separately.

??? question "SSH fails on the way to a compute host"
    Run `ssh -v up3080` to see which host rejected your key. Check your username and key against the [SSH example](onboard/access.md#ssh). If only the container fails, check its [published port](onboard/development.md#containers).

??? question "SSH reports a changed host key"
    Stop. Ask a maintainer to verify the hostname and fingerprint independently. Update the affected known-host entry only after confirmation.

## Storage and compute

??? question "My project disappeared when I switched hosts"
    Compare `hostname` and `pwd -P`. Each host has a separate local home. Check [the NAS paths](storage/overview.md#locations) and run `findmnt -T "/home/NAS/house/$USER"` before creating a new directory.

??? question "A container cannot read a file that the host can"
    Compare `id`, the bound path and the member's group permissions. See [rootless Podman](containers/use-podman.md). Never broaden permissions on the dataset to mask a mount problem.

??? question "Which host has enough GPU memory?"
    Check the [hardware table](../infrastructures/computing-specs.md) and use `nvidia-smi` on the selected machine. For multi-node or scheduled work use [HPC](../hpc/overview.md).

## Stale image { #stale-image }

Check the image digest with `podman image inspect IMAGE --format '{{.Digest}}'`. Pull the exact registry reference and compare its digest with Harbor. A running container keeps the image it started with. Save work to a mounted directory before recreating the affected service.

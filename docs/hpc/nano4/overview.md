# Nano4

Use [the Nano4 login and transfer guide](https://man.twcc.ai/@nano4-manual/BydP-_lvZg) for access restrictions. Connect with `ssh HPC_USER@nano4.nchc.org.tw` for submission or `sftp -P 2222 HPC_USER@nano4.nchc.org.tw` for data transfer.

## Match the architecture

H200 and login nodes use x86-64. GB200 uses Arm. In the target allocation run `srun uname -m`. For GB200 expect `aarch64`. Build native extensions and select container images for that architecture. See the [Nano4 manual](https://man.twcc.ai/@nano4-manual/S1gcaUewbe) for node types and queue limits.

Verify quota and retention for `/home` and `/work`. Test one GPU with the intended image and a small sample before scaling. See [Slurm](../slurm.md).

# Nano4

Use the same host for [Nano4 login and transfers](https://man.twcc.ai/@nano4-manual/BydP-_lvZg). SFTP uses port **2222**.

```bash
ssh HPC_USER@nano4.nchc.org.tw
```

```bash
sftp -P 2222 HPC_USER@nano4.nchc.org.tw
```

## Match the architecture

H200 and login nodes use x86-64. GB200 uses Arm. In the target allocation run `srun uname -m`. For GB200 expect `aarch64`. Build native extensions and select container images for that architecture. See the [Nano4 manual](https://man.twcc.ai/@nano4-manual/S1gcaUewbe) for node types and queue limits.

Verify quota and retention for `/home` and `/work`. Test one GPU with the intended image and a small sample before scaling. See [Slurm](../slurm.md).

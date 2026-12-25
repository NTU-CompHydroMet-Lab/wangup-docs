# Nano5

Consult the [AI-Pilot manual](https://man.twcc.ai/@AI-Pilot/manual) for the active GPU queues, per-project limits, transfer protocol and scratch policy. Use `ssh HPC_USER@nano5.nchc.org.tw` for sign-in. Check the transfer service on port 2222 for file staging.

Select a queue for the required GPU and walltime. In a short allocation, check `srun nvidia-smi`, framework device detection and the visibility of input files. Record the per-device memory requirement and checkpoint interval before submitting a larger run. See [GPU containers](../containers.md).

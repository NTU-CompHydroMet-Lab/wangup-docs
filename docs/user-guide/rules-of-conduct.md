# Shared resource etiquette

Check GPU use with `nvidia-smi`, memory with `free -h` and CPU load with `htop` before starting a job. Coordinate long runs and full-device reservations in [Discord · 哈啦區](https://discord.com/channels/1085232801722421258/1154264028823166976). Cap workers and threads, watch memory and checkpoint progress. Contact the job owner about a conflict.

Use [shared datasets](storage/datasets.md) in place. Monitor personal storage and local caches. Confirm results are safely stored before retiring a workspace. Only stop your own processes and remove resources you own.

Protect private keys and service credentials. A port published on the compute LAN may be reachable by other lab members through the bastion. Bind private development tools to loopback or enable authentication and restrict access.

Report service failures and lost credentials [privately](../maintainer/team.md). Include a time and the affected machine. Keep sensitive data out of screenshots and logs.

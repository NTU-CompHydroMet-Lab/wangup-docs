# Forerunner 1

Choose the CPU architecture before building binaries or selecting a container. For x86 login use `f1-ilgn01.nchc.org.tw` or `f1-ilgn02.nchc.org.tw`. Use SFTP on `f1-dtn01.nchc.org.tw` or `f1-dtn02.nchc.org.tw` to [stage inputs](../transfer.md).

Verify the architecture on the allocated node with `srun uname -m`. For distributed jobs, test a small MPI run with the site's compiler and MPI modules. Check the [Forerunner 1 manual](https://man.twcc.ai/@f1-manual/manual) for supported node types, work paths and purge policy.

# Taiwania 3

Use the [Taiwania 3 manual](https://man.twcc.ai/@TWCC-III-manual/H1bEXeGcu) to choose the Intel or AMD environment and compatible software modules.

| Purpose | Host |
| --- | --- |
| Intel login | `twnia3.nchc.org.tw` |
| AMD login | `twnia3a.nchc.org.tw` |
| Transfer | `t3-x1.nchc.org.tw` or `t3-x2.nchc.org.tw` |

On a [small allocation](../quickstart.md), inspect CPU topology with `srun -n 1 lscpu`. For a threaded job start with one task and set the thread count to the allocated CPUs per task. Benchmark a representative input before increasing the allocation. Verify scratch retention and export important outputs.

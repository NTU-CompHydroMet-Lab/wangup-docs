# Get HPC access

Register at [NCHC iService](https://iservice.nchc.org.tw/) and complete its identity checks. Ask the project owner to confirm your membership, service allocation and compute budget. WangUp SSH keys and Portal MFA apply to the lab. Follow the NCHC enrollment steps for your system credentials and second factor.

Before the first run, collect the service username, allowed source networks, login and transfer hosts, active billing account, permitted partition and project storage path. Verify the first SSH fingerprint using an independent NCHC source.

??? example "Screenshot placeholder · NCHC allocation"
    ![NCHC allocation (placeholder)](../illustrations/screenshot-placeholder.svg)

    Show where a member can read the assigned system, project status and valid dates. Mask names, account numbers, budgets and project identifiers.

If login works but submission fails, check account validity, allocation and partition access. Send the system name, timestamp, job ID and redacted error to the provider. Return to the [system list](overview.md) or [submit a small job](quickstart.md).

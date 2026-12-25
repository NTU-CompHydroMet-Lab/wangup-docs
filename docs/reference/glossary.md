# Lab terminology

| Term | Meaning in WangUp |
| --- | --- |
| Beast | Gateway providing lab routing, internal DNS and UniFi VPN |
| Bastion | Member SSH endpoint for TCP forwarding to four compute hosts |
| Portal | Web entry point for account settings and documentation |
| LDAP | Directory holding lab user records, groups and SSH public keys |
| Authelia | User sign-in and multi-factor authentication service |
| OIDC | Protocol used to convey the authenticated identity to the Portal |
| DSM | Synology web interface |
| NFS | Network filesystem used by compute hosts to access shared storage |
| Harbor | Registry for container images |
| SSSD | Client service for directory accounts and SSH key lookup |
| Slurm | Scheduler used by supported HPC clusters |

See the [connection guide](../user-guide/onboard/access.md) for access and the [service map](../maintainer/overview/overview.md) for operations.

# PVE and Bastion

## PVE networking

The Beast switch port facing PVE `nic0` carries **native VLAN 30** and **tagged VLAN 40**. The PVE management address is `10.67.30.10/24` on `vmbr0`. Its gateway is `10.67.30.1`.

| Network | Prefix | PVE setting | Guest |
| --- | --- | --- | --- |
| Compute | `10.67.20.0/24` | Physical compute and NAS ports on Beast | Gateway `10.67.20.1` |
| Infrastructure | `10.67.30.0/24` | 101, 102, 103 on `vmbr0`, no VLAN tag | `ens18` → `10.67.30.1` |
| JumpBastion | `10.67.40.0/24` | 110 on `vmbr0`, tag `40` | `eth0` → `10.67.40.1` |

PVE handles tagging for VM 110. Leave the guest NIC untagged. If 110 receives a VLAN 30 lease, check its **Hardware → Network Device → VLAN Tag** and the Beast port profile. A DHCP reservation selects an address within the network that received the request.

### Compute VM rehearsal

Compute uses VLAN 20. Before adding a test VM, check the actual Beast port facing PVE and any intermediate trunks. Keep native VLAN 30 and tagged VLAN 40. If the effective tagged list already allows 20, leave it unchanged. Otherwise add only 20 after approval. Record the original profile and arrange console access before editing.

Use a dedicated MAC and DHCP reservation, `vmbr0` with tag 20 on the virtual NIC and no tag inside the guest. The current host uses traditional Linux bridge tagging for VM 110. Avoid changing the host bridge mode as part of this test. Stop if the guest receives a management lease or has no lease. Verify the Compute gateway, DNS, PVE management and Bastion before enabling any application. VLAN membership alone does not grant access to LDAP, storage, SSH forwarding or service publication.


On PVE, `qm config 110` should show `bridge=vmbr0,tag=40` on `net0`. On 110, `ip route get 10.67.30.62` should use `10.67.40.1` with source `10.67.40.110`.

??? example "Screenshot placeholder · PVE NIC and Beast port"
    ![PVE NIC and Beast port (placeholder)](../../../illustrations/screenshot-placeholder.svg)

    Pair **VM 110 → Hardware → Network Device** showing vmbr0 and tag 40 with the Beast port profile showing native 30 and tagged 40. Omit hardware identifiers.

## Bastion

| Path | Expected behavior |
| --- | --- |
| Member → `ssh.lab.wangup.org:2222` | Beast forwards TCP 2222 to `10.67.40.110:2222`. On the lab network, DNS resolves directly to 110. |
| Admin VPN → `10.67.40.110:22` | Separate administrative SSH daemon. No public forwarding. |
| 110 → Infra | SSSD reads public keys over LDAPS at `ldap.lab.wangup.org:636`. DNS comes from `10.67.40.1`. |
| 110 → [four compute addresses](../../admin/infrastructure/dns.md#compute-and-bastion) | TCP forwarding to any port on those IPs. No interactive shell on the jump host. |

On 110, `wangup-members.service` reads `/etc/ssh/sshd_config.members`. Its source files are under `bastion/` in `wangup-ansible`. Keep the member daemon independent of the administrative SSH configuration.

| Failure | Check |
| --- | --- |
| Authentication fails at the jump host | `systemctl status wangup-members.service`, SSSD, LDAPS and the member's registered key |
| Forwarding is administratively prohibited | Compare the literal `HostName` IP with `PermitOpen`. Changing a compute address requires matching changes to Beast, UFW on 110 and `PermitOpen`. |
| Forwarding times out | Run `ip route get 10.67.40.110` on the destination. The reply should use the Compute gateway and its reserved source IP. |
| Host works, container fails | On the compute host, compare `podman port NAME 22/tcp` with the SSH alias and check the image's SSH daemon. |

The destination sees `10.67.40.110` as its peer. Restrict [exporters](../../services/monitoring.md#compute) and private tools on the compute host. A successful connection to port 22 alone does not test a published container port.

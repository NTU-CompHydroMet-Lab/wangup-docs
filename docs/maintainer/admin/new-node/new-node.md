# Provision a compute host

## Network and management

Register the host NIC in Beast and assign a Compute address, DNS name and gateway. Keep console access while changing routes. Check the active interface name, MAC and default route. Verify the return path to the VPN client and to Bastion. On a multihomed host, test each allowed source separately.

```bash
ip -br address
ip route
ip route get 10.67.40.110
getent ahostsv4 ldap.lab.wangup.org registry.lab.wangup.org
timedatectl status
```

Use the [service route table](../infrastructure/dns.md). Verify the SSH host fingerprint independently. Preserve a tested local recovery account. Install OS updates and verify time synchronization before configuring directory services.

## Directory and SSH

Use the managed SSSD and NSS configuration. Protect reader credentials, validate the LDAPS certificate and trust chain, and apply the intended group rules. Configure the SSH public key lookup through SSSD. Check `sshd -t` before reloading SSH. Test a new member session before closing the management session.

```bash
id YOUR_UID
getent passwd YOUR_UID
getsubids YOUR_UID
getsubids -g YOUR_UID
```

Verify the numeric UID and GID against LDAP and NAS. Check `subid: sss` and compare [subordinate ID ranges](../new-account/new-account.md#podman-ids) against a working host. Confirm local home creation and an interactive shell. No routine member needs administrative rights.

## Storage and containers

Apply managed NFS mounts or automounts. Resolve the paths from a member session and [verify the mount source and permissions](../../../user-guide/storage/overview.md#managing-files). Check personal write access and shared read-only data before starting a container. Keep container image storage on host-local disk.

Install Podman, a Compose provider and the required rootless runtime. On GPU hosts verify the NVIDIA driver, toolkit and CDI devices. Check `podman info` and test a [known image](../../../user-guide/containers/use-podman.md) with a mounted project as a member. Verify GPU visibility separately inside the container.

## Acceptance

Test SSH through the bastion, DNS, Harbor pulls, storage, and one representative job after a reboot. Limit exporters to the monitoring source and confirm fresh samples on Infra. Review listening ports before enabling member forwarding. Update inventory, the SSH destination list, firewall rules and the [hardware table](../../../infrastructures/computing-specs.md) together.

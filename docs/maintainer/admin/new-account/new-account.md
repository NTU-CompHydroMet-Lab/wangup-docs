# Account lifecycle

For a new member, collect a **preferred username** and **university email address**. Confirm both with the member or their sponsor before creating the account. The first password reset and device enrollment depend on access to that mailbox.

## Adding new users

1. In LDAP Account Manager, create a POSIX account under `ou=people,dc=wangup`. Check that the username and numeric UID are unused, including on the NAS. Set the primary GID, home directory and interactive login shell to match a regular lab account. Enter one verified `mail` address.
2. In **Unix → Edit groups**, explicitly add the username to `team` (`memberUid`). The Portal can recognize a primary group, but the Authelia password ACL checks explicit membership. Add the member to each assigned host group (`ssh-up3080`, `ssh-up3090`, `ssh-up4090`, or `ssh-ripper`). Grant project groups separately.
3. In **SSH public key**, add the `ldapPublicKey` extension. Leave the key empty for the member to fill in. Check the object class after saving the account with the [initial password](#first-password).
4. Check [Podman IDs](#podman-ids), [NAS permissions](storage.md), [VPN enrollment](#member-vpn) and [GitHub membership](#github-membership). Check any project-specific Harbor or data access with the project owner.
5. Give the member their username and the two public links below. A mentor can share these before the member can read Portal Docs.

### First password { #first-password }

Set a unique, randomly generated password when creating the account. Discard it without sending it to the member. Leave the account enabled for normal recovery.

> Your WangUp account is ready. Enter your username on [Set your password](https://auth.lab.wangup.org/reset-password/step1) and follow the link in your university email. Then open [WangUp Portal](https://lab.wangup.org/) and follow the prompts to register your first device. You can do both without a VPN.

Authelia sends the reset link to the directory email address. If the message is missing, verify the saved address, the user lookup and the Authelia notifier. A successful request page alone does not confirm delivery. If the link opens but saving fails, check explicit `team` membership and the password ACL. The web password flow excludes protected accounts, members of `admins` and primary GID `10048`.

### Podman subordinate IDs { #podman-ids }

Rootless Podman needs a subordinate UID range and a subordinate GID range. The four compute hosts use `subid: sss`. Check the directory-backed allocation on **up3080, up3090, up4090 and ripper** with the new username.

```bash
id YOUR_UID
getsubids YOUR_UID
getsubids -g YOUR_UID
```

The lab allocation uses `start = uidNumber × 65536` and `count = 65536` for **both** ranges. Compare the start and count across all four hosts. Check for overlaps in the allocation source before assigning any new range.

| Result | Action |
| --- | --- |
| Both lookups return the expected range everywhere | Continue to the member’s container check. A local file entry is unnecessary. |
| Both lookups are empty on every host | Check the directory-backed subID allocation for this user before starting Podman. A successful SSH login alone does not establish container access. |
| Hosts disagree or only one range exists | Check `subid: sss`, the SSSD subID provider and the account record against a working [compute host](../new-node/new-node.md#directory-and-ssh). Preserve existing mappings for users with container storage. |

??? note "Legacy local allocation script"
    The Ripper copy at `/home/wangsys/scripts/update_subids.sh` backs up `/etc/subuid` and `/etc/subgid` to adjacent `.bak` files. It enumerates all users with numeric UIDs from 10000 through 59999 and appends both ranges when the username is missing from `/etc/subuid`. It does not update the directory, check range collisions or repair a missing GID entry on its own. Review those conditions before considering it on a host that uses local files.

### UniFi Fabric { #member-vpn }

In the `wangup` workspace, assign the member’s verified university email to **Dream Machine Beast** and grant **One-Click VPN** using the member policy. Check the site assignment separately from the LDAP account.

Have the member enter `wangup` in UniFi Endpoint, sign in with their university email and lab password, confirm that One-Click VPN appears and open both [DSM links](../../../user-guide/storage/synology.md) from the VPN. If the link returns to the VPN prompt, check [DNS and routing](../infrastructure/dns.md#entry-points). If DSM opens but a folder is missing, check the [NAS account](storage.md).

### GitHub organization { #github-membership }

1. Ask for the member's GitHub username and confirm the profile. Their lab and GitHub usernames may differ.
2. An organization owner opens [NTU-CompHydroMet-Lab → People](https://github.com/orgs/NTU-CompHydroMet-Lab/people), selects **Invite member**, enters the GitHub username and chooses **Member**. Add the appropriate project team if needed.
3. Ask the member to accept the invitation using that account. If it expires, confirm the username and [send a new invitation](https://docs.github.com/en/organizations/managing-membership-in-your-organization/inviting-users-to-join-your-organization).

Linking a GitHub account in Portal does not grant organization membership.

## Portal identity

The first successful sign-in binds the verified OIDC issuer and subject to the LDAP `entryUUID` automatically. No manual Portal registration is required. [Troubleshoot login and editing](../../services/ldap/ldap-server.md#portal-access).

Before closing the request, ask the member to confirm each result with their own account.

| Check | Expected result |
| --- | --- |
| [Account](https://lab.wangup.org/account) | The member sets their password, enrolls a device and sees their username and groups. Email and SSH key controls are available. |
| [GitHub](#github-membership) | Confirm membership in People. If project access was assigned, have the member open the intended private repository. |
| [VPN and DSM](#member-vpn) | Connect to One-Click VPN, sign in to both DSM sites and open **File Station → home** on the Home NAS. |
| [SSH](../../../user-guide/onboard/access.md#ssh) | The member uploads a public key, then starts a fresh connection through [Bastion](../../hardwares/network/network.md#bastion) to an assigned host. |
| [Storage](storage.md) | The member opens their personal folder, can write there and can read the assigned datasets from the host and their container. |
| [Development](../../../user-guide/onboard/development.md#containers) | The member can pull an authorized image and start a rootless container on the intended host. |

## Recovery and departure

Verify identity independently before replacing an inaccessible mailbox or resetting a lost factor. If a private key is lost, revoke its public key on every account using it and review account activity. Removing a key in the Portal only affects the signed-in account.

For new SSH connections, `guests` and `graduate` override `team` on [Bastion](../infrastructure/dns.md) and each host’s `ssh-<host>` group on the compute hosts. Host policy also affects scheduled tasks using PAM. Review existing sessions and tunnels separately.

In the lab images `library/devel` 0.12 and `kilin/devel` 0.21, container SSH checks the owner and `ssh-<host>` group on each new connection. `guests` and `graduate` take precedence. OpenSSH gets group membership through NSS and can retrieve keys through SSSD. Check `/run/host-hostname` and `sshd -T` in the container if access differs from the host.

Group changes take effect after cache refresh. Review existing sessions and published ports on every compute host. Older and user-managed containers may have different SSH rules.

To archive an account, add it to `graduate` and remove it from `team`, all `ssh-<host>` groups and `publishers`. Check the primary group for residual grants. Preserve the UID, personal group and files. Verify identity and email before restoring approved access.

On departure, remove the host groups, disable directory and Portal access, revoke sessions, remove UniFi site and VPN grants, and review GitHub organization and team memberships, individual NAS permissions and service tokens. Check host-local keys, running jobs, containers and scheduled tasks. Transfer ownership of retained files before reassigning IDs or removing any data. Test a fresh sign-in after caches refresh.

??? example "Screenshot placeholder · LDAP Account Manager"
    ![LDAP Account Manager (placeholder)](../../../illustrations/screenshot-placeholder.svg)

    Show the team membership and SSH public key extension for a fictional member. Hide real directory entries, addresses and key values.

??? note "LDAP Account Manager and DSM screenshots (outdated)"
    Use the current group, home and access rules above. Screen names and defaults vary with the installed version.

    ![User list (outdated)](pla-admin-users.png){ loading=lazy }
    ![Edit group (outdated)](pla-admin-edit-group.png){ loading=lazy }
    ![Add the SSH extension (outdated)](pla-add-ssh-ext.png){ loading=lazy }
    ![DSM permissions (outdated)](nas-setting-permission.png){ loading=lazy }

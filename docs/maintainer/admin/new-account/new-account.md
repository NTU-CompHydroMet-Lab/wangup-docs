# Account lifecycle

| Access | Requirement | Acceptance check |
| --- | --- | --- |
| Authelia | Active lab LDAP account, password and a reachable email for first-device enrollment | Member completes sign-in and MFA |
| Portal | Active `team` member with a unique LDAP entry. The first sign-in links it automatically | Member sees the right username and groups at [/account](https://lab.wangup.org/account) |
| Email and SSH key editing | Eligible non-admin member of `team` and the required LDAP attributes | Member can review a change to their own record |
| Compute | POSIX identity, host policy and registered public key | New SSH session returns the expected `id` |
| UniFi VPN and DSM | VPN invitation, network policy and NAS permissions | Resolve lab names and open the assigned shares |

## Adding new users

1. Verify the person's identity and preferred username. In LDAP Account Manager, assign a unique UID and UID number, primary group, shell and home path consistent with other lab users. Add the approved groups and the SSH public key extension (`ldapPublicKey`).
2. Verify the initial email out of band. Deliver the initial password privately. Invite the member to UniFi and share the [account guide](../../../user-guide/onboard/account.md).
3. Confirm `team` membership and check the [Portal sign-in](#portal-identity), [NAS permissions](storage.md) and compute access. Verify the expected groups and subordinate UID/GID ranges on each assigned host.
4. Ask the member to register MFA, add their own public key and test a fresh session. Never request a private key, authenticator seed or one-time code.

## Portal identity

After MFA the first successful Portal login links the OIDC identity to the unique LDAP `entryUUID`. No manual enrollment or matching by email is needed. See [Portal access checks](../../services/ldap/ldap-server.md#portal-access) for a failed login, missing edit controls or a recreated account.

## Recovery and departure

Verify the member independently before resetting a factor or changing an inaccessible address. Check the audit event and LDAP record before retrying an interrupted write. For a lost SSH key, test a replacement in a new session and revoke the lost key.

On departure, disable directory and Portal access, end active sessions, revoke VPN and service credentials, and check host-local keys and scheduled jobs. Assign an owner for retained files before any cleanup. Verify access from a new session after directory caches refresh.

??? example "Screenshot placeholder · LDAP Account Manager"
    ![LDAP Account Manager (placeholder)](../../../illustrations/screenshot-placeholder.svg)

    Show the team membership and SSH public key extension for a fictional member. Hide real directory entries, addresses and key values.

??? note "LDAP Account Manager and DSM screenshots (outdated)"
    Use the current group, home and access rules above. Screen names and defaults vary with the installed version.

    ![User list (outdated)](pla-admin-users.png){ loading=lazy }
    ![Edit group (outdated)](pla-admin-edit-group.png){ loading=lazy }
    ![Add the SSH extension (outdated)](pla-add-ssh-ext.png){ loading=lazy }
    ![DSM permissions (outdated)](nas-setting-permission.png){ loading=lazy }

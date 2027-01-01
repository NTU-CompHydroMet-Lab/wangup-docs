# Identity and Portal

Infra 101 runs the `ldap`, `authelia` and `wangup-portal` Compose projects under `/home/user/docker/`. A member's Linux identity and SSH keys live in OpenLDAP. Authelia handles passwords and MFA. Portal stores the link between those identities.

| Interface | WangUp setting |
| --- | --- |
| LDAP | `ldaps://ldap.lab.wangup.org:636` · base `dc=wangup` |
| OIDC issuer | [auth.lab.wangup.org](https://auth.lab.wangup.org/) · [Discovery](https://auth.lab.wangup.org/.well-known/openid-configuration) |
| Portal | [lab.wangup.org](https://lab.wangup.org/) · callback `/oidc/callback` · scopes `openid profile` |
| Member access | Active POSIX account, `team` membership and MFA. [Provisioning checklist](../../admin/new-account/new-account.md). |

## Portal access

| Symptom | Check before changing the directory |
| --- | --- |
| Login finishes at Authelia but Portal refuses access | UserInfo and the verified ID token must identify the same subject. `preferred_username` must resolve to exactly one eligible LDAP entry. |
| A recreated account cannot sign in | Compare the stored issuer, subject and LDAP `entryUUID`. Reusing the username does not transfer the old link. Verify ownership before resolving a conflict. |
| Profile is read-only | Check write mode, `admins` membership, protected identities and the entry revision. Protected accounts cannot self-edit. |
| Only email editing is missing | Check SMTP mode and whether LDAP holds multiple `mail` values. A resend replaces the previous code. |
| Only SSH key editing is missing | Check the `ldapPublicKey` object class. A registered key must be visible to SSSD on both 110 and the destination host. |
| A reviewed change fails | Check the audit outcome and current record. A new login identity or changed `entryCSN` invalidates the review. |

For new members, use the [first password procedure](../../admin/new-account/new-account.md#first-password). The first successful login creates the identity link automatically. A sensitive change requires fresh authentication by the same member. The writer targets the linked record and only updates `mail` or `sshPublicKey`. Password changes stay with Authelia.

## Portal notices

Members of the LDAP `admins` group can use **Home → New notice**. Publish general announcements, specify a Taipei time window for maintenance, or select **Emergency** for a banner above the shortcuts. All three appear immediately. Maintenance disappears when the window ends.

Use **Edit → Withdraw** to remove a notice from Home while retaining the record. This does not send email or Discord messages. [Monitoring alerts](../monitoring.md) remain separate.

The `app_notice` table shares the Portal SQLite database in the `wangup-portal_state` volume. Verify the [Portal export](../../admin/infrastructure/docker-backup.md#restore-drill) independently of the web image.

??? example "Screenshot placeholder · Maintenance notice"
    ![Maintenance notice (placeholder)](../../../illustrations/screenshot-placeholder.svg)

    Show the Type selector and both Taipei time fields using a local sample notice. Do not publish a test announcement to members.

## Release checks

- Connect to the VPN and run `bash deploy/check-edge.sh` from the private `wangup-portal` checkout. This checks TLS, Discovery, the authorization request and callback policy. Complete a real sign-in separately.
- The Portal web service uses `compose.yaml`, `compose.write.yaml` and `compose.smtp.yaml` together. Starting with the base file alone can omit write or mail settings.
- For an Authelia upgrade, verify the WangUp login theme, first-device registration and reauthentication. Keep the matching upstream backend and UI versions together.
- [Recovery](../../admin/infrastructure/docker-backup.md#restore-drill) needs the directory, Authelia state and Portal identity database from compatible points in time.

## Publishing the handbook

GitHub Pages builds both languages from `wangup-docs`. Infra 101 checks for a new build every five minutes. Portal serves English at `/docs/` and Traditional Chinese at `/docs/zh-TW/`. See `deploy/HANDBOOK.md` in `wangup-portal` for verification and rollback. Review the generated HTML, assets and search index before changing the digest in `handbook/build.py`.

Check that a signed-out request for an article and the search index goes to `/login`. After sign-in, test search, a deep link and **← Portal**. Never publish secrets or personal records in either build.

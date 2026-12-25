# Set up your WangUp account

Use your lab username for both Portal and SSH. Portal requires MFA. SSH requires a [registered key](#upload-your-ssh-key).

## Account application

Ask the lab administrator for an account and a UniFi invitation. Provide your preferred username and a reachable email address. Keep passwords, authenticator setup codes and private keys to yourself.

## Sign in

The Portal is available off campus without a VPN. You need access to the email address registered with the lab to enroll your first device.

1. Open [WangUp Lab](https://lab.wangup.org/). At `auth.lab.wangup.org`, enter your lab username and password.
2. For your first device, select **Register device**. Verify your identity by email, then follow the prompts to enroll an authenticator app or security key. For an authenticator app, scan the QR code and enter the current one-time code.
3. Review the request from **WangUp Lab** to verify your identity and read your profile. Your first successful sign-in links your lab account automatically. **Remember my approval for 30 days** skips repeat consent for the same permissions. You still need to reauthenticate to change your email or SSH keys.

If sign-in succeeds but the Portal refuses access, ask the administrator to check your team membership and directory identity. Include your username, time and the page where it stopped. Omit codes, tokens and callback URLs.

[Home](https://lab.wangup.org/) shows notices, maintenance windows in Taipei time and shortcuts to lab services. Open [Account](https://lab.wangup.org/account) to manage your profile.

## Manage your account

| Task | Where | Completion check |
| --- | --- | --- |
| Change password | [Security](https://lab.wangup.org/account#security) → Password → Change | Use the lab sign-in service to confirm the change. |
| Manage MFA | Security → Two-factor authentication → Manage | Test the replacement before removing your working method. |
| Update email | Profile → Email → Edit | Enter the newest code, reauthenticate and confirm. Check the address shown under Profile. |
| Check access | Profile → Groups | Contact the administrator about missing groups or unavailable controls. |

If you cannot receive the initial verification message or lost your only factor, contact a maintainer for identity verification. **Sign out** ends both the Portal and Authelia sessions in this browser. On shared computers, also sign out of any other services you opened.

## Generate SSH key

On your **own computer**, choose an unused filename and set a passphrase. Reuse an existing Ed25519 key only if you control its private half.

```bash
ssh-keygen -t ed25519 -f ~/.ssh/WangupServer
ssh-keygen -lf ~/.ssh/WangupServer.pub
```

## Upload your SSH key

1. Open [SSH keys](https://lab.wangup.org/account#keys) → **Add SSH key**. Name the device and paste the single line from `WangupServer.pub` beginning with `ssh-ed25519`.
2. Compare the fingerprint with the command above. Reauthenticate, confirm, then test a new SSH connection.
3. To rotate keys, add and test the replacement first. The Portal protects your last key from removal.

??? example "Screenshot placeholder · Portal SSH keys"
    ![Portal SSH keys (placeholder)](../../illustrations/screenshot-placeholder.svg)

    Show **Account → SSH keys → Add SSH key** with the device name and public key fields. Use a sample account and leave the key blank.

??? note "Account screenshots (outdated)"
    The images below show the old LAM member workflow. Use **Account → SSH keys** in the Portal.

    ![Account login (outdated)](lam-logging-in.png){ loading=lazy }
    ![Account selection (outdated)](lam-selecting-account.png){ loading=lazy }
    ![Key extension (outdated)](lam-selecting-ssh-extension.png){ loading=lazy }
    ![Key editor (outdated)](lam-upload-ssh-key.png){ loading=lazy }
    ![Save control (outdated)](lam-saving-public-key.png){ loading=lazy }

## Connect to a server { #login-into-server }

Set up the [jump host](access.md#ssh) once, then run `ssh up3080` from your computer.

## Initialize NAS storage

Sign in to [the home NAS](https://wangup26.synology.me:5001/) over VPN. Open **File Station → home**. On a compute host, verify `/home/NAS/house/$USER` before creating a project. See [storage checks](../storage/overview.md#managing-files).

??? note "NAS screenshots (outdated)"
    Use the DSM address above. The sign-in screens and prompts depend on the NAS policy. A DSM second factor is separate from Authelia.

    ![QuickConnect entry (outdated)](nas-quickconnection.png){ loading=lazy }
    ![NAS sign-in (outdated)](nas-login-account.png){ loading=lazy }
    ![DSM factor settings (outdated)](nas-2fa-setting.png){ loading=lazy }
    ![DSM OTP selection (outdated)](nas-2fa-select-otp.png){ loading=lazy }
    ![DSM desktop (outdated)](nas-ui-desktop.png){ loading=lazy }
    ![NAS home location (outdated)](nas-home-path.png){ loading=lazy }

[Choose a compute host](environment.md#gpus) · [Start a development container](development.md#containers)

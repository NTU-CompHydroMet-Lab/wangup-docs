# Set up your WangUp account

Welcome to WangUp! This guide will help you get your lab account, connect to a server and set up a folder for your research.

## Account application

Send the [lab administrator](../../maintainer/team.md) your **preferred username** and **university email address**.

## Sign in

Once the administrator confirms your account, enter your username on [Reset password](https://auth.lab.wangup.org/reset-password/step1). Follow the email link to choose your first password.

Open the [WangUp Portal](https://lab.wangup.org/) and follow the prompts to set up two-factor authentication. **No VPN is required.**

On a personal device, select **Trust this browser for 30 days** on the password or verification code screen. Signing out or clearing cookies ends that trust.

To join the [GitHub organization](../../maintainer/admin/new-account/new-account.md#github-membership), share your GitHub username and accept the invitation with that account.

## Manage your account

| Task | Account section | Control |
| --- | --- | --- |
| Change your email | [Profile](https://lab.wangup.org/account#profile) | Email → Edit |
| Check group membership | [Profile](https://lab.wangup.org/account#profile) | Groups |
| Change your password | [Security](https://lab.wangup.org/account#security) | Password → Change |
| Manage two-factor authentication | [Security](https://lab.wangup.org/account#security) | Two-factor authentication → Manage |
| Register a device | [SSH keys](https://lab.wangup.org/account#keys) | Add SSH key |

## Generate SSH key

Already have an Ed25519 or ECDSA (P-256, P-384 or P-521) key? [Upload its public key](#upload-your-ssh-key). To create a new pair, run this on your computer.

```bash
ssh-keygen -t ed25519 -f ~/.ssh/WangupServer
```

Keep the private key on your device. [GitHub’s guide to SSH keys](https://docs.github.com/en/authentication/connecting-to-github-with-ssh/generating-a-new-ssh-key-and-adding-it-to-the-ssh-agent)

## Upload your SSH key

Open [Account → SSH keys](https://lab.wangup.org/account#keys) → **Add SSH key**. Paste the full line from `~/.ssh/WangupServer.pub`. **Key name** replaces any comment at the end of the line.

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

Follow the [SSH setup](access.md#ssh) for the jump host and **3080**. Then connect from your computer.

```bash
ssh up3080
```

## Connect to the lab VPN

Install [UniFi Endpoint](https://help.ui.com/hc/en-us/articles/31557476401687-UniFi-Endpoint-User-Guide) and enter `wangup` as the domain. Sign in with your **university email** and **lab password**, then turn on **One-Click VPN**.

!!! tip "Use one VPN at a time when possible"
    For [Home NAS](https://lab.wangup.org/services/nas/home), One-Click VPN is enough. If you also need Tailscale, try both together. If DSM times out or the Portal still asks for a VPN, [check DNS before changing any settings](access.md#tailscale-and-magicdns).

[VPN setup and troubleshooting](access.md#vpn) · [Other VPN clients](vpn-clients.md)

## Initialize NAS storage

With the VPN connected, open [Home NAS](https://lab.wangup.org/services/nas/home) and sign in. Open **File Station → home** once to initialize your folder.

On any compute host, open that same folder with `cd "/home/NAS/house/$USER-$(id -u)"`. [Storage paths](../storage/overview.md#locations)

??? note "NAS screenshots (outdated)"
    Use the Home NAS link above. The older screens below may look different.

    ![QuickConnect entry (outdated)](nas-quickconnection.png){ loading=lazy }
    ![NAS sign-in (outdated)](nas-login-account.png){ loading=lazy }
    ![DSM factor settings (outdated)](nas-2fa-setting.png){ loading=lazy }
    ![DSM OTP selection (outdated)](nas-2fa-select-otp.png){ loading=lazy }
    ![DSM desktop (outdated)](nas-ui-desktop.png){ loading=lazy }
    ![NAS home location (outdated)](nas-home-path.png){ loading=lazy }

[Choose a compute host](environment.md#gpus) · [Start a development container](development.md#containers)

# Tools

## Sessions

Run [tmux](https://github.com/tmux/tmux/wiki) on the compute host. Start with `tmux new -s work`, detach with **Ctrl+B**, then **D**, and reconnect on the same host with `tmux attach -t work`.

## Monitoring

| Task | On the compute host |
| --- | --- |
| Check GPU use across jobs | `nvidia-smi` or [nvtop](https://github.com/Syllo/nvtop) |
| Check your own CPU and RAM use | [`htop -u "$USER"`](https://htop.dev/) |
| Locate large files on local disk | [`ncdu -x "$HOME"`](https://dev.yorhel.nl/ncdu) |
| Check your NAS project sizes | `ncdu "/home/NAS/house/$USER/projects"` |
| Inspect container mounts | `podman inspect NAME \| jq '.[0].Mounts'` |

## Projects

- [uv](https://docs.astral.sh/uv/) · Check `UV_PROJECT_ENVIRONMENT` before running `uv sync --frozen` in a shared project. Keep virtual environments local to each host.
- [Git](https://git-scm.com/doc) · Store code and lockfiles in a private project repository such as one in the [lab organization](https://github.com/NTU-CompHydroMet-Lab). Keep credentials and datasets out of Git.
- [rsync](https://download.samba.org/pub/rsync/rsync.1.html) · [Upload a project](storage/transfer.md) to the NAS through a compute host. One upload covers all four machines.

## Reference

[fd](https://github.com/sharkdp/fd) · [ripgrep](https://github.com/BurntSushi/ripgrep) · [fzf](https://github.com/junegunn/fzf) · [jq](https://jqlang.github.io/jq/) · [lazygit](https://github.com/jesseduffield/lazygit) · [Pro Git](https://git-scm.com/book) · [tmux guide](https://www.hamvocke.com/blog/a-quick-and-easy-guide-to-tmux/) · [rsync guide](https://www.digitalocean.com/community/tutorials/how-to-use-rsync-to-sync-local-and-remote-directories)

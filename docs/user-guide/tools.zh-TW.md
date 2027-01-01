# 常用工具 { #tools }

## 保留終端機工作階段 { #sessions }

在計算主機上使用 [tmux](https://github.com/tmux/tmux/wiki)。執行 `tmux new -s work` 建立工作階段，按 **Ctrl+B** 再按 **D** 暫時離開。回到同一台主機後，用 `tmux attach -t work` 接回。

## 監控資源 { #monitoring }

| 用途 | 在計算主機執行 |
| --- | --- |
| 查看各工作的 GPU 用量 | `nvidia-smi` 或 [nvtop](https://github.com/Syllo/nvtop) |
| 查看自己的 CPU 和記憶體用量 | [`htop -u "$USER"`](https://htop.dev/) |
| 找出本機磁碟上的大檔案 | [`ncdu -x "$HOME"`](https://dev.yorhel.nl/ncdu) |
| 查看 NAS 上的專案大小 | `ncdu "/home/NAS/house/$USER-$(id -u)/projects"` |
| 查看容器掛載點 | `podman inspect NAME \| jq '.[0].Mounts'` |

## 專案管理 { #projects }

- [uv](https://docs.astral.sh/uv/) · 在共用專案執行同步前，先確認 `UV_PROJECT_ENVIRONMENT` 指向本機，再執行 `uv sync --frozen`。各主機使用獨立的虛擬環境。
- [Git](https://git-scm.com/doc) · 共用專案的程式碼請放在[研究室的 GitHub 組織](https://github.com/NTU-CompHydroMet-Lab)。
- [rsync](https://download.samba.org/pub/rsync/rsync.1.html) · 透過計算主機[上傳專案](storage/transfer.md)到 NAS，一次上傳即可在四台主機使用。

## 參考資料 { #reference }

[fd](https://github.com/sharkdp/fd) · [ripgrep](https://github.com/BurntSushi/ripgrep) · [fzf](https://github.com/junegunn/fzf) · [jq](https://jqlang.github.io/jq/) · [lazygit](https://github.com/jesseduffield/lazygit) · [Pro Git](https://git-scm.com/book) · [tmux 指南](https://www.hamvocke.com/blog/a-quick-and-easy-guide-to-tmux/) · [rsync 指南](https://www.digitalocean.com/community/tutorials/how-to-use-rsync-to-sync-local-and-remote-directories)

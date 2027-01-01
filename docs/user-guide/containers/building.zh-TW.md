# 建置專案映像檔 { #build-a-project-image }

依目標主機選擇[基底映像檔](lab-images.md)。在 `.containerignore` 排除憑證、資料集、實驗結果和本機環境。

## 最小範例 { #a-minimal-example }

以下假設 Python 基底映像檔已含 uv，專案裡有鎖定檔與可獨立執行的 `train.py`，相依套件列在 `pyproject.toml`。將完整的基底映像檔路徑設為 `LAB_IMAGE`。

```dockerfile
ARG BASE
FROM ${BASE}
WORKDIR /app
ENV UV_PROJECT_ENVIRONMENT=/opt/venv
ENV PATH="/opt/venv/bin:$PATH"
COPY pyproject.toml uv.lock ./
RUN uv sync --frozen --no-dev --no-install-project
COPY train.py ./
CMD ["python", "train.py"]
```

這個範例只安裝相依套件。若專案本身也是套件，請一併複製並安裝原始碼。`/opt/venv` 要放在專案掛載目錄以外。

## 建置與推送 { #building-and-pushing }

在計算主機上，將 `PROJECT/IMAGE:TAG` 換成你有寫入權限的映像檔路徑。標籤請附上版本，測試通過後再推送。

```bash
target=registry.lab.wangup.org/PROJECT/IMAGE:TAG
podman build --build-arg BASE="${LAB_IMAGE:?Set the base image first}" -t "$target" .
podman run --rm --userns=keep-id --entrypoint python "$target" -c 'import sys; print(sys.executable)'
podman login registry.lab.wangup.org
podman push "$target"
```

在 [Harbor](../services/harbor.md) 核對映像檔，記下發布版本的摘要，再到目標平台試著下載。倉庫的登入憑證不可放進建置參數或映像檔層。

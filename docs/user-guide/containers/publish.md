# Publish a website

Give an HTTP service running on a compute host a WangUp URL. The Portal sets up HTTPS and can sign visitors in for you. For a private tool that only needs a laptop connection, use an [SSH tunnel](use-podman.md#keep-private-services-on-loopback).

## 1. Choose who can visit

You need a current lab account and SSH access to the host. **Public** also requires the `publishers` group. Check [Account → Profile → Groups](https://lab.wangup.org/account#profile).

| Access | Who can visit | Host TCP port |
| --- | --- | --- |
| Team | Current lab members | 60999–65535 |
| Personal | Only you | 60999–65535 |
| Public | Anyone | 1024–60998 |

The Portal signs visitors in for Team and Personal sites. Public sites can provide their own login.

## 2. Map the HTTP port

For a **Team** site on 3080, let the app listen on `0.0.0.0:8080` inside the container. Add this mapping to the service in your Compose file. Pick an unused host port.

```yaml
ports:
  - "10.67.20.236:61001:8080"
```

Run these commands under your own lab account on 3080. The Portal checks that you own the listening port and that `GET /` returns 2xx or 401.

```bash
podman compose up -d
podman compose ps
```

!!! warning "Keep the protected port as the only entrance"
    For Team and Personal sites, only the gateway can connect to the protected host port. A second mapping or tunnel can bypass sign-in. Keep container SSH outside this range. HTTPS ends at the gateway. The connection from the gateway to the host uses HTTP.

## 3. Request a URL

Open [Account → My services](https://lab.wangup.org/account#my-services) → **Publish a service**. For the mapping above, enter the following values.

| Field | Example |
| --- | --- |
| Website name | `rain-map` |
| Who can visit? | Team |
| Compute host | `up3080` |
| Host port | `61001` (the port on the host, not `8080` inside the container) |

Choose **Review request** → **Request publication**. Open **My services** to check the result. Once published, share `https://rain-map.custom.wangup.org/` with the lab.

If verification fails, check the running container, host IP, mapped port and response at `/`. Select **Retry verification** after fixing the service. A website name stays reserved for the original owner after removal.

## Identify a signed-in visitor

**Team** and **Personal** sites receive two request headers for signed-in visitors. Use `X-WangUp-User-ID` as the stable key for each person's data and `X-WangUp-Username` for display. Public sites receive neither header. Your app decides which records each visitor can see or edit.

Save this FastAPI example as `app.py`. It returns the current visitor at `/me` and responds with 401 to the Portal’s initial check at `/` without a signed-in visitor.

--8<-- "snippets/visitor.md"

Only trust these values behind the protected gateway. Read them on each request. Keep credentials, SSH agents and container sockets out of the web container. Mount only what the app needs, read-only when possible.

**Test with two accounts.** Open a Team site in a regular window and a private window. Sign in as a different member in each. Check that `/me` shows two different usernames and IDs. A Personal site should only admit its owner.

??? example "Show online players on a Team site"
    Append this to `app.py`. Open `/players` with both accounts. The page refreshes every 5 seconds. Players appear once per UUID and disappear after 20 seconds without a refresh. This lists visitors to this page only.

    --8<-- "snippets/players.md"

    With FastAPI and Uvicorn installed, run the app inside the container. Use one worker because the list lives in memory and resets on restart.

    ```bash
    uvicorn app:app --host 0.0.0.0 --port 8080 --workers 1
    ```

## Remove a website

Choose **Remove website** in [My services](https://lab.wangup.org/account#my-services) and sign in again. Once the entry moves to **Publication history**, the URL stops forwarding traffic. The container keeps running until you stop it.

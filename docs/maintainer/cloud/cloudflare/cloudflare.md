# Public DNS and certificates

Cloudflare hosts public DNS. Approved web and SSH records use DNS-only answers pointing to Beast. Traefik terminates web TLS on Infra. The DNS-01 challenge uses a scoped Cloudflare token to update validation records for Let's Encrypt.

Check public DNS independently of [internal DNS](../../admin/infrastructure/dns.md). For a renewal failure, inspect the affected hostname, authoritative challenge record, token scope and Traefik ACME logs. Keep token values and ACME storage out of documentation and support messages.

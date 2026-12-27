# Security hardening notes

This fork is based on fscarmen/sing-box v1.3.34 (`59f9da6`) and
fscarmen/client_template (`d33f5c2`). It is still a large root installer:
review changes before running it, snapshot the VPS first, and prefer a
minimal manual sing-box configuration when only Reality + Hysteria2 are needed.

## What changed

- `sb` runs `/etc/sing-box/sing-box.sh`, the local copy saved during install.
  It never downloads and executes the latest remote script.
- Third-party GitHub download proxies are disabled.
- All `wget --no-check-certificate` uses were removed.
- sing-box, cloudflared, jq, subscription templates, s6-overlay and the
  geosite rule-set are pinned; binaries/templates are SHA-256 verified and
  installation fails closed on mismatch.
  - sing-box `1.14.11`
  - cloudflared `2026.12.2`
  - jq `1.7.1`
  - client_template commit `d33f5c2f21910460691406a278a9e1d8f8958a2f`
  - sing-geosite commit `edab2bcbf3b0b2ae6ec40c33a38efbdb4716f2c0`
  - s6-overlay `v3.2.3.2`, Alpine `3.22`
- Run-count telemetry was removed.
- Server IP detection uses Cloudflare's trace endpoint instead of the
  original author's IP API domains.
- Reality public keys are derived locally with OpenSSL. A supplied private
  key is never sent to a website.
- WARP registration is implemented locally: the WireGuard keypair is generated
  on the host and only the public key is sent to Cloudflare. There is no
  remote `api.sh`, no author-hosted keypair service, and no shared-account
  fallback. If registration fails, WARP is disabled and OpenAI traffic uses
  the direct outbound.
- qrencode comes from the operating-system package. The opaque qrencode-go
  binary is no longer downloaded, and subscription URLs are no longer sent to
  an external QR-code image service.
- nginx subscription directory listing (`autoindex`) is off.
- External kernel/BBR/DD, ArgoX, sba and TCP Brutal menu scripts are disabled.
- The Cloudflare Json-generator website recommendation was removed. Create
  tunnel credentials in the Cloudflare dashboard; do not paste them into
  third-party sites. If you use a Cloudflare API token, scope it as narrowly
  as possible and rotate/revoke it after setup.
- GitHub Actions workflows that mirrored the repo or pushed Docker images
  with stored secrets were removed. Build the Docker image yourself and pin
  the resulting digest; do not use `pull_policy: always` or an unpinned
  third-party image.

## Install

Download first, inspect, then run as root:

```bash
wget -O sing-box.sh https://raw.githubusercontent.com/1304756868/sing-box/main/sing-box.sh
sha256sum sing-box.sh
bash sing-box.sh
```

For a reproducible install, replace `main` with a reviewed commit SHA and
record the SHA-256 you verified. After installation, `sb` uses the local copy
in `/etc/sing-box/sing-box.sh`; updating the script is a deliberate manual
step, not an automatic remote fetch.

## Remaining risks

- The installer and sing-box service still run as root and modify firewall
  rules, systemd/OpenRC units, nginx and `/etc/sing-box`.
- Installing all 13 protocols exposes unnecessary ports. Install only the
  protocols you use.
- Plain-HTTP subscription URLs still contain node credentials. Prefer Argo /
  HTTPS, treat the URL as a password, and rotate the UUID if it leaks.
- Pinned binaries will age. Update versions and hashes together after
  reviewing upstream releases; do not re-enable "latest" downloads.
- Protect the GitHub account with passkeys/2FA. Anyone who can push to this
  fork can change code that users may later run as root.

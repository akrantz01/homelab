# TorBox media downloads

This component runs RDTClient and Cleanuparr as native systemd services. Cleanuparr comes from the nixpkgs-unstable package and NixOS module; RDTClient is packaged here because it is not in nixpkgs. They replace qBittorrent and the ProtonVPN namespace for media acquisition while keeping the library local under `/srv`.

## Services and access

- **RDTClient** (`rdtclient.service`) listens on port `6500`. Its UI is proxied at `downloads.<domain>` with Authentik forward authentication.
- **Cleanuparr** (`cleanuparr.service`) listens on `127.0.0.1:11011`. Its UI is proxied at `cleanup.<domain>` with Authentik forward authentication.
- A small nftables table blocks direct connections to RDTClient on port `6500` from every non-loopback interface, including the tailnet. Only the reverse proxy can reach it.
- Media stack health checks are defined separately in `components/media-health.nix` and enabled by the host configuration. `media-health.timer` checks the download services, directories, and disk usage. Set `components.mediaHealth.alertWebhookUrlFile` to a file containing a webhook URL to POST failures there; otherwise failures are logged to the journal and leave the service failed.

The admin UI domains must be configured as Authentik proxy applications before using forward authentication, as with the existing PVR applications.

## Paths and permissions

```text
/srv/downloads/movies
/srv/downloads/tv
/srv/movies
/srv/tv
```

`/srv` is one ZFS dataset, so imports into `/srv/movies` and `/srv/tv` can be hardlinks. Backups cover only the library paths, not `/srv/downloads`.

The staging directories are owned by `rdtclient:rdtclient` with mode `0755`. RDTClient runs with the normal `0022` umask, so downloaded files are world-readable and Sonarr/Radarr can read them and hardlink them into the library. Removal is done through the qBittorrent-compatible API in RDTClient, which deletes its own staging files and the TorBox item; Sonarr/Radarr do not need write access to staging. Jellyfin reads the resulting library files normally. No extra groups, umask overrides, or `PrivateUsers` overrides are needed.

Configuration stays in each application's UI/database. Nix owns packages, services, paths, exposure, and the separate health-check component.

## Initial configuration

### RDTClient

1. Open `https://downloads.<domain>`, create the UI login, and select **TorBox** with the TorBox API key.
2. Set the download client to **Bezzad Downloader**.
3. Set **Download path** and **Mapped path** both to `/srv/downloads`. There is no remote path mapping.
4. Keep **Create subfolder for single-file downloads** enabled. Set **Minimum free disk space** to a useful reserve (for example 50 GB).
5. Under provider settings, keep `Max parallel downloads` at or below the TorBox slot count. Leave `Rotate active slots` off initially until normal queue timing has been observed. Keep **Only download available files** enabled.
6. Under integrations defaults, keep **Post Download Action** as **Remove Torrent From Client And Provider**. The qBittorrent-compatible delete endpoint maps through this setting: when Sonarr/Radarr removes an imported download, RDTClient deletes the local files and the TorBox item. Leave **Finished Action Delay** at `0`.
7. Keep retries bounded (`TorrentRetryAttempts=1`, `DownloadRetryAttempts=3`) and leave **Delete download when in error** at `0` initially. Cleanuparr owns terminal release recovery; automatic error deletion before it observes the failure can race with blocklisting.

### Sonarr and Radarr

For each application, add a **qBittorrent** download client:

- Host: `127.0.0.1`, port: `6500`
- Credentials: the RDTClient UI login, or empty if RDTClient authentication is disabled behind Authentik
- Category: `tv` for Sonarr, `movies` for Radarr (must match the directories under `/srv/downloads`)
- Enable removal of completed downloads after import. Radarr/Sonarr should call the download client delete with files after their own hardlink import succeeds.
- Disable qBittorrent in each app only after its queue is empty and the new client has been verified.

There is no remote path mapping because all services use `/srv/downloads/...`.

### Cleanuparr

Add the *arr instances with their local API URLs and keys:

- `http://127.0.0.1:8989` (Sonarr, API v4)
- `http://127.0.0.1:7878` (Radarr, API v6)
- Download client: qBittorrent at `http://127.0.0.1:6500` with the RDTClient credentials

Start conservatively:

- Enable **Queue Cleaner**. Set **Errored Downloads** max strikes to `3`. This is the release-failure recovery path: remove, blocklist, search again.
- Leave **Failed Import** max strikes at `0` until paths and permissions have been verified. A path or permission defect would otherwise blocklist valid releases in a loop.
- Leave stalled and slow rules disabled initially. TorBox can legitimately make no local progress while it fetches an uncached release. After observing timings, add stall rules with a long no-progress grace period and at least 3 strikes; keep low-speed rules off.
- Enable Cleanuparr's **Internet Connectivity Check** so queue cleaning pauses during connectivity outages.
- Do not enable Cleanuparr's Download Cleaner, seeding, or orphaned-file cleanup. Those assume a seeding torrent lifecycle and do not match the hardlink import flow.
- Configure a notification provider (ntfy, webhook, email, etc.) for system health events: **Arr Unreachable**, **Download Client Unreachable**, and unresolved failed-import events. Leave routine successful recovery events off if you want exception-only notifications.

## Migration

The media host initially enables both this component and the old `torrent`/`vpn` components so existing queues can drain.

1. Deploy the new component and create the Authentik applications and application credentials.
2. Configure RDTClient, then Cleanuparr.
3. Wait for the Radarr qBittorrent queue to empty, add the RDTClient client, disable qBittorrent in Radarr, and verify a download.
4. Repeat for Sonarr.
5. Once both have migrated and been verified, remove the `torrent` and `vpn` configuration from `hosts/primary/default.nix` (the component files may stay until no longer needed). The old `/srv/torrents` paths can then be removed after checking they are empty.

## Verification

```sh
systemctl status rdtclient cleanuparr media-health.timer
curl -fsS http://127.0.0.1:6500/
curl -fsS http://127.0.0.1:11011/health/ready
systemctl start media-health
journalctl -u media-health -n 50 --no-pager
nft list table inet media-downloads-private
```

For a completed import, verify the library and staging links share an inode, then remove the download and confirm the library copy remains:

```sh
stat -c '%i %h %n' /srv/downloads/movies/<release>/<file> /srv/movies/<library-path>/<file>
```

Also force one release failure and confirm Cleanuparr removes and blocklists it, *arr searches again, and RDTClient cleans the TorBox item. Restart RDTClient while a download is active and confirm it does not create a duplicate TorBox item or duplicate import.

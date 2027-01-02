sa_loki
=======

[![Build Status](https://github.com/softasap/sa_loki/workflows/CI/badge.svg?event=push)](https://github.com/softasap/sa_loki/actions?query=workflow%3ACI)

Ansible role installing [Grafana Loki](https://github.com/grafana/loki) — the
log aggregation server — from the current upstream release line (3.x), with a
boot-persistent service unit (systemd, or OpenRC on Alpine), the `logcli`
query CLI, and a sha256-verified artifact download.

(The legacy Travis CI badge was removed: travis-ci.com no longer builds this
repo; CI runs on GitHub Actions.)

Role default installs the **current upstream release** — `loki_version: 3.7.11`
at the time of the migration (verified live against the GitHub releases API;
the legacy role pinned the 2.4.1-era 1.x/2.x line). The 3.x binaries are
statically linked Go, so the same `loki-linux-<arch>.zip` asset serves glibc
and musl (Alpine) hosts alike.

Example of usage:

Simple

```YAML

     - {
         role: "sa_loki",
         loki_version: "3.7.11"
       }
```

Advanced

```YAML

roles:

     - {
         role: "sa_loki",
         loki_version: "3.7.11",
         loki_user:   loki,
         loki_group:  loki,
         loki_base_dir: /opt/loki,
         loki_enable_ruler: true
       }
```

Config schema (current 3.x line)
--------------------------------

The legacy role rendered the 2018-era `boltdb` / `filesystem` / `schema v11`
config, which the current Loki no longer accepts. The role now templates the
**current single-binary schema**: `common.path_prefix` filesystem storage,
TSDB index shipper, `schema: v13`, compactor, and the ingester WAL
(`ingester.wal.dir` — a top-level `wal:` key is rejected by 3.x, verified
against the real binary). Persisted data lives under `loki_storage_dir`
(default `/var/lib/loki`), keeping chunks/index/WAL across restarts.

Each release zip is sha256-verified against the official upstream
`SHA256SUMS` sidecar (pinned in `defaults/main.yml`). Overriding
`loki_version` therefore also requires overriding `loki_artifact_checksums`.

A legacy `upgrade.sh` helper remains at `/opt/loki/upgrade.sh` for manual
in-place refreshes; the supported path is re-running the role.

Promtail is no longer installed
-------------------------------

The legacy role also downloaded `promtail-linux-<arch>.zip`. **Promtail is
retired upstream**: the 3.7.11 release ships no promtail asset at all (full
release asset list probed 2026-12-31; last traces were 3.4.x rpm/deb, the
zips are gone entirely, and upstream routes log shippers to Grafana Alloy /
OpenTelemetry Collector). The legacy promtail download/unpack/link tasks and
the promtail section of `upgrade.sh` are therefore dropped from this role.
Log-shipper provisioning is the `sa_loki_promtail` role's concern.

Connecting clients
------------------

In difference from prometheus, Loki uses push concept. I.e. promtail clients are pushing payload to loki cluster.
It works like a charm in AWS or similar cloud, when you are using private addresses, but if you do not have private network,
most likely you will need to limit access a bit...

```
sudo ufw allow from 192.168.1.215 proto tcp to any port 3100
```

Service management
------------------

systemd platforms get `/etc/systemd/system/loki.service` (the legacy
`$OPTIONS` passthrough and `loki_config.startup` env/execstop/pidfile/
extralines interface are kept). Alpine gets `/etc/init.d/loki` (OpenRC).
Config or unit changes notify a service restart. The role waits for the
`/ready` HTTP endpoint before finishing, so the pipeline is up when the play
returns.

Local testing (molecule)
------------------------

```bash
poetry install
make molecule-docker        # CI suite (docker, ubuntu2404 + ubuntu2604)
make molecule-libvirt       # full VM matrix: ubuntu2404, debian13, rocky9, alpine319
make molecule-libvirt-converge  # iterate on converge without recreating VMs
```

The verify play pushes a unique control-side payload through
`/loki/api/v1/push`, reads it back via `/loki/api/v1/query_range` and
`logcli`, then restarts the service and proves the payload is STILL
queryable (storage/WAL wiring check).

Usage with ansible galaxy workflow
----------------------------------

If you installed the `sa_loki` role using the command


`
   ansible-galaxy install softasap.sa_loki
`

the role will be available in the folder `library/softasap.sa_loki`
Please adjust the path accordingly.

```YAML

     - {
         role: "softasap.sa_loki"
       }

```




Copyright and license
---------------------

Code is dual licensed under the [BSD 3 clause] (https://opensource.org/licenses/BSD-3-Clause) and the [MIT License] (http://opensource.org/licenses/MIT). Choose the one that suits you best.

Reach us:

Subscribe for roles updates at [FB] (https://www.facebook.com/SoftAsap/)

Join gitter discussion channel at [Gitter](https://gitter.im/softasap)

Discover other roles at  http://www.softasap.com/roles/registry_generated.html

visit our blog at http://www.softasap.com/blog/archive.html

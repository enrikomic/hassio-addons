# Kresus — Home Assistant Addon

[Kresus](https://kresus.org) is a free, open-source, self-hosted personal finance manager. It lets you safely track your bank accounts, categorize transactions, and visualize your spending.

## Installation

1. Add this repository to Home Assistant: **Settings → Add-ons → Add-on store → ⋮ → Repositories**
2. Find **Kresus** in the list and click **Install**
3. Configure the addon (see below)
4. Click **Start**

## Configuration

### Required

| Option | Description |
|--------|-------------|
| `salt` | Random string of **at least 16 characters** used to encrypt sensitive data. Generate one with: `openssl rand -hex 32` |

### Optional — General

| Option | Default | Description |
|--------|---------|-------------|
| `log_level` | `info` | Log verbosity: `trace`, `debug`, `info`, `warning`, `error` |
| `url_prefix` | _(none)_ | URL prefix when running behind a reverse proxy (e.g. `/kresus`) |

### Optional — Database

By default Kresus uses **SQLite**. For a multi-user or more robust setup, use PostgreSQL.

| Option | Default | Description |
|--------|---------|-------------|
| `db_type` | `sqlite` | Database backend: `sqlite` or `postgres` |
| `db_host` | _(none)_ | PostgreSQL host (required when `db_type=postgres`) |
| `db_port` | `5432` | PostgreSQL port |
| `db_name` | `kresus` | PostgreSQL database name |
| `db_username` | _(none)_ | PostgreSQL user (required when `db_type=postgres`) |
| `db_password` | _(none)_ | PostgreSQL password (required when `db_type=postgres`) |

### Optional — Email (SMTP)

Kresus can send email alerts. Leave `smtp_host` empty to disable email.

| Option | Default | Description |
|--------|---------|-------------|
| `smtp_host` | _(none)_ | SMTP server hostname |
| `smtp_port` | `587` | SMTP port |
| `smtp_from` | _(none)_ | Sender address |
| `smtp_user` | _(none)_ | SMTP username |
| `smtp_password` | _(none)_ | SMTP password |
| `smtp_force_tls` | `false` | Force TLS (STARTTLS) |

## Notes

### Generating a salt

```bash
openssl rand -hex 32
```

Keep this value safe — changing it will invalidate all encrypted data stored by Kresus.

### PostgreSQL setup

If you use the [PostgreSQL addon](https://github.com/instantlinux/ha-addons) or an external database, create a dedicated database and user before starting Kresus:

```sql
CREATE USER kresus WITH PASSWORD 'yourpassword';
CREATE DATABASE kresus OWNER kresus;
```

## Support

- [Kresus documentation](https://kresus.org/en/doc.html)
- [Kresus community forum](https://community.kresus.org)
- [Addon issues](https://github.com/yourusername/hassio-addons/issues)

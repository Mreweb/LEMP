# LEMP Stack Installer

Automated bash script to provision a fresh **Ubuntu** server with a complete **LEMP** stack: **L**inux, **N**ginx, **M**ySQL, and **P**HP — plus **phpMyAdmin** and **Composer**.

Designed for deploying the Shamin project stack (BPMS, Ticket, CMS) on a new VPS or bare-metal host.

## What Gets Installed

| Component | Version / details |
|-----------|-------------------|
| **Nginx** | Latest from Ubuntu repos; enabled on boot |
| **PHP** | 8.3 (FPM + CLI) via `ppa:ondrej/php` |
| **MySQL** | Server package; `root` password set by script |
| **phpMyAdmin** | Served on **port 7090** (dedicated Nginx vhost) |
| **Composer** | Global binary at `/usr/local/bin/composer` |

### PHP extensions

`mysql`, `mbstring`, `xml`, `curl`, `zip`, `gd`, `bcmath`, `intl`, `soap`

### PHP.ini (FPM) defaults

| Setting | Value |
|---------|-------|
| `memory_limit` | 512M |
| `upload_max_filesize` | 100M |
| `post_max_size` | 100M |
| `max_execution_time` | 300 |
| `max_input_time` | 300 |

### Databases and users (created automatically)

| Database | User | Host |
|----------|------|------|
| `bpms_db` | `bpms_user` | `localhost` |
| `ticket_db` | `ticket_user` | `localhost` |
| `cms_db` | `cms_user` | `localhost` |

All three application users share the same password as MySQL `root` (see script output after install).

## Requirements

- **OS:** Ubuntu (tested for server deployments; script uses `apt`)
- **Access:** `sudo` or root
- **Network:** Outbound HTTPS for Composer and package mirrors
- **Fresh server:** Intended for a clean install; re-running may conflict with existing configs

The script switches APT mirrors to **Arvan Cloud** (`mirror.arvancloud.ir`) for faster downloads inside Iran.

## Quick Start

1. Copy the repo (or only `script.sh`) onto the target server.

2. Make the script executable and run it:

```bash
chmod +x script.sh
sudo ./script.sh
```

3. During **phpMyAdmin** installation, if `debconf` prompts appear, choose:
   - Web server: **nginx** (or skip if already configured; the script adds its own vhost)
   - `dbconfig-common`: optional; the script configures access via Nginx on port 7090

4. When finished, note the printed URLs, MySQL password, and database list.

## After Install

### Services

```bash
sudo systemctl status nginx
sudo systemctl status php8.3-fpm
sudo systemctl status mysql
```

### URLs (update IP in script summary if needed)

The script prints a hardcoded server IP at the end. Replace with your server address:

| Service | URL |
|---------|-----|
| Nginx (default site) | `http://<SERVER_IP>` |
| phpMyAdmin | `http://<SERVER_IP>:7090` |

Ensure firewall allows **80** (and **443** if you add TLS) and **7090** for phpMyAdmin.

### Verify versions

```bash
php -v
mysql --version
nginx -v
composer --version
```

### Application document root

Deploy PHP apps under `/var/www/html` (default Nginx root) or add site configs under `/etc/nginx/sites-available/`. Point each app’s `.env` / config to the matching database user above.

## Script Steps (overview)

1. Configure Arvan Cloud APT mirror  
2. Install and enable Nginx  
3. Add PHP 8.3 PPA  
4. Install PHP-FPM, CLI, and extensions  
5. Tune `php.ini` for uploads and memory  
6. Install and enable MySQL  
7. Install phpMyAdmin  
8. Nginx vhost for phpMyAdmin on port **7090**  
9. Set MySQL `root` password (`mysql_native_password`)  
10. Create `bpms_db`, `ticket_db`, `cms_db` and users  
11. Install Composer  
12. Create `/var/lib/php/upload_temp` with `www-data` ownership  
13. Restart Nginx, PHP-FPM, MySQL  
14. Set default `php` CLI to 8.3  

## Security Notes

> **Important:** The installer sets a **fixed MySQL root password** inside `script.sh`. Change it before production use, and restrict phpMyAdmin (VPN, firewall, or remove public access on port 7090).

Recommended after first boot:

1. Edit `script.sh` and set a strong unique `MYSQL_PASSWORD` **before** running on production, or change passwords immediately after install.
2. Run `mysql_secure_installation` for additional hardening.
3. Configure UFW: allow SSH, HTTP/HTTPS; limit **7090** to trusted IPs.
4. Add TLS (e.g. Certbot) for public sites; do not expose phpMyAdmin without protection.
5. Never commit real production passwords to git.

## Customization

| Goal | Where to change |
|------|-----------------|
| MySQL / app passwords | `MYSQL_PASSWORD` in `script.sh` (~line 92) |
| phpMyAdmin port | Nginx `listen` in step 8 block (~line 66) |
| PHP version | Package names and FPM socket path (`php8.3-*`) |
| Databases / users | Step 10 `mysql` commands (~lines 100–113) |
| Post-install URLs | Final `echo` block (~lines 151–152) |

## Troubleshooting

**Nginx config test fails**

```bash
sudo nginx -t
sudo journalctl -u nginx -n 50
```

**PHP-FPM not running**

```bash
sudo systemctl restart php8.3-fpm
ls -la /var/run/php/php8.3-fpm.sock
```

**Cannot log in to MySQL**

```bash
sudo mysql -u root -p
# If auth plugin issues, see script step 9 (mysql_native_password)
```

**phpMyAdmin 502 / blank page**

- Confirm FPM socket in `/etc/nginx/sites-available/phpmyadmin` matches `php8.3-fpm`.
- Check `sudo tail -f /var/log/nginx/error.log`.

## License

This project is licensed under the [Mozilla Public License 2.0](LICENSE).

## Related Projects

This stack prepares MySQL databases for:

- **BPMS** → `bpms_db` / `bpms_user`
- **Ticket** → `ticket_db` / `ticket_user`
- **CMS** → `cms_db` / `cms_user`

Configure each application’s database connection to match these names after deployment.

# Zabbix 7.0 Auto Installer for Ubuntu 24.04 (Noble)

## Overview
This script **automatically installs and configures Zabbix 7.0** on Ubuntu 24.04 (Noble). It sets up all required repositories, PostgreSQL 16 with TimescaleDB extension, and Apache + PHP frontend environment. 

The installer is created and maintained by **Iman Homayouni** and streamlines full-stack deployment of Zabbix environments for monitoring servers and infrastructure.

---

## Features
- Automatic repository setup for Zabbix, PostgreSQL, and TimescaleDB
- Auto-creation of PostgreSQL user and database
- Schema import from official Zabbix SQL package
- Automatic configuration tweaks for PHP and Apache
- Systemd service enable & restart
- Secure integration with PostgreSQL and TimescaleDB
- Tested exclusively on **Ubuntu 24.04 Noble**

---

## Requirements
- Root privileges (the script checks automatically)
- Clean installation of **Ubuntu 24.04 LTS (Noble)**
- Internet connectivity to `mirror.homayouni.info`

---

## Script Details
**Filename:** `zabbix-installer.sh`
**Version:** 1.0.1  
**Last Update:** Thu, 10 Jul 2025 18:43:58  
**Author:** [Iman Homayouni](mailto:iman@homayouni.info)  
**GitLab:** [gitlab.homayouni.info](http://gitlab.homayouni.info/)  

---

## Installation Steps

### 1. Download the Script
```bash
wget https://gitlab.homayouni.info/homayouni/zabbix-installer/raw/main/zabbix-installer.sh
chmod +x zabbix-installer.sh
```

### 2. Run as Root
```bash
sudo ./zabbix-installer.sh
```

> ⚠️ The installer must be executed **as root**. If you run as a normal user, the script will terminate automatically.

### 3. Provide Database Credentials
During execution, you will be prompted for:
```
[>] Enter database username : zabbix
[>] Enter database name     : zabbix
[>] Enter database password : zabbix
```
If you press ENTER without typing anything, default values will be used.

---

## What the Script Does

1. **Environment Check**  
   - Ensures script is run as root.  
   - Checks OS version (only Ubuntu 24.04 supported).

2. **Repository Configuration**  
   - Adds custom Zabbix, PostgreSQL, and TimescaleDB mirrors from `mirror.homayouni.info`.  
   - Imports GPG keys and updates package headers.

3. **Package Installation**  
   - Installs `zabbix-server-pgsql`, `zabbix-frontend-php`, `zabbix-agent`, `zabbix-sql-scripts`, and dependencies.  
   - Verifies each package post-installation.

4. **Database Setup**  
   - Creates PostgreSQL role and database.  
   - Imports `server.sql.gz` schema.  
   - Configures TimescaleDB extension in PostgreSQL.

5. **PHP & Apache Configuration**  
   - Changes `php_value memory_limit`, `post_max_size`, and `upload_max_filesize` to 1024M.  
   - Applies timezone based on `$php_timezone` (default: Asia/Tehran).  
   - Enables Apache modules and restarts services.

6. **Final Configuration**  
   - Edits `/etc/zabbix/zabbix_server.conf` to inject:
     ```
     DBName=<database_name>
     DBUser=<database_username>
     DBPassword=<database_password>
     ```
   - Enables Zabbix and Apache services via systemd.  
   - Copies the custom `/html` directory to `/var/www/html/`.

---

## Default Settings
| Parameter | Default Value |
|------------|---------------|
| Database Username | `zabbix` |
| Database Name | `zabbix` |
| Database Password | `zabbix` |
| PHP Timezone | `Asia/Tehran` |
| Zabbix Web URL | `http://0.0.0.0/zabbix` |

---

## Output Example
At the end of a successful run, you'll see something similar to:
```
[>] --------------------------------------------------------------------------------------- [<]
[>] Zabbix database_username : zabbix
[>] Zabbix database_name     : zabbix
[>] Zabbix database_password : zabbix
[>] The default URL for Zabbix UI when using Apache web server is http://0.0.0.0/zabbix
[>] --------------------------------------------------------------------------------------- [<]
```

---

## Troubleshooting
- Ensure ports **80 (HTTP)** and **5432 (PostgreSQL)** are not blocked by firewall.  
- If PostgreSQL fails to start, review `/var/log/postgresql/postgresql-16-main.log`.
- Re-run the script with elevated privileges if interrupted.

---

## 🧾 License

The Hand Project is licensed under the GNU General Public License v3.0 (GPL‑3.0).

You are free to use, modify, and distribute this software, provided that:
- All redistributions must include the same license and attribution.
- Any derivative work must be released under GPL‑3.0 as well.
- There is no warranty; this software is provided “as is”.

For full license terms, see: [https://www.gnu.org/licenses/gpl-3.0.txt](https://www.gnu.org/licenses/gpl-3.0.txt)

---

## 💡 Author Notes
This script is part of the **Homayouni.info Infrastructure Toolkit**, a collection of deployment and observability automation utilities designed for reliability and minimal user intervention.

---

## Credits
- **Developed and maintained** – *Iman Homayouni*  
- **Documentation** – *ChatGPT (OpenAI)*  
© 2025 Homayouni.info
# WordPress and Plugin Development Guide

Complete guide for WordPress development environment setup and plugin development on AWS.

---

## 📋 Table of Contents

1. [Quick Start](#quick-start)
2. [Access Your WordPress](#access-your-wordpress)
3. [Server Configuration](#server-configuration)
4. [Plugin Development](#plugin-development)
5. [AWS Deployment](#aws-deployment)
6. [Common Commands](#common-commands)
7. [Troubleshooting](#troubleshooting)

---

## 🚀 Quick Start

### Current Environment Status
- **Server IP:** 13.202.217.42
- **All containers running:** ✅ Online
- **Web server:** Apache HTTP Server
- **Database:** MariaDB 10.6

### Start Environment
```bash
cd /home/ubuntu/.openclaw/workspace/wordpress-dev
sudo docker compose up -d
```

### Stop Environment
```bash
sudo docker compose down
```

---

## 🌐 Access Your WordPress

### URLs

| Service | URL | Login |
|---------|-----|-------|
| WordPress Site | http://13.202.217.42:8080 | Setup on first visit |
| WordPress Admin | http://13.202.217.42:8080/wp-admin | Your WP credentials |
| phpMyAdmin | http://13.202.217.42:8081 | User: `wordpress` / Pass: `wordpress` |

### First-Time Setup

1. **Open:** http://13.202.217.42:8080
2. **Select Language** → Continue
3. **Enter site details:**
   - Site Title: Your choice
   - Username: Your admin username
   - Password: Your admin password (save this!)
   - Email: Your email
4. **Install WordPress**

After installation, log in at: http://13.202.217.42:8080/wp-admin

---

## 🔒 Server Configuration

### Open AWS Security Group Ports

**EC2 Console → Security Groups → Inbound Rules → Add Rule:**

| Type | Protocol | Port | Source |
|------|----------|-------|---------|
| Custom TCP | TCP | 8080 | 0.0.0.0/0 (or your IP) |
| Custom TCP | TCP | 8081 | 0.0.0.0/0 (or your IP) |

**For security:** Replace `0.0.0.0/0` with your IP address.

### Database Credentials

From `.env` file:
- **Database Name:** wordpress
- **Database User:** wordpress
- **Database Password:** wordpress
- **Root Password:** rootpassword

---

## 🔌 Plugin Development

### Create a New Plugin

#### Option 1: Using WP CLI (Recommended)
```bash
# Access container
sudo docker exec -it wordpress-app bash

# Create plugin scaffold
wp scaffold plugin my-awesome-plugin \
  --plugin_name="My Awesome Plugin" \
  --plugin_description="A brief description" \
  --plugin_author="Your Name" \
  --plugin_author_uri="https://yourwebsite.com"
```

#### Option 2: Manual Creation

Create folder: `wp-content/plugins/my-plugin/`

Create file: `wp-content/plugins/my-plugin/my-plugin.php`
```php
<?php
/**
 * Plugin Name: My Plugin
 * Description: Description of your plugin
 * Version: 1.0.0
 * Author: Your Name
 */

// Your plugin code here
```

### Plugin Structure
```
wp-content/plugins/my-plugin/
├── my-plugin.php          # Main plugin file
├── includes/             # Additional PHP files
├── assets/               # CSS, JS, images
│   ├── css/
│   └── js/
├── templates/            # Template files
└── readme.txt           # Plugin readme (for WordPress.org)
```

### Activate Plugin

#### Via WordPress Admin:
1. Go to: http://13.202.217.42:8080/wp-admin/plugins.php
2. Find your plugin
3. Click "Activate"

#### Via WP CLI:
```bash
sudo docker exec -it wordpress-app wp plugin activate my-awesome-plugin
```

### WP CLI Commands

```bash
# List all plugins
sudo docker exec -it wordpress-app wp plugin list

# Deactivate plugin
sudo docker exec -it wordpress-app wp plugin deactivate my-awesome-plugin

# Delete plugin
sudo docker exec -it wordpress-app wp plugin delete my-awesome-plugin

# Update WordPress core
sudo docker exec -it wordpress-app wp core update

# List themes
sudo docker exec -it wordpress-app wp theme list
```

### Edit Plugin Files

Your plugins are stored at:
```
/home/ubuntu/.openclaw/workspace/wordpress-dev/wp-content/plugins/
```

**Edit files directly** - changes appear immediately (no rebuild needed).

### Debugging with Xdebug

Your environment has Xdebug installed.

**VS Code Configuration:**

Create `.vscode/launch.json`:
```json
{
  "version": "0.2.0",
  "configurations": [
    {
      "name": "Listen for Xdebug",
      "type": "php",
      "request": "launch",
      "port": 9003,
      "pathMappings": {
        "/var/www/html": "${workspaceFolder}"
      }
    }
  ]
}
```

### Testing Shortcodes

Test your plugin quickly by creating a shortcode:

```php
function my_plugin_shortcode() {
    return '<div style="padding: 20px; background: #f0f0f0; border: 2px solid #333;">Hello from my plugin!</div>';
}
add_shortcode('my_plugin', 'my_plugin_shortcode');
```

Use in any page/post: `[my_plugin]`

---

## ☁️ AWS Deployment

### Deploy to AWS Lightsail

#### 1. Create Lightsail Instance

1. Go to AWS Lightsail Console
2. Create instance:
   - Platform: Linux/Unix
   - OS: Ubuntu 20.04 or 22.04 LTS
   - Plan: $3.50/mo (1GB RAM) or higher
3. Create instance

#### 2. Connect via SSH

```bash
# Using Lightsail browser-based SSH (click "Connect")
# OR via SSH terminal:
ssh ubuntu@YOUR_LIGHTSAIL_IP
```

#### 3. Install Docker

```bash
# Update system
sudo apt update && sudo apt upgrade -y

# Install Docker
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
sudo usermod -aG docker $USER

# Log out and log back in for group changes
```

#### 4. Upload Your Project

**Option A: Git Clone**
```bash
# Install git
sudo apt install git -y

# Clone your repository
git clone YOUR_REPO_URL wordpress-dev
cd wordpress-dev
```

**Option B: SCP Upload**
From your local machine:
```bash
# Copy entire project
scp -r wordpress-dev/ ubuntu@YOUR_LIGHTSAIL_IP:~
```

#### 5. Start Containers

```bash
cd wordpress-dev
cp .env.example .env
sudo docker compose up -d
```

#### 6. Configure Firewall

**Lightsail Console → Networking → Add rule:**

| Application | Protocol | Ports | Source |
|-------------|-----------|--------|---------|
| Custom | TCP | 8080 | All (0.0.0.0/0) |
| Custom | TCP | 8081 | All (0.0.0.0/0) |

#### 7. Access Your Site

Open: http://YOUR_LIGHTSAIL_PUBLIC_IP:8080

---

### Deploy to Production with Domain + SSL

#### Install Nginx as Reverse Proxy

```bash
sudo apt install nginx certbot python3-certbot-nginx -y
```

#### Configure Nginx

Create config: `/etc/nginx/sites-available/wordpress`
```nginx
server {
    listen 80;
    server_name yourdomain.com;

    # WordPress
    location / {
        proxy_pass http://localhost:8080;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }

    # phpMyAdmin
    location /phpmyadmin/ {
        proxy_pass http://localhost:8081/;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }
}
```

```bash
# Enable site
sudo ln -s /etc/nginx/sites-available/wordpress /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl restart nginx

# Get SSL certificate
sudo certbot --nginx -d yourdomain.com
```

---

## 🛠️ Common Commands

### Container Management

```bash
# View running containers
sudo docker ps

# View all containers (including stopped)
sudo docker ps -a

# View logs
sudo docker logs -f wordpress-app
sudo docker logs -f wordpress-db

# Restart containers
sudo docker compose restart

# Stop and remove all containers
sudo docker compose down

# Stop and remove containers + database volume
sudo docker compose down -v
```

### Access Container Shell

```bash
# WordPress container
sudo docker exec -it wordpress-app bash

# Database container
sudo docker exec -it wordpress-db bash
```

### Database Management

```bash
# Backup database
sudo docker exec wordpress-db mysqldump -u wordpress -pwordpress wordpress > backup.sql

# Restore database
cat backup.sql | sudo docker exec -i wordpress-db mysql -u wordpress -pwordpress wordpress

# Access MySQL directly
sudo docker exec -it wordpress-db mysql -u wordpress -pwordpress wordpress
```

### File Permissions

```bash
# Fix permissions for wp-content
sudo chown -R 33:33 wp-content/
# (33 is www-data UID in WordPress container)
```

---

## 🐛 Troubleshooting

### WordPress Keeps Reloading/Not Loading

**Solution:**
```bash
# Restart containers
cd /home/ubuntu/.openclaw/workspace/wordpress-dev
sudo docker compose restart

# Check logs
sudo docker logs wordpress-app

# Check if Apache is running
sudo docker exec wordpress-app ps aux | grep apache
```

### Database Connection Issues

**Solution:**
```bash
# Check database container is healthy
sudo docker ps

# Restart database
sudo docker restart wordpress-db

# Wait 30 seconds, then restart WordPress
sudo docker restart wordpress-app
```

### Port Already in Use

**Solution:**
```bash
# Find what's using the port
sudo lsof -i :8080

# Stop containers and restart
sudo docker compose down
sudo docker compose up -d
```

### Can't Access from Browser

**Check:**
1. AWS Security Group allows ports 8080, 8081
2. Containers are running: `sudo docker ps`
3. Firewall status: `sudo ufw status`
4. Try from server: `curl http://localhost:8080`

### Permission Denied Errors

**Solution:**
```bash
# Fix wp-content permissions
sudo chown -R 33:33 wp-content/
sudo chmod -R 755 wp-content/
```

### Reset Everything

**Complete reset (deletes all data):**
```bash
sudo docker compose down -v
rm -rf wordpress/ wp-content/
docker compose up -d
```

---

## 📦 Project Files

### Directory Structure

```
wordpress-dev/
├── docker-compose.yml       # Container configuration
├── Dockerfile              # WordPress build configuration
├── .env                    # Environment variables (credentials)
├── .env.example           # Template for .env
├── .gitignore             # Git ignore rules
├── setup.sh               # Initial setup script
├── php/
│   └── local.ini          # PHP configuration
├── wp-content/            # Your content
│   ├── plugins/          # Your plugins go here
│   ├── themes/           # Your themes
│   ├── uploads/          # Media files
│   └── mu-plugins/      # Must-use plugins
├── wordpress/            # WordPress core (auto-created)
└── db-data/             # Database volume (auto-created)
```

---

## 🔒 Security Best Practices

### Before Production:

1. **Change all passwords:**
   - Edit `.env` file
   - Change DB passwords
   - Use strong WordPress admin password

2. **Disable debug mode:**
   - Set `WP_DEBUG=0` in `.env`

3. **Restrict firewall:**
   - Use your IP instead of `0.0.0.0/0`

4. **Use HTTPS:**
   - Set up SSL with Let's Encrypt
   - Force HTTPS in WordPress settings

5. **Regular backups:**
   ```bash
   # Add to crontab for daily backups
   0 2 * * * docker exec wordpress-db mysqldump -u wordpress -pwordpress wordpress > backup-$(date +\%Y\%m\%d).sql
   ```

---

## 📚 Additional Resources

- [WordPress Plugin Handbook](https://developer.wordpress.org/plugins/)
- [WP CLI Commands](https://developer.wordpress.org/cli/commands/)
- [WordPress Codex](https://codex.wordpress.org/)
- [Docker WordPress Hub](https://hub.docker.com/_/wordpress)

---

## 💡 Tips

- **Hot Reload:** Edit plugin files directly - no rebuild needed!
- **Multiple Projects:** Copy this folder for each project
- **Database Reset:** Use `docker compose down -v` to start fresh
- **Resource Usage:** Stop phpMyAdmin when not needed to save RAM

---

**Last Updated:** 2026-02-21
**Server:** AWS EC2 (13.202.217.42)
**WordPress Version:** Latest
**PHP Version:** 8.3
**Database:** MariaDB 10.6

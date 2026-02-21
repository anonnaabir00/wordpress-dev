# WordPress Development Environment

Complete Docker-based WordPress development setup with plugin development tools.

## 🚀 Quick Start

### 1. Copy Environment File
```bash
cp .env.example .env
```

### 2. Start Containers
```bash
docker-compose up -d
```

### 3. Access Your WordPress
- **WordPress:** http://localhost:8080 (or your server IP:8080)
- **phpMyAdmin:** http://localhost:8081 (or your server IP:8081)

### 4. Complete WordPress Setup
1. Open http://localhost:8080 in your browser
2. Follow the setup wizard
3. Site Title, Username, Password (save these!)
4. Install WordPress

## 📁 Directory Structure

```
wordpress-dev/
├── docker-compose.yml       # Container orchestration
├── Dockerfile              # WordPress + dev tools
├── .env                    # Environment variables (copy from .env.example)
├── wordpress/              # Full WordPress core (mounted)
├── wp-content/             # Your plugins, themes, uploads (mounted)
│   ├── plugins/           # Your plugins go here
│   ├── themes/            # Your themes go here
│   └── uploads/           # Media files
├── php/
│   └── local.ini          # PHP development configuration
├── db-data/               # Database volume (auto-created)
└── README.md             # This file
```

## 🔧 Plugin Development

### Create a New Plugin
```bash
# Inside the container
docker-compose exec wordpress wp scaffold plugin my-plugin \
  --plugin_name="My Plugin" \
  --plugin_description="A cool plugin" \
  --plugin_author="Your Name" \
  --plugin_author_uri="https://yourwebsite.com"

# Or create manually in wp-content/plugins/
```

### WP CLI Commands (inside container)
```bash
docker-compose exec wordpress wp plugin list
docker-compose exec wordpress wp plugin activate my-plugin
docker-compose exec wordpress wp plugin deactivate my-plugin
docker-compose exec wordpress wp core version
docker-compose exec wordpress wp theme list
```

### Access Container Shell
```bash
docker-compose exec wordpress bash
```

## 🐛 Debugging with Xdebug

Your PHP files are ready for Xdebug debugging. Configure your IDE:

**VS Code:**
1. Install PHP Debug extension
2. Create `.vscode/launch.json`:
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
        "/var/www/html": "${workspaceFolder}/wordpress"
      }
    }
  ]
}
```

## 🔄 Common Commands

### Stop All Containers
```bash
docker-compose down
```

### Stop and Remove Everything (including database)
```bash
docker-compose down -v
```

### View Logs
```bash
docker-compose logs -f
```

### Restart Containers
```bash
docker-compose restart
```

### Update WordPress Core
```bash
docker-compose exec wordpress wp core update
```

## 🌐 Testing on AWS Lightsail

### Option 1: Test from Your Local Machine (Recommended)

1. **Deploy to a Lightsail instance** (Ubuntu 20.04+)
2. **SSH into Lightsail** and run these commands:

```bash
# Update system
sudo apt update && sudo apt upgrade -y

# Install Docker
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
sudo usermod -aG docker $USER

# Install Docker Compose
sudo apt install docker-compose -y

# Clone or upload your project
# Option A: If you have git repo
git clone YOUR_REPO_URL wordpress-dev
cd wordpress-dev

# Option B: Upload files via SCP/FTP
# Then cd to wordpress-dev

# Start containers
docker-compose up -d
```

3. **Configure Lightsail Firewall:**
   - Go to Lightsail → Networking → Add custom
   - Allow TCP ports: 8080 (WordPress), 8081 (phpMyAdmin)
   - Or use port 80 with reverse proxy (see below)

4. **Access from browser:**
   - `http://YOUR_LIGHTSAIL_PUBLIC_IP:8080`

---

### Option 2: Production Setup with Domain + SSL

For a more professional setup with domain and SSL:

```bash
# Install Nginx as reverse proxy
sudo apt install nginx certbot python3-certbot-nginx -y

# Configure Nginx (edit /etc/nginx/sites-available/wordpress)
sudo nano /etc/nginx/sites-available/wordpress
```

**Nginx config:**
```nginx
server {
    listen 80;
    server_name yourdomain.com;

    location / {
        proxy_pass http://localhost:8080;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }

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

### Option 3: Quick Test from Current Server

You already have this running! Test it:

1. **Open port 8080 in AWS Security Group:**
   - Go to EC2 → Security Groups → Inbound rules
   - Add rule: TCP, Port 8080, Source: 0.0.0.0/0 (or your IP for security)

2. **Access from browser:**
   - `http://YOUR_EC2_PUBLIC_IP:8080`

## 📊 Resource Usage

This setup is optimized for 2GB RAM:
- MariaDB instead of MySQL (lighter)
- PHP memory limited to 512M
- Minimal extensions installed

If you hit memory limits:
1. Stop phpMyAdmin when not needed: `docker-compose stop phpmyadmin`
2. Reduce PHP memory in `php/local.ini`
3. Use a larger instance for heavy development

## 🔐 Security Notes

- **Never commit `.env` to git** (it's in .gitignore)
- Change default passwords in `.env` before production
- Disable `WP_DEBUG` in production: `WP_DEBUG=0`
- Use strong passwords for WordPress admin
- Limit firewall rules to your IP when possible

## 🚀 Deploying Your Plugin to Production

Once your plugin is ready:

### Via Git
```bash
# In your plugin repo
git tag -a v1.0.0 -m "First release"
git push origin v1.0.0
```

### Manual Upload
1. Zip your plugin folder (inside wp-content/plugins/)
2. Go to WordPress Admin → Plugins → Add New → Upload Plugin
3. Upload the zip file

### WordPress.org Plugin Repository
1. Create `readme.txt` following [WordPress.org standards](https://wordpress.org/plugins/about/readme.txt)
2. Submit to [wordpress.org/plugins/add/](https://wordpress.org/plugins/add/)
3. Use SVN to commit updates

## 📚 Useful Links

- [WP CLI Commands](https://developer.wordpress.org/cli/commands/)
- [WordPress Plugin Handbook](https://developer.wordpress.org/plugins/)
- [Docker WordPress Hub](https://hub.docker.com/_/wordpress)
- [Xdebug Documentation](https://xdebug.org/docs/)

## 🆘 Troubleshooting

### Containers won't start
```bash
docker-compose logs
```

### Database connection issues
```bash
docker-compose restart db
docker-compose logs db
```

### Permission issues on wp-content
```bash
sudo chown -R 33:33 wp-content/
# (33 is www-data UID in WordPress container)
```

### Reset everything
```bash
docker-compose down -v
rm -rf wordpress/ wp-content/
docker-compose up -d
```

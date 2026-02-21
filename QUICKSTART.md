# 🚀 WordPress Development Environment - Ready!

## ✅ Status: ONLINE

All containers are running and healthy.

## 🌐 Access URLs

Replace `YOUR_SERVER_IP` with your server IP or use the one below.

### WordPress
- **URL:** http://YOUR_SERVER_IP:8080
- **Server IP:** 13.202.217.42
- **Direct URL:** http://13.202.217.42:8080
- **WP Admin:** http://13.202.217.42:8080/wp-admin
- **Default credentials:** Set during WordPress setup (first visit)

### phpMyAdmin
- **URL:** http://YOUR_SERVER_IP:8081
- **Direct URL:** http://13.202.217.42:8081
- **Username:** wordpress
- **Password:** wordpress (from .env file)

---

## ⚙️ Open Firewall Ports

To access from outside the server, open these ports in your AWS Security Group:

**EC2 Console → Security Groups → Inbound Rules → Add Rule:**

| Type    | Protocol | Port Range | Source       |
|---------|----------|------------|--------------|
| Custom TCP | TCP    | 8080       | 0.0.0.0/0    |
| Custom TCP | TCP    | 8081       | 0.0.0.0/0    |

**For security**, restrict to your IP instead of `0.0.0.0/0` if possible.

---

## 🔑 Database Credentials

From `.env` file:
- **Database:** wordpress
- **User:** wordpress
- **Password:** wordpress
- **Root Password:** rootpassword

---

## 📝 First-Time Setup

1. **Open WordPress:** http://13.202.217.42:8080
2. **Choose Language** → Continue
3. **Enter site details:**
   - Site Title: Your choice
   - Username: Your WordPress admin username
   - Password: Your WordPress admin password (save this!)
   - Email: Your email
4. **Install WordPress**

After installation, you can log in at http://13.202.217.42:8080/wp-admin

---

## 🔌 Plugin Development

### Create a New Plugin
```bash
# Access container
sudo docker exec -it wordpress-app bash

# Create plugin scaffold
wp scaffold plugin my-awesome-plugin \
  --plugin_name="My Awesome Plugin" \
  --plugin_description="Does something cool" \
  --plugin_author="Your Name"
```

Or create manually in `wp-content/plugins/your-plugin/`

### Manage Plugins (WP CLI)
```bash
# List plugins
sudo docker exec -it wordpress-app wp plugin list

# Activate plugin
sudo docker exec -it wordpress-app wp plugin activate my-awesome-plugin

# Deactivate plugin
sudo docker exec -it wordpress-app wp plugin deactivate my-awesome-plugin
```

### Access Files
Your plugins live in:
```
/home/ubuntu/.openclaw/workspace/wordpress-dev/wp-content/plugins/
```

Edit files directly there - changes reflect immediately.

---

## 🐛 Debugging

### Check Logs
```bash
sudo docker logs -f wordpress-app
sudo docker logs -f wordpress-db
```

### Access Container Shell
```bash
sudo docker exec -it wordpress-app bash
```

### Restart Containers
```bash
cd /home/ubuntu/.openclaw/workspace/wordpress-dev
sudo docker compose restart
```

### Stop Everything
```bash
sudo docker compose down
```

### Stop + Remove Database
```bash
sudo docker compose down -v
```

---

## 🌐 Testing on AWS Lightsail

### Option 1: Test from Current Server
1. Open ports 8080 and 8081 in AWS Security Group
2. Access: http://13.202.217.42:8080

### Option 2: Deploy to New Lightsail Instance

```bash
# SSH into your Lightsail instance

# Install Docker
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
sudo usermod -aG docker $USER

# Install Docker Compose
sudo apt update && sudo apt install docker-compose -y

# Clone/upload your project (when you have git repo)
git clone YOUR_REPO_URL wordpress-dev
cd wordpress-dev

# Or upload files via SCP/FTP
# cd wordpress-dev

# Start containers
sudo docker compose up -d
```

---

## 📦 When You Have Your Plugin Repo

1. **Clone/Upload** to `wp-content/plugins/your-plugin/`
2. **Activate** via WordPress Admin or WP CLI
3. **Develop** - changes appear immediately
4. **Test** - access via browser

---

## 🔒 Production Tips

Before deploying to production:
- Change all passwords in `.env`
- Set `WP_DEBUG=0` in `.env`
- Use strong WordPress admin password
- Configure SSL (HTTPS) with Nginx reverse proxy
- Backup database regularly: `sudo docker exec wordpress-db mysqldump -u wordpress -pwordpress wordpress > backup.sql`

---

## 📚 Useful Commands

```bash
# WordPress version
sudo docker exec -it wordpress-app wp core version

# Update WordPress
sudo docker exec -it wordpress-app wp core update

# List themes
sudo docker exec -it wordpress-app wp theme list

# Create a post (test)
sudo docker exec -it wordpress-app wp post create --post_title='Test Post' --post_status=publish

# Database backup
sudo docker exec wordpress-db mysqldump -u wordpress -pwordpress wordpress > backup.sql

# Restore database
cat backup.sql | sudo docker exec -i wordpress-db mysql -u wordpress -pwordpress wordpress
```

---

## 🆘 Troubleshooting

### Port already in use?
```bash
sudo docker compose down
sudo docker compose up -d
```

### Can't access from browser?
1. Check AWS Security Group allows ports 8080, 8081
2. Check firewall: `sudo ufw status`
3. Check container is running: `sudo docker ps`

### WordPress setup hangs?
```bash
# Check DB is healthy
sudo docker ps
# If unhealthy, restart DB
sudo docker restart wordpress-db
```

---

**Need help?** Check the full README.md in this directory.

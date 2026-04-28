#!/bin/bash

# ==============================================================================
# Enterprise Task Management & Daily Monitoring App
# Production Deployment Script for Ubuntu 22.04 LTS
# ==============================================================================

echo "🚀 Starting Production Deployment for Enterprise Task App..."

# 1. Update System & Install Dependencies
echo "📦 Installing system dependencies (Nginx, Git, Curl, UFW)..."
sudo apt-get update
sudo apt-get install -y nginx git curl ufw docker.io docker-compose
sudo systemctl enable docker
sudo systemctl start docker

# 2. Install Node.js (LTS) & PM2
echo "🟢 Installing Node.js 20.x & PM2..."
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt-get install -y nodejs
sudo npm install -g pm2 yarn

# 3. Setup Firewall (UFW)
echo "🛡️ Configuring UFW Firewall..."
sudo ufw allow OpenSSH
sudo ufw allow 'Nginx Full'
sudo ufw allow 6050 # Backend API Port (if bypassing proxy for debug)
sudo ufw --force enable

# 4. Clone / Pull Repository
# Note: You should have cloned the repo to /var/www/task-management-app
# cd /var/www/task-management-app

# 5. Backend Setup
echo "⚙️ Setting up Backend..."
cd backend
npm install --production

# Start Backend using PM2 Ecosystem
echo "🔄 Starting PM2 Cluster..."
pm2 start ecosystem.config.js --env production
pm2 save
pm2 startup

# 6. Admin Portal Setup (Next.js)
echo "🌐 Setting up Admin Portal..."
cd ../admin-next
npm install
npm run build
pm2 start npm --name "admin-next" -- start
pm2 save

# 7. Configure Nginx
echo "🛠️ Configuring Nginx Reverse Proxy..."
sudo tee /etc/nginx/sites-available/taskapp <<EOF
server {
    listen 80;
    server_name your_domain.com; # Replace with actual domain

    # Admin Portal Frontend (Next.js)
    location / {
        proxy_pass http://localhost:3000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host \$host;
        proxy_cache_bypass \$http_upgrade;
    }

    # Backend API (Node.js)
    location /api/ {
        proxy_pass http://localhost:6050/api/;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_cache_bypass \$http_upgrade;
    }
}
EOF

sudo ln -sf /etc/nginx/sites-available/taskapp /etc/nginx/sites-enabled/
sudo rm -f /etc/nginx/sites-enabled/default
sudo nginx -t && sudo systemctl restart nginx

# 8. Setup SSL with Certbot (Optional but Recommended)
echo "🔒 Recommended: Run 'sudo apt install certbot python3-certbot-nginx' and 'sudo certbot --nginx' to secure your domain."

echo "✅ Deployment setup complete! Your backend is running on PM2 and Nginx is proxying traffic."
pm2 status

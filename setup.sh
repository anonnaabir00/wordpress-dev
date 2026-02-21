#!/bin/bash

# WordPress Development Environment Setup Script

echo "🚀 Setting up WordPress development environment..."

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo "❌ Docker is not installed. Installing Docker..."
    curl -fsSL https://get.docker.com -o get-docker.sh
    sudo sh get-docker.sh
    sudo usermod -aG docker $USER
    echo "✅ Docker installed. Please log out and log back in to apply group changes."
    exit 0
fi

# Check if Docker Compose is installed
if ! command -v docker-compose &> /dev/null; then
    echo "❌ Docker Compose is not installed. Installing..."
    sudo apt update
    sudo apt install docker-compose -y
fi

# Create .env file if it doesn't exist
if [ ! -f .env ]; then
    echo "📝 Creating .env file from template..."
    cp .env.example .env
    echo "✅ .env file created. You can edit it to customize settings."
else
    echo "✅ .env file already exists."
fi

# Create wp-content directory structure
echo "📁 Creating wp-content directory structure..."
mkdir -p wp-content/plugins
mkdir -p wp-content/themes
mkdir -p wp-content/uploads
mkdir -p wp-content/mu-plugins

# Create a sample plugin
if [ ! -d wp-content/plugins/hello-world ]; then
    echo "🔌 Creating sample plugin..."
    mkdir -p wp-content/plugins/hello-world
    cat > wp-content/plugins/hello-world/hello-world.php << 'EOF'
<?php
/**
 * Plugin Name: Hello World
 * Description: A simple sample plugin
 * Version: 1.0.0
 * Author: Your Name
 */

function hello_world_shortcode() {
    return '<h1>Hello, World!</h1>';
}
add_shortcode('hello_world', 'hello_world_shortcode');
EOF
    echo "✅ Sample plugin created."
fi

echo ""
echo "🎉 Setup complete!"
echo ""
echo "Next steps:"
echo "  1. Review and edit .env file if needed"
echo "  2. Run: docker-compose up -d"
echo "  3. Access WordPress at: http://localhost:8080"
echo "  4. Access phpMyAdmin at: http://localhost:8081"
echo ""
echo "For remote server access, replace 'localhost' with your server IP."
echo ""

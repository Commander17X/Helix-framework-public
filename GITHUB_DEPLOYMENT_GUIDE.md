# Helix-Core GitHub & Pterodactyl Deployment Guide 🚀

This comprehensive guide covers how to deploy Helix-Core to GitHub, set up automated builds with Pterodactyl panel, and create a professional development workflow.

## 📋 Table of Contents

- [GitHub Repository Setup](#github-repository-setup)
- [Repository Structure & Best Practices](#repository-structure--best-practices)
- [Git Workflow for FiveM Development](#git-workflow-for-fivem-development)
- [Pterodactyl Egg Configuration](#pterodactyl-egg-configuration)
- [CI/CD Pipeline Setup](#cicd-pipeline-setup)
- [Automated Deployment](#automated-deployment)
- [Troubleshooting](#troubleshooting)

## 🏗️ GitHub Repository Setup

### 1. Create GitHub Repository

```bash
# Create a new repository on GitHub
# Name: helix-core-framework
# Description: Complete FiveM server framework with React NUI support
# Visibility: Private (for commercial projects) or Public (for open-source)
```

### 2. Initial Repository Setup

```bash
# Clone the repository
git clone https://github.com/YOUR_USERNAME/helix-core-framework.git
cd helix-core-framework

# Copy Helix-Core files to repository
cp -r /path/to/your/helix-core/* .

# Create .gitignore
cat > .gitignore << 'EOF'
# Dependencies
node_modules/
npm-debug.log*
yarn-debug.log*
yarn-error.log*

# Build outputs
nui/*.bundle.js
nui/*.chunk.js
nui/*.css
dist/

# FiveM cache
.cache/
__resource_cache__/

# Logs
logs/
*.log
server_log.txt

# Database
*.db
*.sqlite
*.sql

# Config files (add your own)
config.lua
server.cfg*

# OS generated files
.DS_Store
.DS_Store?
._*
.Spotlight-V100
.Trashes
ehthumbs.db
Thumbs.db

# IDE files
.vscode/
.idea/
*.swp
*.swo

# Test reports
test/reports/
coverage/

# Temporary files
*.tmp
*.temp
EOF

# Initialize git
git init
git add .
git commit -m "Initial commit: Complete Helix-Core framework"
git branch -M main
git remote add origin https://github.com/YOUR_USERNAME/helix-core-framework.git
git push -u origin main
```

### 3. Repository Configuration

Create these essential files:

#### `.github/workflows/ci.yml` (GitHub Actions)
```yaml
name: Helix-Core CI/CD

on:
  push:
    branches: [ main, develop ]
  pull_request:
    branches: [ main ]

jobs:
  test:
    runs-on: ubuntu-latest

    steps:
    - uses: actions/checkout@v3

    - name: Setup Node.js
      uses: actions/setup-node@v3
      with:
        node-version: '18'
        cache: 'npm'

    - name: Install dependencies
      run: npm ci

    - name: Run tests
      run: npm test

    - name: Build React NUI
      run: npm run build

    - name: Validate framework
      run: node validate-framework.js

    - name: Upload test reports
      uses: actions/upload-artifact@v3
      if: always()
      with:
        name: test-reports
        path: test/reports/

  deploy:
    needs: test
    runs-on: ubuntu-latest
    if: github.ref == 'refs/heads/main'

    steps:
    - uses: actions/checkout@v3

    - name: Build and package
      run: |
        npm ci
        npm run build
        zip -r helix-core-${{ github.sha }}.zip . \
          --exclude='node_modules/*' \
          --exclude='.git/*' \
          --exclude='test/*' \
          --exclude='.github/*'

    - name: Upload build artifact
      uses: actions/upload-artifact@v3
      with:
        name: helix-core-build
        path: helix-core-*.zip
```

#### `package.json` scripts (add these)
```json
{
  "scripts": {
    "release": "npm run build && git add -A && git commit -m 'Release build' && git push",
    "version:patch": "npm version patch && git push --tags",
    "version:minor": "npm version minor && git push --tags",
    "version:major": "npm version major && git push --tags"
  }
}
```

#### `README.md` badges
```markdown
# Helix-Core Framework

[![CI/CD](https://github.com/YOUR_USERNAME/helix-core-framework/actions/workflows/ci.yml/badge.svg)](https://github.com/YOUR_USERNAME/helix-core-framework/actions/workflows/ci.yml)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Version](https://img.shields.io/github/v/tag/YOUR_USERNAME/helix-core-framework)](https://github.com/YOUR_USERNAME/helix-core-framework/releases)
[![Discord](https://img.shields.io/discord/YOUR_DISCORD_ID)](https://discord.gg/YOUR_INVITE)
```

### 4. Branch Strategy

```bash
# Create development branches
git checkout -b develop
git checkout -b feature/react-nui
git checkout -b feature/staff-system
git checkout -b feature/webstore

# Push branches
git push -u origin develop
git push -u origin feature/react-nui
```

## 🏗️ Repository Structure & Best Practices

### Recommended Structure

```
helix-core-framework/
├── .github/
│   ├── workflows/
│   │   ├── ci.yml
│   │   └── deploy.yml
│   └── ISSUE_TEMPLATE/
│       ├── bug_report.md
│       └── feature_request.md
├── docs/
│   ├── api/
│   ├── guides/
│   └── examples/
├── src/
│   ├── client/
│   ├── server/
│   ├── shared/
│   └── web/
├── scripts/
│   ├── build.sh
│   ├── deploy.sh
│   └── setup.sh
├── test/
├── .gitignore
├── LICENSE
├── package.json
├── README.md
└── fxmanifest.lua
```

### Git Best Practices

#### Commit Messages
```bash
# Good commit messages
git commit -m "feat: add React inventory component"
git commit -m "fix: resolve database connection timeout"
git commit -m "docs: update API documentation"
git commit -m "refactor: optimize NUI bridge performance"

# Bad commit messages
git commit -m "update"
git commit -m "fix bug"
git commit -m "changes"
```

#### Release Tags
```bash
# Create version tags
git tag -a v1.0.0 -m "Release version 1.0.0"
git push --tags

# Create release on GitHub
# Go to https://github.com/YOUR_USERNAME/helix-core-framework/releases
# Click "Create a new release"
# Choose tag, add title and description
```

## 🔄 Git Workflow for FiveM Development

### Development Workflow

```bash
# 1. Create feature branch
git checkout develop
git pull origin develop
git checkout -b feature/new-feature

# 2. Make changes
# Edit files, test locally

# 3. Commit changes
git add .
git commit -m "feat: implement new feature"

# 4. Push feature branch
git push -u origin feature/new-feature

# 5. Create Pull Request
# Go to GitHub and create PR from feature branch to develop

# 6. Code Review & Merge
# After approval, merge to develop

# 7. Release to main
git checkout main
git merge develop
git push origin main
```

### Version Management

```bash
# Semantic versioning
# MAJOR.MINOR.PATCH

# Patch release (bug fixes)
npm run version:patch  # 1.0.0 -> 1.0.1

# Minor release (new features)
npm run version:minor  # 1.0.0 -> 1.1.0

# Major release (breaking changes)
npm run version:major  # 1.0.0 -> 2.0.0
```

## 🥚 Pterodactyl Egg Configuration

### 1. Create Custom Egg

```json
{
  "name": "Helix-Core Framework",
  "description": "Complete FiveM server framework with React NUI",
  "author": "yourname@example.com",
  "docker_image": "ghcr.io/pterodactyl/yolks:nodejs_18",
  "startup": "./run.sh +exec server.cfg",
  "config": {
    "files": "{}",
    "startup": {
      "done": "HELIX-CORE INITIALIZED"
    },
    "logs": {
      "custom": false,
      "location": "logs/latest.log"
    },
    "stop": "quit"
  },
  "variables": [
    {
      "name": "FRAMEWORK_VERSION",
      "description": "Helix-Core framework version",
      "env_variable": "FRAMEWORK_VERSION",
      "default_value": "latest",
      "rules": "required|string"
    },
    {
      "name": "NODE_ENV",
      "description": "Node.js environment",
      "env_variable": "NODE_ENV",
      "default_value": "production",
      "rules": "required|in:development,production"
    },
    {
      "name": "AUTO_UPDATE",
      "description": "Enable automatic updates",
      "env_variable": "AUTO_UPDATE",
      "default_value": "true",
      "rules": "required|boolean"
    }
  ]
}
```

### 2. Egg Installation Script

```bash
#!/bin/bash
# Pterodactyl Egg Install Script

# Exit on error
set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}Starting Helix-Core Framework Installation${NC}"

# Check if Node.js is available
if ! command -v node &> /dev/null; then
    echo -e "${RED}Node.js is not installed. Please use the Node.js Docker image.${NC}"
    exit 1
fi

# Check Node.js version
NODE_VERSION=$(node -v | sed 's/v//')
REQUIRED_VERSION="16.0.0"

if ! [ "$(printf '%s\n' "$REQUIRED_VERSION" "$NODE_VERSION" | sort -V | head -n1)" = "$REQUIRED_VERSION" ]; then
    echo -e "${YELLOW}Warning: Node.js version $NODE_VERSION may not be fully compatible. Recommended: $REQUIRED_VERSION+${NC}"
fi

# Clone or download Helix-Core
echo -e "${GREEN}Downloading Helix-Core Framework...${NC}"

if [ -n "$FRAMEWORK_VERSION" ] && [ "$FRAMEWORK_VERSION" != "latest" ]; then
    # Download specific version
    wget -O helix-core.zip "https://github.com/YOUR_USERNAME/helix-core-framework/archive/refs/tags/v${FRAMEWORK_VERSION}.zip"
    unzip helix-core.zip
    mv helix-core-framework-${FRAMEWORK_VERSION}/* ./
    rm -rf helix-core-framework-${FRAMEWORK_VERSION} helix-core.zip
else
    # Clone latest version
    git clone https://github.com/YOUR_USERNAME/helix-core-framework.git temp_helix
    mv temp_helix/* ./
    rm -rf temp_helix
fi

# Install dependencies
echo -e "${GREEN}Installing dependencies...${NC}"
if command -v yarn &> /dev/null; then
    yarn install --frozen-lockfile
else
    npm ci
fi

# Build React NUI
echo -e "${GREEN}Building React NUI...${NC}"
npm run build

# Create necessary directories
echo -e "${GREEN}Creating directories...${NC}"
mkdir -p logs
mkdir -p cache
mkdir -p resources/[helix]

# Move framework to resources
echo -e "${GREEN}Setting up framework...${NC}"
mv * resources/[helix]/ 2>/dev/null || true

# Create default configuration
if [ ! -f "server.cfg" ]; then
    cat > server.cfg << EOF
# Helix-Core Production Server Configuration
endpoint_add_tcp "0.0.0.0:30120"
endpoint_add_udp "0.0.0.0:30120"

sv_hostname "[HELIX] Your Server Name"
sv_maxclients 64
# sv_licenseKey "your_license_key_here"

# Database configuration
# set mysql_connection_string "mysql://user:password@localhost/helix_core"

# Load Helix-Core
ensure [helix]

# Load additional resources
ensure oxmysql
ensure pma-voice
EOF
fi

# Set permissions
chmod +x run.sh 2>/dev/null || true

echo -e "${GREEN}Helix-Core Framework installation completed!${NC}"
echo -e "${YELLOW}Don't forget to:${NC}"
echo -e "  1. Configure your server.cfg"
echo -e "  2. Set up your database connection"
echo -e "  3. Add your license key"
echo -e "  4. Configure admin permissions"
```

### 3. Egg Configuration

```json
{
  "meta": {
    "version": "1.0.0",
    "update_url": "https://github.com/YOUR_USERNAME/helix-core-framework/releases/latest/download/helix-core-egg.json"
  },
  "export": {
    "name": "Helix-Core Framework",
    "author": "yourname@example.com",
    "description": "Complete FiveM server framework with React NUI support",
    "image": "ghcr.io/pterodactyl/yolks:nodejs_18",
    "startup": "./run.sh +exec server.cfg",
    "config": {
      "files": "{}",
      "replace": [],
      "stop": "quit",
      "logs": {
        "custom": false,
        "location": "logs/latest.log"
      },
      "environment": {
        "FRAMEWORK_VERSION": "latest",
        "NODE_ENV": "production",
        "AUTO_UPDATE": "true"
      }
    },
    "scripts": {
      "installation": {
        "script": "install.sh",
        "container": "ghcr.io/pterodactyl/yolks:nodejs_18",
        "entrypoint": "bash"
      }
    },
    "variables": [
      {
        "name": "Framework Version",
        "description": "Version of Helix-Core to install",
        "env_variable": "FRAMEWORK_VERSION",
        "default_value": "latest",
        "user_viewable": true,
        "user_editable": true,
        "rules": "required|string"
      },
      {
        "name": "Server Name",
        "description": "Your FiveM server name",
        "env_variable": "SERVER_NAME",
        "default_value": "Helix-Core Server",
        "user_viewable": true,
        "user_editable": true,
        "rules": "required|string|max:32"
      },
      {
        "name": "Max Players",
        "description": "Maximum number of players",
        "env_variable": "MAX_PLAYERS",
        "default_value": "64",
        "user_viewable": true,
        "user_editable": true,
        "rules": "required|numeric|min:1|max:1000"
      },
      {
        "name": "Database Host",
        "description": "MySQL database host",
        "env_variable": "DB_HOST",
        "default_value": "localhost",
        "user_viewable": true,
        "user_editable": true,
        "rules": "required|string"
      },
      {
        "name": "Database Name",
        "description": "MySQL database name",
        "env_variable": "DB_NAME",
        "default_value": "helix_core",
        "user_viewable": true,
        "user_editable": true,
        "rules": "required|string"
      },
      {
        "name": "Database Username",
        "description": "MySQL database username",
        "env_variable": "DB_USER",
        "default_value": "root",
        "user_viewable": true,
        "user_editable": true,
        "rules": "required|string"
      },
      {
        "name": "Database Password",
        "description": "MySQL database password",
        "env_variable": "DB_PASS",
        "default_value": "",
        "user_viewable": false,
        "user_editable": true,
        "rules": "required|string"
      }
    ]
  }
}
```

## 🔄 CI/CD Pipeline Setup

### GitHub Actions Workflow

```yaml
name: Helix-Core CI/CD Pipeline

on:
  push:
    branches: [ main, develop ]
  pull_request:
    branches: [ main ]
  release:
    types: [ published ]

env:
  REGISTRY: ghcr.io
  IMAGE_NAME: ${{ github.repository }}

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
    - name: Checkout code
      uses: actions/checkout@v3

    - name: Setup Node.js
      uses: actions/setup-node@v3
      with:
        node-version: '18'
        cache: 'npm'

    - name: Install dependencies
      run: npm ci

    - name: Run tests
      run: npm test

    - name: Build React NUI
      run: npm run build

    - name: Validate framework
      run: node validate-framework.js

    - name: Upload test results
      uses: actions/upload-artifact@v3
      if: always()
      with:
        name: test-results
        path: test/reports/

  build-and-push:
    needs: test
    runs-on: ubuntu-latest
    permissions:
      contents: read
      packages: write
    if: github.event_name == 'release'

    steps:
    - name: Checkout code
      uses: actions/checkout@v3

    - name: Log in to Container Registry
      uses: docker/login-action@v2
      with:
        registry: ${{ env.REGISTRY }}
        username: ${{ github.actor }}
        password: ${{ secrets.GITHUB_TOKEN }}

    - name: Extract metadata
      id: meta
      uses: docker/metadata-action@v4
      with:
        images: ${{ env.REGISTRY }}/${{ env.IMAGE_NAME }}
        tags: |
          type=ref,event=branch
          type=ref,event=pr
          type=semver,pattern={{version}}
          type=semver,pattern={{major}}.{{minor}}

    - name: Build and push Docker image
      uses: docker/build-push-action@v4
      with:
        context: .
        push: true
        tags: ${{ steps.meta.outputs.tags }}
        labels: ${{ steps.meta.outputs.labels }}

  deploy:
    needs: [test, build-and-push]
    runs-on: ubuntu-latest
    if: github.event_name == 'release'

    steps:
    - name: Checkout code
      uses: actions/checkout@v3

    - name: Create release package
      run: |
        zip -r helix-core-${{ github.sha }}.zip . \
          --exclude='node_modules/*' \
          --exclude='.git/*' \
          --exclude='test/*' \
          --exclude='.github/*' \
          --exclude='.vscode/*'

    - name: Create GitHub release
      uses: actions/create-release@v1
      env:
        GITHUB_TOKEN: ${{ secrets.GITHUB_TOKEN }}
      with:
        tag_name: ${{ github.ref }}
        release_name: Release ${{ github.ref }}
        body: |
          ## Changes
          - Automated release build
          - All tests passed ✅
          - Framework validated ✅
        draft: false
        prerelease: false

    - name: Upload release assets
      uses: actions/upload-release-asset@v1
      env:
        GITHUB_TOKEN: ${{ secrets.GITHUB_TOKEN }}
      with:
        upload_url: ${{ steps.create_release.outputs.upload_url }}
        asset_path: ./helix-core-${{ github.sha }}.zip
        asset_name: helix-core-${{ github.sha }}.zip
        asset_content_type: application/zip
```

### Docker Configuration

#### `Dockerfile`
```dockerfile
FROM node:18-alpine AS builder

WORKDIR /app

# Copy package files
COPY package*.json ./
COPY yarn.lock* ./

# Install dependencies
RUN npm ci --only=production

# Copy source code
COPY . .

# Build React NUI
RUN npm run build

# Production stage
FROM fivem/server:latest

# Install Node.js for runtime builds
RUN apk add --no-cache nodejs npm

# Set working directory
WORKDIR /server

# Copy built application
COPY --from=builder /app/nui ./nui/
COPY --from=builder /app/src ./src/
COPY --from=builder /app/modules ./modules/
COPY --from=builder /app/*.lua ./
COPY --from=builder /app/*.json ./
COPY --from=builder /app/*.js ./
COPY --from=builder /app/*.md ./

# Create necessary directories
RUN mkdir -p logs cache resources/[helix]

# Move framework files
RUN mv * resources/[helix]/ 2>/dev/null || true

# Expose ports
EXPOSE 30120/tcp
EXPOSE 30120/udp

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=3 \
  CMD curl -f http://localhost:30120/health || exit 1

# Start server
CMD ["bash", "run.sh", "+exec", "server.cfg"]
```

#### `.dockerignore`
```dockerfile
node_modules
npm-debug.log*
.git
.github
test
docs
*.md
.env
.cache
coverage
```

## 🚀 Automated Deployment

### Pterodactyl Panel Setup

1. **Install the Egg**
   ```bash
   # Upload the egg JSON to your Pterodactyl panel
   # Admin > Nests > Import Egg
   ```

2. **Create Server**
   ```
   Name: Helix-Core Server
   Owner: Your User
   Egg: Helix-Core Framework
   Docker Image: ghcr.io/pterodactyl/yolks:nodejs_18
   ```

3. **Configure Environment Variables**
   ```
   FRAMEWORK_VERSION=latest
   NODE_ENV=production
   AUTO_UPDATE=true
   SERVER_NAME=Your Server Name
   MAX_PLAYERS=64
   DB_HOST=your-database-host
   DB_NAME=helix_core
   DB_USER=your-db-user
   DB_PASS=your-db-password
   ```

4. **Start Server**
   ```bash
   # The egg will automatically:
   # 1. Download Helix-Core from GitHub
   # 2. Install dependencies
   # 3. Build React NUI
   # 4. Configure server
   # 5. Start FiveM server
   ```

### Webhook Integration

#### Discord Notifications

Create `.github/workflows/discord.yml`:

```yaml
name: Discord Notifications

on:
  release:
    types: [published]
  workflow_run:
    workflows: ["Helix-Core CI/CD"]
    types: [completed]

jobs:
  notify:
    runs-on: ubuntu-latest
    if: always()

    steps:
    - name: Discord notification on failure
      if: github.event.workflow_run.conclusion == 'failure'
      uses: rjstone/discord-webhook-notify@v1
      with:
        webhook_url: ${{ secrets.DISCORD_WEBHOOK }}
        title: "🚨 Build Failed"
        description: "Helix-Core build failed on ${{ github.ref_name }}"
        color: 0xff0000

    - name: Discord notification on success
      if: github.event.workflow_run.conclusion == 'success'
      uses: rjstone/discord-webhook-notify@v1
      with:
        webhook_url: ${{ secrets.DISCORD_WEBHOOK }}
        title: "✅ Build Successful"
        description: "Helix-Core build completed successfully"
        color: 0x00ff00
```

### Auto-Update System

#### Pterodactyl Auto-Update Script

```bash
#!/bin/bash
# Auto-update script for Pterodactyl

echo "Checking for Helix-Core updates..."

# Get current version
CURRENT_VERSION=$(cat /server/resources/[helix]/fxmanifest.lua | grep "version" | head -1 | sed 's/.*version '\''\([^'\'']*\)'\''.*/\1/')

# Check latest version from GitHub
LATEST_VERSION=$(curl -s https://api.github.com/repos/YOUR_USERNAME/helix-core-framework/releases/latest | jq -r '.tag_name' | sed 's/v//')

if [ "$CURRENT_VERSION" != "$LATEST_VERSION" ]; then
    echo "New version available: $LATEST_VERSION (current: $CURRENT_VERSION)"

    # Backup current installation
    cp -r /server/resources/[helix] /server/resources/[helix].backup

    # Download new version
    cd /tmp
    wget -O helix-core.zip "https://github.com/YOUR_USERNAME/helix-core-framework/archive/refs/tags/v${LATEST_VERSION}.zip"
    unzip -o helix-core.zip
    cd helix-core-framework-${LATEST_VERSION}

    # Build new version
    npm ci
    npm run build

    # Deploy new version
    cp -r * /server/resources/[helix]/

    # Restart server
    echo "Update completed. Restarting server..."
    # Server restart command would go here

else
    echo "Already up to date (version $CURRENT_VERSION)"
fi
```

## 🔧 Troubleshooting

### Common GitHub Issues

#### Authentication Problems
```bash
# Use personal access token
git remote set-url origin https://YOUR_USERNAME:YOUR_TOKEN@github.com/YOUR_USERNAME/helix-core-framework.git

# Or use SSH
git remote set-url origin git@github.com:YOUR_USERNAME/helix-core-framework.git
```

#### Large File Issues
```bash
# Use Git LFS for large files
git lfs install
git lfs track "*.zip"
git lfs track "*.db"

# Check file sizes
find . -size +50M -type f
```

### Pterodactyl Issues

#### Egg Installation Failures
```bash
# Check logs
tail -f /var/log/pterodactyl/wings.log

# Manual installation
cd /server
wget -O install.sh "https://raw.githubusercontent.com/YOUR_USERNAME/helix-core-framework/main/scripts/install.sh"
chmod +x install.sh
./install.sh
```

#### Build Failures
```bash
# Check Node.js version
node --version

# Clear cache and rebuild
npm cache clean --force
rm -rf node_modules package-lock.json
npm install
npm run build
```

#### Database Connection Issues
```bash
# Test database connection
mysql -h $DB_HOST -u $DB_USER -p$DB_PASS $DB_NAME -e "SELECT 1;"

# Check MySQL service
systemctl status mysql
```

### Performance Issues

#### High Memory Usage
```bash
# Monitor memory usage
ps aux --sort=-%mem | head -10

# Check Node.js heap size
node --max-old-space-size=4096

# Optimize webpack build
npm run analyze
```

#### Slow Builds
```bash
# Use build cache
npm run build -- --cache

# Parallel processing
export JOBS=max

# Exclude unnecessary files
echo "test/" >> .dockerignore
```

## 📊 Monitoring & Analytics

### Server Monitoring

```bash
# Add to Pterodactyl startup
# Monitor CPU, memory, and disk usage
# Send alerts on high usage
```

### GitHub Insights

```bash
# View repository stats
curl -s https://api.github.com/repos/YOUR_USERNAME/helix-core-framework | jq '.stargazers_count, .forks_count'

# Clone analytics
# Use GitHub's built-in insights
# https://github.com/YOUR_USERNAME/helix-core-framework/graphs
```

### Performance Metrics

```yaml
# Add to GitHub Actions
- name: Performance testing
  run: |
    npm run test:performance
    # Upload results to external service
```

---

## 🎯 Quick Start Summary

### 1. GitHub Setup
```bash
git clone https://github.com/YOUR_USERNAME/helix-core-framework.git
cd helix-core-framework
npm install
npm test
npm run build
git add .
git commit -m "Initial setup"
git push origin main
```

### 2. Pterodactyl Setup
1. Import the Helix-Core egg
2. Create a new server
3. Configure environment variables
4. Start the server (auto-installs)

### 3. Deployment
```bash
# Automatic deployment via GitHub Actions
# Manual deployment: Download from releases
wget https://github.com/YOUR_USERNAME/helix-core-framework/releases/download/v1.0.0/helix-core-v1.0.0.zip
unzip helix-core-v1.0.0.zip
```

**Helix-Core is now fully deployed and automated!** 🚀

Happy coding and deploying with Helix-Core! 🎉

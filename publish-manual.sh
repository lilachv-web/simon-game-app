#!/bin/bash
# =============================================================================
# Simon Game - Manual Publish to GitHub (No GitHub CLI Required)
# =============================================================================
# This script helps you push your code to GitHub manually.
# Run with: bash publish-manual.sh
# =============================================================================

set -e

echo ""
echo "🚀 ═══════════════════════════════════════════════"
echo "   PUBLISH TO YOUR GITHUB (MANUAL)"
echo "═══════════════════════════════════════════════════"
echo ""

# Repository name
REPO_NAME="simon-game-app"

# Get GitHub username
echo "📝 Please enter your GitHub username:"
read -r GITHUB_USER

if [ -z "$GITHUB_USER" ]; then
    echo "❌ GitHub username is required."
    exit 1
fi

echo ""
echo "✅ Using GitHub username: $GITHUB_USER"
echo ""

# Check if git is initialized
if [ ! -d .git ]; then
    echo "📦 Initializing git repository..."
    git init
    git branch -M main
fi

# Check if there are uncommitted changes
if ! git diff-index --quiet HEAD -- 2>/dev/null; then
    echo "📝 Staging all changes..."
    git add .
    
    echo "💾 Committing changes..."
    git commit -m "Initial commit: Simon Game App" || echo "   (No changes to commit)"
fi

# Update remote and push
echo ""
echo "📤 Setting up GitHub remote..."

# Remove old remotes if they exist
git remote remove origin 2>/dev/null || true
git remote remove cday 2>/dev/null || true

# Add new remote
REPO_URL="https://github.com/$GITHUB_USER/$REPO_NAME.git"
git remote add origin "$REPO_URL"

echo ""
echo "⚠️  IMPORTANT: You need to create the repository on GitHub first!"
echo ""
echo "   1. Go to: https://github.com/new"
echo "   2. Repository name: $REPO_NAME"
echo "   3. Make it Public (or Private)"
echo "   4. DO NOT initialize with README, .gitignore, or license"
echo "   5. Click 'Create repository'"
echo ""
read -p "   Press Enter after you've created the repository on GitHub... " -r
echo ""

# Push
echo "📤 Pushing code to GitHub..."
if git push -u origin main 2>&1 | grep -q "remote: Repository not found"; then
    echo ""
    echo "❌ Repository not found on GitHub."
    echo "   Please make sure you created: https://github.com/$GITHUB_USER/$REPO_NAME"
    echo "   And that it's spelled correctly."
    exit 1
fi

echo ""
echo "═══════════════════════════════════════════════════"
echo "   ✅ SUCCESS!"
echo "═══════════════════════════════════════════════════"
echo ""
echo "   Your repository: https://github.com/$GITHUB_USER/$REPO_NAME"
echo ""
echo "   Next step: Deploy on Render"
echo "   1. Go to: https://dashboard.render.com"
echo "   2. Click: New → Blueprint"
echo "   3. Select your repository"
echo ""
echo "═══════════════════════════════════════════════════"
echo ""

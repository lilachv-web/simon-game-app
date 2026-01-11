#!/bin/bash
# =============================================================================
# Simon Game - Publish to Your GitHub
# =============================================================================
# This script creates your own GitHub repository and pushes the code.
# Run with: npm run publish
# =============================================================================

set -e

echo ""
echo "🚀 ═══════════════════════════════════════════════"
echo "   PUBLISH TO YOUR GITHUB"
echo "═══════════════════════════════════════════════════"
echo ""

# Repository name
REPO_NAME="simon-game-app"

# Find GitHub CLI
GH_CMD=""
if command -v gh &> /dev/null; then
    GH_CMD="gh"
elif [ -f /opt/homebrew/bin/gh ]; then
    GH_CMD="/opt/homebrew/bin/gh"
elif [ -f /usr/local/bin/gh ]; then
    GH_CMD="/usr/local/bin/gh"
fi

# Check if gh CLI is installed and authenticated
if [ -n "$GH_CMD" ] && $GH_CMD auth status &> /dev/null; then
    # Use GitHub CLI if available
    echo "✅ Using GitHub CLI"
    GITHUB_USER=$($GH_CMD api user -q .login)
    echo "✅ Logged in as: $GITHUB_USER"
    echo ""
    
    # Remove old remotes if they exist (before creating repo)
    git remote remove origin 2>/dev/null || true
    git remote remove cday 2>/dev/null || true
    
    # Check if git is initialized
    if [ ! -d .git ]; then
        echo "📦 Initializing git repository..."
        git init
        git branch -M main
    fi
    
    # Check if there are uncommitted changes
    if ! git diff-index --quiet HEAD -- 2>/dev/null || [ -z "$(git log --oneline 2>/dev/null)" ]; then
        echo "📝 Staging all changes..."
        git add .
        echo "💾 Committing changes..."
        git commit -m "Initial commit: Simon Game App" || echo "   (No changes to commit)"
    fi
    
    # Check if repo already exists
    if $GH_CMD repo view "$GITHUB_USER/$REPO_NAME" &> /dev/null; then
        echo "⚠️  Repository $GITHUB_USER/$REPO_NAME already exists!"
        echo "   Will push to existing repository..."
        echo ""
    else
        # Create the repository
        echo "📦 Creating repository: $GITHUB_USER/$REPO_NAME"
        $GH_CMD repo create "$REPO_NAME" --public --source=. --remote=origin --push 2>/dev/null || true
        echo ""
        echo "✅ Repository created or already exists!"
    fi
else
    # Fallback to manual method
    echo "ℹ️  GitHub CLI not available, using manual method"
    echo ""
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
    if ! git diff-index --quiet HEAD -- 2>/dev/null || [ -z "$(git log --oneline 2>/dev/null)" ]; then
        echo "📝 Staging all changes..."
        git add .
        
        echo "💾 Committing changes..."
        git commit -m "Initial commit: Simon Game App" || echo "   (No changes to commit)"
    fi
    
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
fi

# Update remote and push
echo "📤 Pushing code to GitHub..."

# Remove old remotes if they exist
git remote remove origin 2>/dev/null || true
git remote remove cday 2>/dev/null || true

# Add new remote
git remote add origin "https://github.com/$GITHUB_USER/$REPO_NAME.git"

# Push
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

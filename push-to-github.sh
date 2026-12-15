#!/bin/bash
# My Car: log in to GitHub, upload this project, and start the APK build.
# Run on your Mac:  bash push-to-github.sh
set -e
cd "$(dirname "$0")"
REPO_NAME="my-car"

echo "== 1. Checking tools =="
if ! command -v git >/dev/null 2>&1; then
  echo "Git is missing. A window will open to install Apple's developer tools."
  echo "Click Install, wait for it to finish, then run this script again."
  xcode-select --install || true
  exit 1
fi
if ! command -v gh >/dev/null 2>&1; then
  if ! command -v brew >/dev/null 2>&1; then
    echo "Installing Homebrew (it may ask for your Mac password)..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    if [ -x /opt/homebrew/bin/brew ]; then eval "$(/opt/homebrew/bin/brew shellenv)"; fi
    if [ -x /usr/local/bin/brew ]; then eval "$(/usr/local/bin/brew shellenv)"; fi
  fi
  echo "Installing GitHub CLI (gh)..."
  brew install gh
fi

echo "== 2. GitHub login =="
if ! gh auth status >/dev/null 2>&1; then
  echo "Choose: GitHub.com -> HTTPS -> Yes -> Login with a web browser."
  echo "Copy the code it shows, press Enter, and paste the code in the browser."
  gh auth login --hostname github.com --git-protocol https --web
fi
gh auth setup-git
LOGIN="$(gh api user -q .login)"
echo "Logged in as: $LOGIN"

echo "== 3. Saving the project =="
if [ ! -d .git ]; then git init -b main; fi
if [ -z "$(git config user.email || true)" ]; then
  git config user.name "$LOGIN"
  git config user.email "$(gh api user -q .id)+$LOGIN@users.noreply.github.com"
fi
git add -A
MSG="${1:-My Car update}"
git commit -m "$MSG" || echo "(nothing new to save)"

echo "== 4. Creating the GitHub project =="
echo "The in-app Update button can only see new versions if the project is PUBLIC."
echo "Public means anyone can see the app code and download the app (no personal data is in it)."
read -r -p "Make the project public so in-app updates work? (y/n) " PUB
if gh repo view "$LOGIN/$REPO_NAME" >/dev/null 2>&1; then
  git remote get-url origin >/dev/null 2>&1 || git remote add origin "https://github.com/$LOGIN/$REPO_NAME.git"
  if [ "$PUB" = "y" ] || [ "$PUB" = "Y" ]; then
    gh repo edit "$LOGIN/$REPO_NAME" --visibility public --accept-visibility-change-consequences
  fi
else
  if [ "$PUB" = "y" ] || [ "$PUB" = "Y" ]; then VIS="--public"; else VIS="--private"; fi
  gh repo create "$REPO_NAME" $VIS --source=. --remote=origin
fi

echo "== 5. Saving the signing key on GitHub (kept secret) =="
if [ -f signing/debug.keystore ]; then
  base64 < signing/debug.keystore | tr -d '\n' | gh secret set DEBUG_KEYSTORE_B64 --repo "$LOGIN/$REPO_NAME"
  echo "Signing key saved."
else
  echo "WARNING: signing/debug.keystore not found. Updates may not install over the old app."
fi

echo "== 6. Uploading =="
git push -u origin main

echo ""
echo "Done! GitHub is now building your APK (takes about 5 minutes)."
echo "Watch it here:   https://github.com/$LOGIN/$REPO_NAME/actions"
echo "Download APK:    https://github.com/$LOGIN/$REPO_NAME/releases"
open "https://github.com/$LOGIN/$REPO_NAME/actions" 2>/dev/null || true

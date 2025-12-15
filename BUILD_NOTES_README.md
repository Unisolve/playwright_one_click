# Portable Playwright Test Bundle - Build Notes

This document describes how to build a portable, one-click Playwright test bundle for deployment to users who may not have Node.js, Git, or Playwright installed.

## Overview

The bundle is entirely self-contained: portable Node.js, portable Git (with Bash), pre-installed npm dependencies, and pre-downloaded Playwright browsers. Users extract and run — no installation required, no admin rights needed.

## Target Bundle Structure

```
playwright_one_click/
├── node/                      # Portable Node.js
│   ├── node.exe
│   ├── npm.cmd
│   ├── npx.cmd
│   └── ...
├── git/                       # Portable Git (includes Bash)
│   ├── bin/
│   │   ├── bash.exe
│   │   ├── git.exe
│   │   └── ...
│   └── ...
├── browsers/                  # Pre-downloaded Playwright Chromium
│   └── chromium-XXXXXX/
├── tests/                     # Your Playwright test project
│   ├── node_modules/          # Pre-installed dependencies
│   ├── package.json
│   ├── package-lock.json
│   └── ...
├── run-tests.bat              # One-click test runner
├── open-bash.bat              # Opens Git Bash with environment configured
└── README.txt                 # Instructions for end users
```

## Prerequisites (On Your Build Machine)

- Git Bash (or similar shell)
- Internet access to download components

## Step 1: Create Bundle Directory

```bash
BUNDLE_DIR="./playwright_one_click"
mkdir -p "$BUNDLE_DIR"
```

## Step 2: Download and Extract Portable Node.js

Download the **Windows Binary (.zip)** — not the MSI installer — from:

```
https://nodejs.org/dist/v20.x.x/node-v20.x.x-win-x64.zip
```

(Replace `v20.x.x` with the current LTS version.)

Extract to the bundle:

```bash
# Extract to bundle directory (creates node-v20.x.x-win-x64/ inside it)
unzip node-v20.x.x-win-x64.zip -d "$BUNDLE_DIR"

# Rename the extracted folder to 'node'
mv "$BUNDLE_DIR/node-v20.x.x-win-x64" "$BUNDLE_DIR/node"
```

**Important:** Do NOT use `unzip -d "$BUNDLE_DIR/node"` — this creates a nested structure `node/node-v20.x.x-win-x64/node.exe` instead of `node/node.exe`.

Verify the structure is correct:

```bash
ls "$BUNDLE_DIR/node/node.exe"
# Should succeed — if it fails, you have unwanted nesting
```

## Step 3: Download and Extract Portable Git

Download from GitHub releases. **Important:** On the releases page, you must click "Assets" to expand the hidden download links.

Direct link pattern:
```
https://github.com/git-for-windows/git/releases/download/v2.52.0.windows.1/PortableGit-2.52.0-64-bit.7z.exe
```

The `.7z.exe` file is a self-extracting archive. Double-click it and point extraction to `$BUNDLE_DIR/git`.

**Note:** If you extract manually with 7-Zip, you must run `post-install.bat` inside the extracted folder or Git won't work correctly.

## Step 4: Copy Your Test Repository

**Important:** Copy the *contents* of your playwright directory, not the directory itself.

If your repo structure is:
```
my-playwright-tests/
└── playwright/
    ├── package.json
    ├── package-lock.json
    └── ...
```

Then copy like this:

```bash
# Make sure tests/ doesn't already exist, or you'll get unwanted nesting
rm -rf "$BUNDLE_DIR/tests"
cp -r ./my-playwright-tests/playwright "$BUNDLE_DIR/tests"
```

**Why?** If `$BUNDLE_DIR/tests` already exists, `cp -r source target` puts `source` *inside* `target`, giving you `tests/playwright/`. When `target` doesn't exist, it creates `target` with the contents of `source`.

Verify the structure is correct:

```bash
ls "$BUNDLE_DIR/tests/"
# Should show: package.json, package-lock.json, etc. — NOT a nested playwright/ folder
```

## Step 5: Install npm Dependencies

**Critical:** You must use the portable Node, not your system Node.

```bash
# Prepend portable Node to PATH
export PATH="$(pwd)/$BUNDLE_DIR/node:$PATH"

# Verify you're using the portable Node
which npm
# Should point to your bundle's node folder, NOT /c/Program Files/nodejs/

cd "$BUNDLE_DIR/tests"
npm ci
```

**Note on `npm ci` vs `npm install`:**

- `npm ci` requires a `package-lock.json` file and does a clean, reproducible install
- If you don't have a lockfile, use `npm install` instead (but consider committing the generated lockfile for reproducibility)

## Step 6: Download Playwright Browser

**This step must come AFTER npm install** — you can't run `npx playwright` until Playwright is installed in `node_modules`.

```bash
# Still in $BUNDLE_DIR/tests, with portable Node in PATH
export PLAYWRIGHT_BROWSERS_PATH="$(pwd)/../browsers"
npx playwright install chromium
```

This downloads Chromium into `$BUNDLE_DIR/browsers/` rather than the default location in `%LOCALAPPDATA%`.

## Step 7: Create Launcher Scripts

### open-bash.bat

For interactive use (opens Git Bash with correct environment):

```batch
@echo off
setlocal

:: Set up paths relative to this script's location
set "ROOT=%~dp0"
set "PATH=%ROOT%node;%ROOT%git\bin;%PATH%"
set "PLAYWRIGHT_BROWSERS_PATH=%ROOT%browsers"

:: Launch Git Bash
start "" "%ROOT%git\bin\bash.exe" --login -i
```

### run-tests.bat

One-click test execution:

```batch
@echo off
setlocal

set "ROOT=%~dp0"
set "PATH=%ROOT%node;%ROOT%git\bin;%PATH%"
set "PLAYWRIGHT_BROWSERS_PATH=%ROOT%browsers"

cd /d "%ROOT%tests"
call npx playwright test %*

pause
```

## Step 8: Package for Distribution

**Simple zip:**

```bash
zip -r playwright_one_click.zip playwright_one_click/
```

**Self-extracting archive (nicer UX):**

```bash
7z a -sfx7z.sfx playwright_one_click.exe playwright_one_click/
```

## Expected Bundle Size

Approximate sizes:

| Component          | Size       |
|--------------------|------------|
| Node.js            | ~30 MB     |
| Portable Git       | ~250 MB    |
| Playwright Chromium| ~150 MB    |
| Tests + node_modules| ~50-100 MB |
| **Total (compressed)** | **~400-500 MB** |

## Complete Build Script

Here's the full build process in one script (adjust paths as needed):

```bash
#!/bin/bash
set -e

BUNDLE_DIR="./playwright_one_click"
NODE_ZIP="./downloads/node-v20.x.x-win-x64.zip"
SOURCE_REPO="./my-playwright-tests"

# Clean and create bundle directory
rm -rf "$BUNDLE_DIR"
mkdir -p "$BUNDLE_DIR"

# 1. Extract portable Node
unzip "$NODE_ZIP" -d "$BUNDLE_DIR"
mv "$BUNDLE_DIR"/node-v* "$BUNDLE_DIR/node"

# 2. Portable Git should already be extracted to $BUNDLE_DIR/git
# (manual step due to self-extracting exe)

# 3. Copy test project (contents, not the directory)
cp -r "$SOURCE_REPO/playwright" "$BUNDLE_DIR/tests"

# 4. Set PATH to use portable Node
export PATH="$(pwd)/$BUNDLE_DIR/node:$PATH"

# 5. Install dependencies
cd "$BUNDLE_DIR/tests"
npm ci

# 6. Download Playwright browser
export PLAYWRIGHT_BROWSERS_PATH="$(pwd)/../browsers"
npx playwright install chromium

cd ../..

# 7. Copy launcher scripts (create these separately)
# cp ./launchers/*.bat "$BUNDLE_DIR/"

echo "Bundle created successfully in $BUNDLE_DIR"
```

## Troubleshooting

### "npm ci" fails with lockfile error

Your project needs a `package-lock.json`. Either:
- Use `npm install` instead, or
- Generate one: run `npm install` in your source repo and commit the lockfile

### Wrong Node/npm being used

Verify with `which npm` or `which node`. If it shows your system installation (e.g., `/c/Program Files/nodejs/`), your PATH isn't set correctly. The portable Node directory must come *before* your system directories in PATH.

### Nested directory structure after copy

If you end up with `tests/playwright/` instead of `tests/package.json`, you copied the directory into an existing folder. Remove `tests/` and copy again.

### Nested Node directory structure

If `which node` still shows your system Node after setting PATH, check for nesting:

```bash
ls node/node.exe          # Should exist
ls node/node-v*/node.exe  # Should NOT exist
```

If nested, fix with:

```bash
mv node/node-v*/* node/
rmdir node/node-v*/
```

### Playwright can't find browser

Ensure `PLAYWRIGHT_BROWSERS_PATH` is set in your launcher scripts and points to the `browsers/` folder in your bundle.

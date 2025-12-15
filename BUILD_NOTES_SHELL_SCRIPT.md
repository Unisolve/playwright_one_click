# Notes on how to rebuild this installer in the future

This is directed at Unisolve staff, you won't need to run this on a client site. 

To run the tests here, see BLAH instead.

## The shell script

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

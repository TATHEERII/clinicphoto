#!/bin/bash
# Vercel Flutter Web Build Script
set -e

echo "=== Starting Flutter Web Build ==="

# Install Flutter via SDK download (faster than git clone)
FLUTTER_DIR="/vercel/.flutter"
FLUTTER_VERSION="3.44.4"
FLUTTER_URL="https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_${FLUTTER_VERSION}-stable.tar.xz"

if [ ! -d "$FLUTTER_DIR" ]; then
  echo "Downloading Flutter SDK v${FLUTTER_VERSION}..."
  curl -fsSL "$FLUTTER_URL" -o /tmp/flutter.tar.xz
  mkdir -p "$FLUTTER_DIR"
  tar xf /tmp/flutter.tar.xz -C "$FLUTTER_DIR" --strip-components=1
  rm /tmp/flutter.tar.xz
  echo "Flutter SDK installed."
else
  echo "Flutter SDK cached, skipping download."
fi

export PATH="$FLUTTER_DIR/bin:$PATH"
 
 # Fix git ownership for root user
 git config --global --add safe.directory /vercel/.flutter
 
 # Verify Flutter
 flutter --version

# Enable web
flutter config --enable-web

# Install dependencies
echo "=== Running flutter pub get ==="
flutter pub get

# Build web
echo "=== Building Flutter Web ==="
flutter build web --release \
  --dart-define=SUPABASE_URL="$SUPABASE_URL" \
  --dart-define=SUPABASE_ANON_KEY="$SUPABASE_ANON_KEY"

echo "=== Build Complete ==="
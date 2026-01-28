#!/bin/bash

# Suniorfit Production Build Script
# This script builds release versions for Android and iOS

set -e  # Exit on error

echo "🏗️  Suniorfit Production Build"
echo "================================"
echo ""

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Check if Flutter is installed
if ! command -v flutter &> /dev/null; then
    echo -e "${RED}❌ Flutter is not installed${NC}"
    exit 1
fi

# Clean previous builds
echo -e "${YELLOW}🧹 Cleaning previous builds...${NC}"
flutter clean
flutter pub get

echo ""
echo -e "${GREEN}✅ Clean complete${NC}"
echo ""

# Function to build Android
build_android() {
    echo -e "${YELLOW}📱 Building Android...${NC}"
    
    # Check if keystore is configured
    if [ ! -f "android/key.properties" ]; then
        echo -e "${RED}❌ android/key.properties not found${NC}"
        echo "Please create it with your keystore configuration"
        echo "See PRODUCTION_SETUP.md for details"
        return 1
    fi
    
    echo "Building App Bundle (AAB)..."
    flutter build appbundle --release
    
    echo "Building APK..."
    flutter build apk --release
    
    echo ""
    echo -e "${GREEN}✅ Android build complete${NC}"
    echo "📦 AAB: build/app/outputs/bundle/release/app-release.aab"
    echo "📦 APK: build/app/outputs/flutter-apk/app-release.apk"
    echo ""
}

# Function to build iOS
build_ios() {
    echo -e "${YELLOW}🍎 Building iOS...${NC}"
    
    # Check if on macOS
    if [[ "$OSTYPE" != "darwin"* ]]; then
        echo -e "${RED}❌ iOS builds require macOS${NC}"
        return 1
    fi
    
    # Check if Xcode is installed
    if ! command -v xcodebuild &> /dev/null; then
        echo -e "${RED}❌ Xcode is not installed${NC}"
        return 1
    fi
    
    echo "Building IPA..."
    flutter build ipa --release
    
    echo ""
    echo -e "${GREEN}✅ iOS build complete${NC}"
    echo "📦 IPA: build/ios/ipa/app.ipa"
    echo ""
    echo "Next steps:"
    echo "1. Open Xcode and go to Window > Organizer"
    echo "2. Select your archive and click 'Distribute App'"
    echo "3. Follow the wizard to upload to App Store Connect"
    echo ""
}

# Parse arguments
BUILD_ANDROID=false
BUILD_IOS=false

if [ $# -eq 0 ]; then
    # No arguments, ask user
    echo "Which platform do you want to build?"
    echo "1) Android"
    echo "2) iOS"
    echo "3) Both"
    read -p "Enter your choice (1-3): " choice
    
    case $choice in
        1) BUILD_ANDROID=true ;;
        2) BUILD_IOS=true ;;
        3) BUILD_ANDROID=true; BUILD_IOS=true ;;
        *) echo "Invalid choice"; exit 1 ;;
    esac
else
    # Parse command line arguments
    for arg in "$@"; do
        case $arg in
            --android|-a)
                BUILD_ANDROID=true
                ;;
            --ios|-i)
                BUILD_IOS=true
                ;;
            --all)
                BUILD_ANDROID=true
                BUILD_IOS=true
                ;;
            *)
                echo "Unknown argument: $arg"
                echo "Usage: $0 [--android|-a] [--ios|-i] [--all]"
                exit 1
                ;;
        esac
    done
fi

# Build platforms
if [ "$BUILD_ANDROID" = true ]; then
    build_android
fi

if [ "$BUILD_IOS" = true ]; then
    build_ios
fi

echo ""
echo -e "${GREEN}✨ Build process complete!${NC}"
echo ""
echo "📝 Remember to test the release builds before uploading to stores:"
echo "   - Test on real devices"
echo "   - Verify all features work correctly"
echo "   - Check app performance"
echo "   - Test offline functionality"
echo ""

#!/bin/bash

# Script to fix sms_advanced plugin issues
# Run this after 'flutter pub get' if you encounter build errors

PLUGIN_PATH="$HOME/.pub-cache/hosted/pub.dev/sms_advanced-1.1.0"

# Fix Android namespace issue
ANDROID_BUILD_GRADLE="$PLUGIN_PATH/android/build.gradle"
if [ -f "$ANDROID_BUILD_GRADLE" ]; then
    if ! grep -q "namespace 'com.elyudde.sms_advanced'" "$ANDROID_BUILD_GRADLE"; then
        echo "Adding namespace to sms_advanced Android build.gradle..."
        sed -i '' "s/android {/android {\n    namespace 'com.elyudde.sms_advanced'/" "$ANDROID_BUILD_GRADLE"
        echo "✓ Fixed Android namespace"
    else
        echo "✓ Android namespace already fixed"
    fi
else
    echo "⚠ Android build.gradle not found at $ANDROID_BUILD_GRADLE"
fi

# Fix iOS duplicate interface issue
IOS_CLASSES="$PLUGIN_PATH/ios/Classes"
if [ -d "$IOS_CLASSES" ]; then
    if [ -f "$IOS_CLASSES/SmsAdvancedPlugin.h" ] || [ -f "$IOS_CLASSES/SmsAdvancedPlugin.m" ]; then
        echo "Removing conflicting Objective-C files from sms_advanced iOS..."
        rm -f "$IOS_CLASSES/SmsAdvancedPlugin.h"
        rm -f "$IOS_CLASSES/SmsAdvancedPlugin.m"
        echo "✓ Removed iOS Objective-C files"
    else
        echo "✓ iOS Objective-C files already removed"
    fi
else
    echo "⚠ iOS Classes directory not found at $IOS_CLASSES"
fi

echo "Done!"


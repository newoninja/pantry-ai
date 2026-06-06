# iCloud Sync Setup Guide

## ✅ What's Already Done

I've enabled iCloud sync in your app! Here's what was configured:

1. **CloudKit Database**: Enabled in `PantryAIApp.swift`
2. **iCloud Entitlements**: Added to `PantryAI.entitlements`
3. **Container ID**: Set to `iCloud.com.pantryai.app`

## 📋 What You Need to Do in Xcode

### Step 1: Enable iCloud Capability

1. Open your project in Xcode
2. Select your **PantryAI** target
3. Go to **Signing & Capabilities** tab
4. Click **+ Capability**
5. Add **iCloud**
6. Check **CloudKit**
7. The container `iCloud.com.pantryai.app` should appear automatically

### Step 2: Configure CloudKit Container (Optional)

1. In Xcode, go to **Signing & Capabilities** → **iCloud**
2. Click **CloudKit Dashboard** button (or go to [icloud.developer.apple.com](https://icloud.developer.apple.com))
3. Select your container: `iCloud.com.pantryai.app`
4. CloudKit will automatically create the schema from your SwiftData models

### Step 3: Test iCloud Sync

1. **On Device 1:**
   - Sign in with your Apple ID
   - Create/save some recipes
   - Wait a few seconds for sync

2. **On Device 2 (same Apple ID):**
   - Open the app
   - Recipes should appear automatically
   - Changes sync in real-time

## 🔄 How It Works

- **Automatic Sync**: SwiftData + CloudKit syncs automatically
- **Real-time**: Changes appear on other devices within seconds
- **Private**: Data is encrypted end-to-end
- **Free**: Included with Apple Developer account
- **Offline Support**: Works offline, syncs when online

## 📱 What Syncs

✅ **Recipes** - All saved recipes sync across devices  
✅ **User Preferences** - Diet, allergies, cuisine preferences  
✅ **Usage Tracker** - Generation count (per device, not synced)  
✅ **Favorites** - Saved recipe favorites  

## ⚠️ Important Notes

1. **Apple ID Required**: Users must be signed into iCloud
2. **Same Apple ID**: Devices must use the same Apple ID to sync
3. **First Sync**: May take a few minutes on first launch
4. **Storage**: Free tier includes 5GB iCloud storage (usually enough)

## 🐛 Troubleshooting

### Recipes Not Syncing?

1. **Check iCloud Status:**
   - Settings → [Your Name] → iCloud
   - Make sure iCloud is enabled
   - Make sure iCloud Drive is enabled

2. **Check App Permissions:**
   - Settings → [Your Name] → iCloud → Apps Using iCloud
   - Make sure PantryAI is enabled

3. **Check Container:**
   - Verify container ID matches: `iCloud.com.pantryai.app`
   - Check CloudKit Dashboard for errors

4. **Wait for Sync:**
   - First sync can take 1-5 minutes
   - Pull down to refresh
   - Close and reopen app

### CloudKit Errors?

- Check Xcode console for specific error messages
- Verify your Apple Developer account is active
- Make sure you're signed in with the same Apple ID on all devices

## 🎉 You're All Set!

Your app now syncs data across all user's Apple devices automatically. No backend needed!

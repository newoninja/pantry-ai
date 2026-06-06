# Fix Black Screen & Duplicate App Issue

## Problem
- App shows black screen
- Two PantryAI apps installed on phone

## Root Cause
You have TWO Xcode projects in your workspace:
1. `PantryAI.xcodeproj` (correct one - use this!)
2. `Pantry AI/Pantry AI.xcodeproj` (old project - causing duplicates)

## Solution

### Step 1: Delete the Old Project
1. Close Xcode completely
2. Delete the entire `Pantry AI` folder from your workspace
3. This removes the duplicate project that's causing the second app

### Step 2: Clean Build
1. Open `PantryAI.xcodeproj` (the correct one)
2. Product → Clean Build Folder (Shift+Cmd+K)
3. Product → Build (Cmd+B)

### Step 3: Delete Old App from Phone
1. On your iPhone, delete BOTH PantryAI apps
2. Rebuild and install from Xcode

### Step 4: Verify
- Only ONE app should install
- App should show the tab bar interface (not black screen)

## What Was Fixed

1. **ModelContainer**: Now has fallback logic - tries iCloud first, then local storage, then in-memory if all else fails
2. **Duplicate @main**: Removed from old app file
3. **Background**: Added explicit background to ContentView to prevent black screen
4. **Error Handling**: ModelContainer no longer crashes with fatalError

## If Still Black Screen

Check Xcode console for errors. The app will now:
- Try iCloud sync first
- Fall back to local storage if iCloud fails
- Use in-memory storage as last resort (data won't persist but app will work)

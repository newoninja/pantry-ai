# PantryAI

AI-powered recipe generator that creates personalized recipes from your available ingredients.

## Project Structure

```
PantryAI/
├── PantryAI/                    # Main app source code
│   ├── Models/                  # SwiftData models
│   ├── Views/                   # SwiftUI views
│   ├── Services/                # Business logic services
│   ├── ViewModels/              # View models
│   └── Resources/               # Assets and colors
├── PantryAI.xcodeproj/          # Xcode project
└── docs/                        # Documentation files
```

## Features

- 🎯 **AI Recipe Generation** - Generate recipes from ingredients using Grok API
- 📸 **Vision Recognition** - Scan ingredients with camera or photos
- 🎤 **Voice Input** - Speak your ingredients
- 📝 **Recipe Management** - Save, edit, favorite, and share recipes
- 🛒 **Shopping Lists** - Generate shopping lists for missing ingredients
- ⚖️ **Recipe Scaling** - Scale recipes to different serving sizes
- 🔄 **Ingredient Substitutions** - Find ingredient alternatives
- 🌓 **Dark Mode** - Light and dark mode support
- ☁️ **iCloud Sync** - Sync recipes across devices (when enabled)
- 🍎 **Sign in with Apple** - Secure account management

## Setup

1. Open `PantryAI.xcodeproj` in Xcode
2. The API key is automatically initialized from Keychain
3. Build and run on iOS 17.0+

## Documentation

See the `docs/` folder for setup guides:
- `README_API_KEY.md` - API key configuration
- `ICLOUD_SETUP.md` - iCloud sync setup
- `PAYMENT_SETUP_GUIDE.md` - In-app purchase setup
- `STORAGE_OPTIONS.md` - Data storage options
- `FIX_PROVISIONING.md` - Troubleshooting provisioning issues
- `FIX_BLACK_SCREEN.md` - Troubleshooting black screen issues

## Requirements

- iOS 17.0+
- Xcode 15.0+
- Swift 5.9+

## Bundle Identifier

`com.owenspain.pantryai`


## API keys / configuration

This repository ships with **placeholder credentials only** — no real keys are committed.
To run it, supply your own API key(s) by replacing the `YOUR_*_API_KEY` placeholders in the
source (or wiring them to the matching environment variable / Keychain). Never commit real keys.

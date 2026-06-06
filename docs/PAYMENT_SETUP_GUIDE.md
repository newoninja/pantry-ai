# Payment Setup Guide for App Store Release

This guide will help you set up in-app purchases and subscriptions so users can pay for premium features when you release your app.

## Prerequisites

1. **Apple Developer Account** - You need a paid Apple Developer Program membership ($99/year)
2. **App Store Connect Access** - Your app must be registered in App Store Connect

## Step 1: Configure In-App Purchases in App Store Connect

### 1.1 Create Your App in App Store Connect

1. Go to [App Store Connect](https://appstoreconnect.apple.com)
2. Click **My Apps** → **+** → **New App**
3. Fill in:
   - Platform: iOS
   - Name: PantryAI
   - Primary Language: English
   - Bundle ID: `com.pantryai.app` (must match your Xcode project)
   - SKU: `pantryai-001` (unique identifier)

### 1.2 Create Subscription Product

1. In your app, go to **Features** → **In-App Purchases**
2. Click **+** to create a new subscription
3. Choose **Auto-Renewable Subscription**
4. Fill in:
   - **Reference Name**: Premium Monthly
   - **Product ID**: `com.pantryai.premium.monthly` (must match `SubscriptionService.monthlySubscriptionID`)
   - **Subscription Group**: Create a new group (e.g., "PantryAI Premium")
   - **Subscription Duration**: 1 Month
   - **Price**: Set your price (e.g., $5.99/month)

5. Add **Localizations**:
   - Add display name and description for each language
   - Example: "Unlock unlimited recipe generations"

6. Add **Subscription Information**:
   - Review Information
   - Subscription Benefits (what users get)

7. **Save** and submit for review (you can do this later)

## Step 2: Configure Your Xcode Project

### 2.1 Enable In-App Purchase Capability

1. In Xcode, select your project
2. Go to **Signing & Capabilities**
3. Click **+ Capability**
4. Add **In-App Purchase**

### 2.2 Verify Product ID

Make sure your product ID in code matches App Store Connect:
- File: `PantryAI/Services/SubscriptionService.swift`
- Line 9: `static let monthlySubscriptionID = "com.pantryai.premium.monthly"`
- This must match the Product ID in App Store Connect exactly

## Step 3: Test Your Subscriptions

### 3.1 Using Sandbox Testing

1. In App Store Connect, create **Sandbox Testers**:
   - Go to **Users and Access** → **Sandbox Testers**
   - Create test accounts (use different emails than your Apple ID)

2. Test on Device:
   - Sign out of your Apple ID on the test device
   - Run your app
   - When prompted, sign in with a Sandbox Tester account
   - Test the subscription purchase flow

### 3.2 Using StoreKit Configuration (Local Testing)

1. In Xcode, go to **Product** → **Scheme** → **Edit Scheme**
2. Select **Run** → **Options**
3. Under **StoreKit Configuration**, select your `Configuration.storekit` file
4. Run the app - purchases will work locally without App Store Connect

## Step 4: Submit Your App for Review

### 4.1 Before Submission Checklist

- [ ] Subscription product is approved in App Store Connect
- [ ] App Store listing is complete (screenshots, description, etc.)
- [ ] Privacy policy URL is set (required for subscriptions)
- [ ] Terms of Service URL is set
- [ ] Test your subscription flow thoroughly
- [ ] Test restore purchases functionality

### 4.2 Privacy Policy Requirements

Apple requires a privacy policy for apps with subscriptions. Include:
- What data you collect
- How you use it
- How users can delete their data
- Contact information

Host this on a website and add the URL in App Store Connect.

### 4.3 Submit for Review

1. In App Store Connect, go to your app
2. Click **+ Version or Platform**
3. Fill in version information
4. Upload your build from Xcode (Archive → Upload to App Store)
5. Answer App Review questions
6. Submit for review

## Step 5: After Approval

### 5.1 Monitor Subscriptions

- Check **Sales and Trends** in App Store Connect
- Monitor subscription metrics
- Set up email notifications for subscription events

### 5.2 Handle Subscription Events

Your code already handles:
- ✅ Purchase flow
- ✅ Restore purchases
- ✅ Subscription status checking
- ✅ Transaction verification

### 5.3 Important Notes

1. **Revenue Share**: Apple takes 30% (15% after first year for subscriptions)
2. **Tax Handling**: Apple handles taxes automatically
3. **Refunds**: Apple handles refunds, you'll see them in reports
4. **Subscription Management**: Users manage subscriptions in Settings → Apple ID → Subscriptions

## Troubleshooting

### Subscription Not Working?

1. **Check Product ID**: Must match exactly between code and App Store Connect
2. **Check Status**: Product must be "Ready to Submit" or "Approved"
3. **Check Capability**: In-App Purchase capability must be enabled
4. **Check Signing**: Use proper provisioning profile
5. **Check Sandbox**: Use Sandbox Tester account, not your real Apple ID

### Common Issues

- **"Product not found"**: Product ID mismatch or product not approved
- **"Purchase failed"**: Check internet connection, try Sandbox account
- **"Already purchased"**: Restore purchases or use different test account

## Additional Resources

- [App Store Connect Help](https://help.apple.com/app-store-connect/)
- [In-App Purchase Guide](https://developer.apple.com/in-app-purchase/)
- [StoreKit Documentation](https://developer.apple.com/documentation/storekit)
- [Subscription Best Practices](https://developer.apple.com/app-store/subscriptions/)

## Your Current Setup

✅ **Product ID**: `com.pantryai.premium.monthly`  
✅ **Subscription Service**: Already implemented  
✅ **Paywall UI**: Already implemented  
✅ **Restore Purchases**: Already implemented  

**Next Steps**: Create the subscription product in App Store Connect and test with Sandbox accounts!

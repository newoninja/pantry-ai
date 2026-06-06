# API Key Configuration

## Important Security Note

The Grok API key is now stored securely in the iOS Keychain. For security reasons, the hardcoded API key has been removed from the source code.

## Setting Up Your API Key

### Option 1: Environment Variable (Recommended for Development)

Set the `GROK_API_KEY` environment variable before running the app:

```bash
export GROK_API_KEY="your-api-key-here"
```

In Xcode:
1. Go to Product > Scheme > Edit Scheme
2. Select "Run" on the left
3. Go to "Arguments" tab
4. Under "Environment Variables", add:
   - Name: `GROK_API_KEY`
   - Value: `your-api-key-here`

### Option 2: First Run Migration

If you have an existing API key, the app will attempt to migrate it on first run. However, for security, you should:

1. Set the `GROK_API_KEY` environment variable
2. Or implement a settings screen to allow users to enter their API key

### Option 3: Production Deployment

For production apps:
- Never hardcode API keys in source code
- Use environment variables or secure configuration services
- Consider implementing a backend proxy to handle API calls
- Allow users to enter their own API keys through app settings

## Current Status

The app will check for the API key in this order:
1. iOS Keychain (most secure)
2. `GROK_API_KEY` environment variable
3. If neither exists, API calls will fail with a clear error message

## Security Best Practices

- Never commit API keys to version control
- Rotate API keys regularly
- Use environment variables for different environments (dev, staging, production)
- Consider using a backend service to proxy API calls instead of exposing keys to the client

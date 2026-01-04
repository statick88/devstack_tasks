# Firebase Environment Variables Configuration

This project uses `.env` files to manage Firebase credentials securely.

## Setup Instructions

### 1. Copy the template file
```bash
cp .env.example .env
```

### 2. Fill in your Firebase credentials
Edit the `.env` file with your actual Firebase project credentials. You can get these from the Firebase Console:

- Go to [Firebase Console](https://console.firebase.google.com/)
- Select your project (notas-90ba5)
- Navigate to Project Settings
- Add apps for each platform (Web, Android, iOS, macOS)
- Copy the configuration values to your `.env` file

### 3. Environment-specific configurations

The `.env` file supports different configurations for each platform:

| Variable | Platform | Description |
|----------|----------|-------------|
| `FIREBASE_API_KEY_WEB` | Web | API Key for web app |
| `FIREBASE_APP_ID_WEB` | Web | App ID for web app |
| `FIREBASE_MESSAGING_SENDER_ID_WEB` | Web | Messaging sender ID |
| `FIREBASE_API_KEY_ANDROID` | Android | API Key for Android |
| `FIREBASE_APP_ID_ANDROID` | Android | App ID for Android |
| `FIREBASE_MESSAGING_SENDER_ID_ANDROID` | Android | Messaging sender ID |
| `FIREBASE_API_KEY_IOS` | iOS | API Key for iOS |
| `FIREBASE_APP_ID_IOS` | iOS | App ID for iOS |
| `FIREBASE_MESSAGING_SENDER_ID_IOS` | iOS | Messaging sender ID |
| `FIREBASE_API_KEY_MACOS` | macOS | API Key for macOS |
| `FIREBASE_APP_ID_MACOS` | macOS | App ID for macOS |
| `FIREBASE_MESSAGING_SENDER_ID_MACOS` | macOS | Messaging sender ID |
| `FIREBASE_PROJECT_ID` | All | Firebase project ID |
| `FIREBASE_AUTH_DOMAIN` | All | Authentication domain |
| `FIREBASE_STORAGE_BUCKET` | All | Storage bucket URL |
| `FIREBASE_DATABASE_URL` | All | Firestore database URL |

### 4. Security Best Practices

- **Never commit `.env` to version control** - The `.env` file is already in `.gitignore`
- **Use `.env.example` as a template** - Commit this file with placeholder values
- **Use different Firebase projects for different environments** - Create separate `.env` files for development, staging, and production
- **Rotate API keys periodically** - Do this through Firebase Console

### 5. Multiple Environment Setup

Create environment-specific `.env` files:

```bash
.env           # Development (default)
.env.staging   # Staging environment
.env.prod      # Production environment
```

Update `lib/main.dart` to load the correct file:

```dart
await dotenv.load(fileName: isProduction ? '.env.prod' : '.env');
```

## Files Modified

- `pubspec.yaml` - Added `flutter_dotenv` dependency and `.env` asset
- `lib/firebase_options.dart` - Updated to load credentials from `.env`
- `lib/main.dart` - Added `.env` loading before Firebase initialization
- `.env.example` - Template file with placeholders
- `.env` - Actual credentials (not committed)
- `.gitignore` - Added `.env` patterns

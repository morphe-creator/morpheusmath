# Android Release Signing (Play Upload Key)

## Files

| File | Git | Purpose |
|------|-----|---------|
| `upload-keystore.jks` | ignored | Play Console upload key |
| `key.properties` | ignored | Passwords and alias |
| `key.properties.example` | tracked | Template |

## Backup (required)

1. Copy `upload-keystore.jks` to a secure offline backup (USB, password manager vault).
2. Save `storePassword`, `keyPassword`, and `keyAlias` with the backup.
3. Loss of this keystore requires Play Console upload-key reset.

## SHA-256 for Play Console / Firebase

```powershell
cd android
.\gradlew.bat signingReport
```

Use the **release** variant SHA-256 after `key.properties` is configured.

## First-time setup (already done in repo setup)

```powershell
keytool -genkeypair -v -storetype PKCS12 -keystore upload-keystore.jks -alias upload -keyalg RSA -keysize 2048 -validity 10000
```
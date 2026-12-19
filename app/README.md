# School Follow-up app

Flutter (Android, macOS, Web), Arabic RTL only. See `tools/gen-api-client.sh` to regenerate `packages/api_client` from `openapi.json`.

```
flutter pub get && flutter test
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8080
```

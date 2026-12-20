# ARS AI Editor – Starter Project

This is the first UI/API starter for a personal Android + Web video editing app.

## Included
- Flutter app shell with professional dark theme
- Same Flutter code can target Android and Web
- Select demo/reference video and original video
- Select output aspect ratio
- Submit both files as multipart upload to an n8n webhook
- Basic status display

## What is not implemented yet
- AI video analysis
- Automatic edit decision list generation
- FFmpeg rendering worker
- Final MP4 preview/download
- CapCut project export (CapCut does not provide a general public project-generation API)

## Requirements
- Flutter SDK installed on a development computer
- Android Studio for Android builds
- A web browser for Flutter Web testing
- n8n instance with a webhook

## Run
```bash
flutter pub get
flutter run
```

## Build Android APK
```bash
flutter build apk --release
```

## Build Web dashboard
```bash
flutter build web --release
```

## Connect n8n
Edit `lib/main.dart` and replace:
`https://YOUR-N8N-HOST/webhook/ars-video-edit`
with your n8n production webhook URL.

Never place Gemini/API secrets in the Flutter app. Keep them in n8n credentials.

## Mobile-only development note
You can manage n8n and test the app UI from Android, but building a signed APK and maintaining the backend is substantially easier with a computer or a cloud build service.

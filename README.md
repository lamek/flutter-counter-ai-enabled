# Flutter Flash-Lessons

A production-ready Flutter + Firebase starter template that generates AI-enabled mini-lessons using Gemini. This app replaces the default Flutter counter app with an interactive lesson generator where users select topics to get a specific pro-tip from an AI Flutter Expert.

## Architecture

This project uses:
- **Flutter** for the frontend UI, maintaining a clean native "blue/white" Material theme.
- **Firebase Functions (Node.js)** for the backend server logic, communicating securely with the Google Gemini API.
- **Google Generative AI** (`gemini-1.5-flash`) for creating concise 1-3 sentence mini-lessons based on the chosen topics.

> **Why a serverless function?**
> The AI logic happens on the server to protect your credentials. Storing API keys directly in the Flutter app is a major security risk. Using Firebase Functions and Secret Manager ensures your Gemini API key remains hidden from end-users.

## How to Make This Live

To run this app and deploy the server-side code, follow these steps:

### 1. Prerequisites
- A Firebase project with Blaze plan (required for external API requests).
- The [Firebase CLI](https://firebase.google.com/docs/cli) installed.
- Flutter installed and configured for your target platform.

### 2. Connect Your App to Firebase
Use the FlutterFire CLI to configure the app for your Firebase project:
```bash
flutterfire configure
```
*(This command generates `lib/firebase_options.dart` securely linking your Flutter app to Firebase).*

### 3. Setup Gemini API Key
To execute the AI function securely, you must store your Gemini API key in Google Cloud Secret Manager. Make sure you are logged into Firebase (`firebase login`) and running inside the project folder:

```bash
firebase functions:secrets:set GEMINI_API_KEY
```
*(When prompted, paste your Gemini API key).*

### 4. Deploy the Backend
Navigate to the `functions` directory, install dependencies, and deploy the function:
```bash
cd functions
npm install
firebase deploy --only functions
```

### 5. Run the Flutter App
Run the app in your local emulator or physical device to test the AI integration:
```bash
flutter run
```
Select a few topics (e.g., *Widgets*, *State*), and hit the **Sparkles** button to get your personalized Flutter pro-tip!

# NLP Interviews Evaluation - Firebase Functions

This project contains Firebase Cloud Functions for NLP-based evaluation of interview answers using Google Gemini.

## Setup Instructions

1. Ensure you have the [Firebase CLI](https://firebase.google.com/docs/cli) installed:
   ```bash
   npm install -g firebase-tools
   ```

2. Login to Firebase:
   ```bash
   firebase login
   ```

3. Set your active Firebase project:
   ```bash
   firebase use <your-project-id>
   ```

4. Install dependencies:
   ```bash
   cd nlp
   npm install
   ```

## Secrets Management

This project uses Firebase Secret Manager to secure the Gemini API key. Ensure you have set the secret before deploying.

Store the secret value (`GEMINI_API_KEY`):
```bash
firebase functions:secrets:set GEMINI_API_KEY
```

## Running Locally

To test locally using the Firebase Emulator Suite, you'll need a `.secret.local` file with the GEMINI_API_KEY secret or let the emulator use your active credentials.

```bash
npm run serve
```

## Deployment

Deploy everything inside the `nlp` folder (which maps to the `functions` output):

```bash
npm run deploy
```
Or use the Firebase CLI directly:
```bash
firebase deploy --only functions
```

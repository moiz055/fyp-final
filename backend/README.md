# AI Coach Backend (Cloud Run + Firestore + Gemini)

This backend evaluates interview answers stored in Firestore, writes per-answer and overall scores back to Firestore, and exposes HTTP APIs for your Flutter app.

## Features

- Express HTTP API
- Firebase Admin SDK Firestore access
- Gemini embeddings + cosine similarity
- Gemini rubric scoring (JSON-only prompt)
- Per-answer score updates in `interview_sessions/{sessionId}/answers/{answerId}`
- Overall result updates in `interview_sessions/{sessionId}`

## API

### `GET /health`

Response:

```json
{
  "ok": true
}
```

### `POST /evaluateInterview`

Request:

```json
{
  "sessionId": "abc123"
}
```

Response:

```json
{
  "success": true,
  "sessionId": "abc123",
  "overallRelevance": 78,
  "overallAccuracy": 74,
  "evaluatedAnswersCount": 5
}
```

## Environment variables

Copy `.env.example` to `.env` and fill values:

- `PORT` (default `8080`)
- `GEMINI_API_KEY` (required)
- `GEMINI_MODEL` (default `gemini-2.5-flash`)
- `GEMINI_EMBEDDING_MODEL` (default `gemini-embedding-001`)
- `GOOGLE_CLOUD_PROJECT` (set to `moiz-fyp`)

## Local run

Run from the `backend` folder.

Install dependencies:

```bash
npm install
```

Create `.env` from `.env.example`:

```bash
# macOS / Linux
cp .env.example .env
```

```powershell
# Windows PowerShell
Copy-Item .env.example .env
```

Edit `.env` with real values, then start:

```bash
npm run start
```

Health check:

```bash
curl http://localhost:8080/health
```

Evaluate interview:

```bash
curl -X POST http://localhost:8080/evaluateInterview \
  -H "Content-Type: application/json" \
  -d '{"sessionId":"YOUR_SESSION_ID"}'
```

## Cloud Run deployment (source deploy)

Run from the `backend` folder.

```bash
gcloud config set project moiz-fyp
gcloud run deploy ai-coach-backend \
  --source . \
  --region us-central1 \
  --allow-unauthenticated \
  --set-env-vars GOOGLE_CLOUD_PROJECT=moiz-fyp,GEMINI_API_KEY=YOUR_GEMINI_API_KEY,GEMINI_MODEL=gemini-2.5-flash,GEMINI_EMBEDDING_MODEL=gemini-embedding-001
```

`GOOGLE_CLOUD_PROJECT=moiz-fyp` is included in the command above.

Cloud Run will use the runtime service account for Firebase Admin access. Grant Firestore permissions to that service account.

## Flutter integration notes

After interview completion in Flutter:

1. Call `POST /evaluateInterview` with:

```json
{
  "sessionId": "<session document id>"
}
```

2. Read response fields:

- `overallAccuracy`
- `overallRelevance`

3. Bind those values to your Result screen bars.

Optional realtime flow:

- Flutter can listen to `interview_sessions/{sessionId}` and wait until `resultReady == true`.

## Scoring details

Per answer fields written back:

- `relevanceScore`
- `accuracyScore`
- `cosineSimilarity` (0 to 1 transformed cosine)
- `embeddingScore` (0 to 100)
- `shortFeedback`
- `evaluationStatus`
- `evaluatedAt`

Overall session fields written back:

- `overallRelevance`
- `overallAccuracy`
- `resultReady`
- `evaluatedAnswersCount`
- `resultUpdatedAt`

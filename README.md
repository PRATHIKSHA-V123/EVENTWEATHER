# EventWeather

**AI-Powered Smart Event Management and Weather Intelligence Platform**

A full-stack commercial-grade web application built with **React + Vite** (frontend), **FastAPI + SQLAlchemy** (backend), **SQLite** (local database structured for Amazon DynamoDB migration), **Open-Meteo** live weather API, and honest, pluggable **AWS integration adapters** (Cognito, S3, DynamoDB, Bedrock, Transcribe, SNS, EventBridge).

EventWeather runs **100% locally without requiring any AWS credentials or paid cloud services**.

---

## Key Features

- **Role-Based Authentication & Security**: Separate Organizer and Attendee registration/login with bcrypt password hashing (PBKDF2-SHA256 fallback), signed JWTs, duplicate account prevention, and strict backend-enforced authorization (organizers cannot access another organizer's events; attendees only see events they joined).
- **10-Section Event Creation Wizard**: Basic info + poster upload + Open-Meteo geocoding lookup, event environment (`indoor`, `outdoor`, `partially_indoor_outdoor`), dress code with reference images, categorized Things to Bring checklist, attractions & stalls, games & competitions, chronological schedule with conflict detection, food & refreshments (dietary/allergens), safety rules, and facilities/emergency info.
- **Joining Codes & Invitations**: Unique database-persisted joining codes (e.g., `EVENT2026X25`) with copy, regenerate, and deactivate controls. Mobile-number invitations with in-app accept/reject and honest SMS status (`not_configured` unless AWS SNS is enabled).
- **Attendee Portal**: Joined events dashboard, code-based joining, invitations inbox, full published event view (A–J sections), interactive saved Things to Bring checklist, live updates feed, and weather view.
- **Activity-Level Weather Intelligence**: Integrates the live **Open-Meteo** API (`api.open-meteo.com`) to evaluate every individual activity, stall, game, and food counter separately against hourly forecast windows. Indoor activities are never falsely flagged as exposed. Out-of-range dates honestly report forecast unavailability.
- **Recommendation Approval & Audit Trail**: Organizers can Accept, Modify, Reject, or Review Later. Confirming a modification updates the real database record, preserves original + modified snapshots, posts an Event Update, and notifies all joined attendees in-app.
- **Multimodal AI Assistant**: Supports Text, Voice (MediaRecorder + browser Web Speech API / audio upload), and Image inputs. Uses Amazon Bedrock (text & vision) and Amazon Transcribe when configured; otherwise runs transparent local rule-based extraction without inventing missing details. Every extraction enters a Review Screen highlighting uncertainties, contradictions, and clarification questions before anything is published.
- **In-App Notifications**: Normal / Important / Urgent categories with unread badge, filtering, mark read/all read, and explicit delivery channel status.

---

## Project Structure

```
EVENTWEATHER/
├── backend/
│   ├── app/
│   │   ├── api/            # auth, events, event_details, ai, weather, updates, serializers
│   │   ├── core/           # config, security (bcrypt/JWT/Cognito hook), deps (RBAC)
│   │   ├── database/       # session, SQLiteRepository + DynamoDB blueprint
│   │   ├── models/         # 19 SQLAlchemy ORM tables
│   │   ├── schemas/        # Pydantic v2 validation schemas
│   │   └── services/       # weather (Open-Meteo), ai_service (Bedrock/local), transcription, storage (Local/S3), notifications (In-app/SNS), event_codes
│   ├── tests/
│   │   └── test_api.py     # End-to-end API, RBAC, AI, weather & notification test suite
│   ├── uploads/            # Local uploaded images & audio (excluded in production S3 mode)
│   ├── main.py             # FastAPI entrypoint
│   └── requirements.txt
├── frontend/
│   ├── public/favicon.svg
│   ├── src/
│   │   ├── components/     # Icons, UI primitives, LocationPicker, WeatherChart (SVG)
│   │   ├── context/        # AuthContext, ToastContext
│   │   ├── layouts/        # Responsive AppShell (sidebar + mobile drawer + topbar)
│   │   ├── pages/
│   │   │   ├── AuthPage.jsx
│   │   │   ├── organizer/  # Dashboard, CreateEditEvent, MyEvents, EventWorkspace, AttendeeManagement, WeatherIntelligence, AIAssistant
│   │   │   ├── attendee/   # AttendeeDashboard, JoinEvent, Invitations, AttendeeEventView
│   │   │   └── shared/     # NotificationsPage, ProfilePage, SettingsPage
│   │   ├── services/api.js
│   │   ├── styles/         # tokens.css, global.css
│   │   ├── App.jsx
│   │   └── main.jsx
│   ├── index.html
│   ├── package.json
│   └── vite.config.js
├── .env.example
├── start-backend.bat
├── start-frontend.bat
└── README.md
```

---

## Local Setup & Exact Run Commands (VS Code / PowerShell)

### Prerequisites
- **Python 3.10+** (verified on Python 3.12)
- **Node.js 18+ LTS & npm** (install from https://nodejs.org or via `winget install OpenJS.NodeJS.LTS`)

### 1. Configure Environment (optional for local mode)
```powershell
Copy-Item .env.example backend\.env
```
No AWS keys are required to run locally.

### 2. Install & Start Backend (Terminal 1)
```powershell
cd backend
python -m pip install -r requirements.txt
python -m uvicorn main:app --reload --host 127.0.0.1 --port 8000
```
- API Base URL: `http://127.0.0.1:8000`
- Interactive Swagger Docs: `http://127.0.0.1:8000/docs`
- Health Check: `http://127.0.0.1:8000/api/health`

### 3. Install & Start Frontend (Terminal 2)
```powershell
cd frontend
npm install
npm run dev
```
- App URL: `http://localhost:5173`
- Vite automatically proxies `/api` and `/uploads` to `http://127.0.0.1:8000`.

### 4. Run Backend Automated Tests
```powershell
cd backend
python -m pytest tests/test_api.py -v
```

---

## First-Time Login & Registration Guide

EventWeather uses **real database authentication** (there are no fake or hardcoded default logins). When you open `http://localhost:5173` for the first time, the database is empty until you register an account.

### Step 1: Create an Organizer Account
1. On the login screen, keep **Organizer** selected.
2. Click the **Register (Organizer)** tab.
3. Fill in your details:
   - **Full Name**: your name (at least 2 characters)
   - **Email Address**: any valid email (e.g., `organizer@example.com`)
   - **Mobile Number**: at least 7 digits (e.g., `+91 9876543210`)
   - **Password & Confirm Password**: at least 8 characters with **both letters and numbers** (e.g., `EventPass123`)
4. Click **Create Organizer Account**. You will be signed in directly to the Organizer Dashboard.

### Step 2: Create an Attendee Account (to test joining & notifications)
1. Click **Logout** (bottom-left of the sidebar), or open an incognito/second browser window at `http://localhost:5173`.
2. Select **Attendee** and click **Register (Attendee)**.
3. Use a **different email address** (duplicate emails are blocked) and your mobile number/password.
4. Once registered, go to **Join Event** and enter the event's joining code (e.g., `EVENT2026XXXX`) from the Organizer Dashboard, or accept an invitation sent to that mobile number.

### Returning Users
- Choose the **same role** (Organizer or Attendee) you registered with, stay on the **Login** tab, and enter your email and password.

### Quick Troubleshooting
- **Login fails with "This email is registered as an organizer/attendee"**: Switch the role toggle at the top of the card to match the role you registered with.
- **Password rejected**: Make sure it is at least 8 characters and contains at least one letter and one number.
- **Cannot connect / network error**: Confirm the backend is running on `http://127.0.0.1:8000` (check `http://127.0.0.1:8000/api/health`).

---

## Core REST API Endpoints

| Area | Method & Path | Access |
|---|---|---|
| Auth | `POST /api/auth/register`, `POST /api/auth/login`, `POST /api/auth/logout`, `GET /api/auth/me`, `PUT /api/auth/profile`, `POST /api/auth/change-password`, `GET /api/auth/integrations` | Public / Authenticated |
| Dashboards | `GET /api/dashboard/organizer`, `GET /api/dashboard/attendee` | Role-scoped |
| Events | `GET /api/events`, `POST /api/events`, `GET /api/events/{id}`, `PUT /api/events/{id}`, `DELETE /api/events/{id}` | Owner / Joined Attendee |
| Codes & Invites | `POST /api/events/{id}/regenerate-code`, `POST /api/events/{id}/toggle-code`, `POST /api/events/join`, `POST /api/events/{id}/invite`, `GET /api/events/{id}/members`, `GET /api/invitations`, `POST /api/invitations/{id}/respond` | Role-scoped |
| Event Sections | `POST/PUT/DELETE /api/events/{id}/schedules`, `/attractions`, `/games`, `/food`, `/bring-items`, `/rules`; `PUT /dress-code`, `/facilities`, `/bring-items/{item_id}/progress` | Owner / Attendee |
| AI Multimodal | `GET /api/ai/jobs`, `POST /api/ai/process-text`, `POST /api/ai/process-audio`, `POST /api/ai/process-image`, `POST /api/ai/jobs/{job_id}/apply` | Organizer |
| Weather & Recs | `GET /api/weather/geocode?q=...`, `GET /api/events/{id}/weather?refresh=true`, `GET /api/events/{id}/recommendations`, `POST /api/recommendations/{id}/approve|modify|reject|review-later` | Authorized / Organizer |
| Updates & Alerts | `GET/POST /api/events/{id}/updates`, `GET /api/notifications`, `POST /api/notifications/{id}/read`, `POST /api/notifications/read-all`, `POST /api/uploads` | Authorized |

---

## Enabling AWS Integrations (Production Migration)

All AWS integrations are cleanly isolated behind environment flags in `.env` and never execute or claim success until explicitly configured:

1. **Uncomment `boto3`** in `backend/requirements.txt` and run `pip install -r requirements.txt`.
2. **Amazon Cognito (`AUTH_PROVIDER=cognito`)**: Set `COGNITO_REGION`, `COGNITO_USER_POOL_ID`, `COGNITO_APP_CLIENT_ID`, and wire JWKS verification inside `backend/app/core/security.py` (`_verify_cognito_token`).
3. **Amazon S3 (`STORAGE_PROVIDER=s3`)**: Set `S3_BUCKET_NAME`, `S3_REGION`, `S3_PREFIX`, and AWS credentials. `StorageService` automatically routes uploads to S3.
4. **Amazon DynamoDB (`DATABASE_PROVIDER=dynamodb`)**: Table & GSI key design is documented in `backend/app/database/repository.py`. Implement the boto3 calls inside `DynamoDBRepositoryBlueprint` to migrate away from SQLite.
5. **Amazon Bedrock (`ENABLE_BEDROCK=true`)**: Set `BEDROCK_MODEL_ID`, `BEDROCK_VISION_MODEL_ID`, `AWS_REGION`, and credentials with `bedrock:InvokeModel` permission. Powers live text + image extraction.
6. **Amazon Transcribe (`ENABLE_TRANSCRIBE=true`)**: Requires S3 storage enabled and `transcribe:StartTranscriptionJob` / `GetTranscriptionJob` permissions.
7. **Amazon SNS (`ENABLE_SNS=true`)**: Set `SNS_REGION`, `SNS_SENDER_ID`, and optional `SNS_PUSH_PLATFORM_ARN`. Sends real transactional SMS for urgent updates and invitations when attendees opt in.
8. **Amazon EventBridge + AWS Lambda + API Gateway**: Schedule periodic invocations calling `fetch_event_weather` on upcoming events.
9. **AWS Amplify**: Connect `frontend/` with build command `npm run build`, output directory `dist`, and `VITE_API_BASE_URL` pointing to API Gateway.

---

## Security & Honesty Guarantees
- Passwords are never stored in plaintext.
- No hardcoded API keys or AWS secrets anywhere in code.
- Organizers cannot view, edit, or delete another organizer's events (enforced server-side in `app/core/deps.py`).
- Attendees cannot view events they have not joined or been invited/accepted into.
- SVG files are excluded from image uploads to prevent stored XSS.
- Unconfigured AWS services (Bedrock, Transcribe, SNS) and out-of-range weather dates are **always** surfaced honestly — never faked.

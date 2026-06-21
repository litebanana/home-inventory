# 🏠 HomeInventory — Smart Home Asset & Warranty Manager

> Know what you own, where it is, and when it needs attention.

---

## 📁 Project Structure

```
home_inventory/
├── backend/          # Node.js + TypeScript REST API
├── frontend/         # Flutter mobile app
├── ai_service/       # Python FastAPI — OCR + AI features
└── docs/             # Architecture diagrams & API docs
```

---

## 🛠 Tech Stack

| Layer      | Technology                          |
|------------|-------------------------------------|
| Mobile     | Flutter (Dart)                      |
| Backend    | Node.js + TypeScript + Express      |
| Database   | MongoDB (Mongoose)                  |
| Storage    | Cloudinary (images/docs)            |
| Auth       | JWT (JSON Web Tokens)               |
| AI Service | Python + FastAPI                    |
| OCR        | Tesseract + EasyOCR                 |
| ML         | Scikit-learn                        |
| AI APIs    | OpenAI / Google Gemini              |

---

## ⚡ Quick Start (Step-by-Step)

### Prerequisites

Make sure you have installed:
- [Node.js 18+](https://nodejs.org)
- [Python 3.10+](https://python.org)
- [Flutter SDK 3.10+](https://flutter.dev/docs/get-started/install)
- [MongoDB](https://www.mongodb.com/try/download/community) (local) or a [MongoDB Atlas](https://cloud.mongodb.com) account
- [Cloudinary](https://cloudinary.com) account (free tier works)
- [OpenAI API key](https://platform.openai.com) or [Gemini API key](https://aistudio.google.com)

---

### Step 1 — Clone & Navigate

```bash
git clone <your-repo-url>
cd home_inventory
```

---

### Step 2 — Backend Setup (Node.js + TypeScript)

```bash
cd backend
npm install
```

Create your `.env` file:

```bash
cp .env.example .env
```

Edit `backend/.env` and fill in:

```env
PORT=5000
MONGO_URI=mongodb://localhost:27017/home_inventory
JWT_SECRET=your_super_secret_key_here
JWT_EXPIRES_IN=7d
CLOUDINARY_CLOUD_NAME=your_cloud_name
CLOUDINARY_API_KEY=your_api_key
CLOUDINARY_API_SECRET=your_api_secret
AI_SERVICE_URL=http://localhost:8000
```

Start the backend:

```bash
# Development (with hot-reload)
npm run dev

# Production build
npm run build
npm start
```

Backend will run on: `http://localhost:5000`

---

### Step 3 — AI Service Setup (Python + FastAPI)

```bash
cd ../ai_service
python -m venv venv
```

Activate the virtual environment:

```bash
# macOS / Linux
source venv/bin/activate

# Windows
venv\Scripts\activate
```

Install dependencies:

```bash
pip install -r requirements.txt
```

Install Tesseract OCR engine (system-level):

```bash
# macOS
brew install tesseract

# Ubuntu / Debian
sudo apt-get install tesseract-ocr

# Windows — download installer from:
# https://github.com/UB-Mannheim/tesseract/wiki
```

Create your `.env` file:

```bash
cp .env.example .env
```

Edit `ai_service/.env`:

```env
OPENAI_API_KEY=your_openai_key_here
GEMINI_API_KEY=your_gemini_key_here
```

Start the AI service:

```bash
uvicorn main:app --reload --port 8000
```

AI Service will run on: `http://localhost:8000`
API Docs (auto-generated): `http://localhost:8000/docs`

---

### Step 4 — Flutter App Setup

```bash
cd ../frontend
flutter pub get
```

Edit `frontend/lib/utils/constants.dart`:

```dart
// Change this to your backend URL
const String kBaseUrl = 'http://localhost:5000/api';
const String kAiServiceUrl = 'http://localhost:8000';
```

> **For physical device testing**: Replace `localhost` with your computer's local IP address (e.g., `192.168.1.100`).

Run the app:

```bash
# Check connected devices
flutter devices

# Run on a specific device
flutter run

# Run on Chrome (web)
flutter run -d chrome
```

---

### Step 5 — Run Everything Together

Open **3 terminal windows**:

**Terminal 1 — MongoDB** (if running locally):
```bash
mongod
```

**Terminal 2 — Backend**:
```bash
cd backend && npm run dev
```

**Terminal 3 — AI Service**:
```bash
cd ai_service && source venv/bin/activate && uvicorn main:app --reload --port 8000
```

**Terminal 4 — Flutter**:
```bash
cd frontend && flutter run
```

---

## 🔑 API Overview

| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/api/auth/register` | Register new user |
| POST | `/api/auth/login` | Login, get JWT token |
| GET | `/api/items` | Get all items |
| POST | `/api/items` | Add new item |
| PUT | `/api/items/:id` | Update item |
| DELETE | `/api/items/:id` | Delete item |
| GET | `/api/warranties` | Get all warranties |
| GET | `/api/analytics` | Get dashboard analytics |
| POST | `/api/upload` | Upload file to Cloudinary |
| POST | `/api/ai/scan-receipt` | AI receipt scanning |
| POST | `/api/ai/categorize` | AI item categorization |

---

## 🤖 AI Features

### Receipt Scanning
- Upload a receipt photo → OCR extracts store name, date, items, price
- Gemini/OpenAI cleans and structures the extracted data
- Auto-creates item records with suggested categories

### Smart Categorization
- Upload item photo → AI identifies the category
- Uses Gemini Vision API for image understanding

### Warranty Assistant
- Natural language queries: *"When does my laptop warranty expire?"*
- Powered by OpenAI GPT with your inventory as context

---

## 📱 App Screens

1. **Splash / Onboarding** — Beautiful animated intro
2. **Auth** — Register / Login
3. **Dashboard** — Overview widgets, stats, quick actions
4. **Items List** — Browse all items with search & filters
5. **Add / Edit Item** — Full form with photo upload
6. **Receipt Scanner** — Camera + AI extraction
7. **Warranty Tracker** — Expiry timeline view
8. **Room View** — Floor → Room → Item hierarchy
9. **Analytics** — Charts for spending & asset value
10. **Document Vault** — Secure file storage
11. **Settings** — Profile, notifications, backup

---

## 🎨 Design System

The app uses a warm, modern "homey" design language:
- **Primary**: Warm terracotta `#C4714F`
- **Secondary**: Sage green `#7A9E7E`
- **Background**: Cream `#FAF7F2`
- **Surface**: Warm white `#FFFCF8`
- **Text**: Deep charcoal `#2C2417`
- **Font**: Playfair Display (headings) + DM Sans (body)

---

## 🚀 Deployment

### Backend (Railway / Render)
```bash
cd backend
npm run build
# Deploy /dist folder
```

### AI Service (Railway / Fly.io)
```bash
cd ai_service
# Dockerfile included for containerized deployment
```

### Flutter (Google Play / App Store)
```bash
flutter build apk --release        # Android
flutter build ios --release        # iOS
flutter build web                  # Web
```

---

## 🔒 Security Notes

- JWT tokens expire in 7 days (configurable)
- Passwords hashed with bcrypt (12 rounds)
- All routes protected with `authenticateToken` middleware
- File uploads validated for type and size
- MongoDB injection protection via Mongoose

---

## 📄 License

MIT License — feel free to use, modify, and distribute.

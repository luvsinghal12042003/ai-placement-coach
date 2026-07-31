# 🎯 AI Placement Coach — n8n Workflow

> A production-ready, end-to-end AI workflow that transforms a Job Description + Resume into a complete placement intelligence package — delivered directly via Telegram.

---

## ✨ What It Does

Send your **Resume** and **Job Description** to a Telegram bot, and within 2-3 minutes receive:

| Output | Details |
|--------|---------|
| 📊 ATS Score | Keyword match percentage vs JD |
| 🧠 JD Analysis | Simplified JD, hidden expectations, skills, keywords |
| 🏭 Company Research | SWOT, culture, leadership, competitors, news |
| 📄 Resume Analysis | Gaps, rewrites, STAR stories |
| 🎙️ Interview Prep | 80+ questions with model answers |
| 📅 Study Plan | 3/7/14/30 day plans with priority matrix |
| ✉️ Cover Letter | Personalized, ATS-optimized |
| 💼 LinkedIn Messages | Recruiter outreach + follow-up sequence |
| 📦 Downloads | JSON + Markdown report files |

---

## 🏗️ Architecture

```
Telegram Bot Trigger
       │
       ├── 🔑 Session Manager (unique session ID)
       │
       ├── 💾 Save to Supabase
       │
       ├── 📤 Acknowledge Upload
       │
       ├── 📎 File Detection
       │      ├── ⬇️ Download from Telegram
       │      └── 📄 Text passthrough
       │
       ├── STEP 1: 🔍 Document Type Detector (Resume / JD / Unknown)
       │
       ├── STEP 2: 📄 Text Extractor
       │      ├── 👁️ OCR (OpenAI Vision) — for images
       │      └── 📑 PDF/DOCX Extraction — for documents
       │
       ├── STEP 3: 🧠 JD Analyzer (GPT-4o)
       │
       ├── STEP 4: 🏭 Company Researcher (Tavily × 4 + GPT-4o) ──┐ PARALLEL
       │                                                            │
       ├── STEP 5: 📊 Resume vs JD Comparator (GPT-4o) ──────────┘
       │
       ├── STEP 6: 🎯 Interview Prep Generator (GPT-4o)  ──┐
       │                                                      │
       ├── STEP 7: 📚 Resources Recommender (GPT-4o) ───────┤ PARALLEL
       │                                                      │
       ├── STEP 8: 📅 Study Planner (GPT-4o) ───────────────┘
       │
       ├── STEP 9:  ✉️ Cover Letter Generator (GPT-4o)  ──┐ PARALLEL
       ├── STEP 10: 💼 LinkedIn Messages (GPT-4o) ─────────┘
       │
       ├── STEP 11: 📋 Final Report Assembler
       │
       ├── 📝 Markdown Generator
       ├── 📱 Telegram Message Formatter (6 messages)
       │
       └── 📤 Send to Telegram (6 messages + JSON file)
```

---

## 🚀 Quick Setup

### Prerequisites

| Requirement | Details |
|-------------|---------|
| n8n | v1.40+ (self-hosted or cloud) |
| OpenAI API | GPT-4o access required |
| Telegram Bot | Created via @BotFather |
| Supabase | Free tier sufficient |
| Tavily API | tavily.com — free tier available |

---

### Step 1: Supabase Setup

1. Go to [supabase.com](https://supabase.com) and create a new project
2. Open **SQL Editor**
3. Copy and paste the contents of `supabase_schema.sql`
4. Click **Run**

You'll get 13 tables created with RLS policies and useful views.

**Get your connection string:**
- Go to Settings → Database
- Copy the **Connection string** (URI format)
- It looks like: `postgresql://postgres.[ref]:[password]@aws-0-ap-south-1.pooler.supabase.com:6543/postgres`

---

### Step 2: Create Telegram Bot

```bash
# 1. Open Telegram and search for @BotFather
# 2. Send: /newbot
# 3. Follow prompts to name your bot
# 4. Save the token: 1234567890:ABCdefGhijKlMnOpQrStUvWxYz
```

---

### Step 3: Get API Keys

**OpenAI:**
- Go to [platform.openai.com/api-keys](https://platform.openai.com/api-keys)
- Create a new secret key
- Ensure you have GPT-4o access

**Tavily:**
- Go to [tavily.com](https://tavily.com)
- Sign up for a free account
- Copy your API key from the dashboard

---

### Step 4: Import Workflow into n8n

1. Open your n8n instance
2. Go to **Settings → Import Workflow** (or use the + button)
3. Select `ai_placement_coach.workflow.json`
4. Click **Import**

---

### Step 5: Configure Credentials

In n8n, create these three credentials:

#### Telegram Bot API
- **Type:** Telegram API
- **Name:** `Telegram Bot API`
- **Access Token:** `<your_bot_token>`

#### OpenAI API
- **Type:** OpenAI API
- **Name:** `OpenAI API`
- **API Key:** `<your_openai_key>`

#### Supabase PostgreSQL
- **Type:** PostgreSQL
- **Name:** `Supabase PostgreSQL`
- **Host:** `aws-0-ap-south-1.pooler.supabase.com`
- **Database:** `postgres`
- **User:** `postgres.[your-ref]`
- **Password:** `<your-db-password>`
- **Port:** `6543`
- **SSL:** Enable

---

### Step 6: Set Environment Variables

In n8n, go to **Settings → Variables** and add:

```
TAVILY_API_KEY = tvly-xxxxxxxxxxxxxxxxxxxx
```

---

### Step 7: Update Credential IDs in Workflow

After creating credentials, update the workflow nodes:
1. Click each Telegram node → select `Telegram Bot API`
2. Click each OpenAI node → select `OpenAI API`
3. Click each Postgres node → select `Supabase PostgreSQL`

(Or search for `TELEGRAM_CRED_ID`, `OPENAI_CRED_ID`, `SUPABASE_CRED_ID` in the JSON and replace before importing)

---

### Step 8: Activate & Set Webhook

1. Toggle the workflow to **Active** in n8n
2. Set your Telegram webhook:

```bash
curl "https://api.telegram.org/bot<YOUR_TOKEN>/setWebhook?url=https://your-n8n.com/webhook/ai-placement-coach-webhook"
```

---

## 📱 How to Use the Bot

Once activated, send messages to your Telegram bot:

### Upload a Job Description
```
Send: Any PDF/DOCX/TXT file containing a JD
OR
Send: Paste JD text directly (200+ characters auto-detected)
```

### Upload Your Resume
```
Send: Resume PDF/DOCX/image
Caption (optional): "This is my resume"
```

### Specify Company Name
```
Caption or text: "company: Google"
```

### Example Full Flow
```
1. Send JD PDF → Bot analyzes and researches company
2. Send Resume PDF → Bot compares and generates full report
3. Receive 6 Telegram messages + JSON/MD files
```

---

## 📁 File Structure

```
ai-placement-coach/
├── ai_placement_coach.workflow.json    ← Import this into n8n
├── supabase_schema.sql                 ← Run in Supabase SQL Editor
├── README.md                           ← This file
└── prompts/
    ├── jd_analyzer.md                  ← Configurable JD analysis prompt
    ├── resume_comparator.md            ← Configurable resume comparison prompt
    ├── interview_prep.md               ← Configurable interview prep prompt
    ├── study_planner.md                ← Configurable study planner prompt
    ├── cover_letter.md                 ← Configurable cover letter prompt
    ├── linkedin_message.md             ← Configurable LinkedIn messages prompt
    ├── company_researcher.md           ← Configurable company research prompt
    └── resources_recommender.md        ← Configurable resources recommender prompt
```

---

## 🧩 Node Directory

| Node ID | Node Name | Purpose |
|---------|-----------|---------|
| 01 | 📱 Telegram Bot Trigger | Entry point |
| 02 | 🔑 Session Manager | Unique session ID generation |
| 03 | 💾 Save Session | Persist to Supabase |
| 04 | 📤 Send Acknowledgement | Instant user feedback |
| 05 | 📎 Has File? | Route file vs text |
| 06 | ⬇️ Download File | Telegram file download |
| 07 | 🔍 STEP 1: Detect Type | Resume vs JD classification |
| 08 | 📄 STEP 2: Router | Text extraction routing |
| 09 | 🖼️ Needs OCR? | Image vs document split |
| 10 | 👁️ OCR Vision | GPT-4o image OCR |
| 11 | 📑 Extract PDF/DOCX | Native n8n extraction |
| 12 | 🔗 Consolidate Text | Merge extraction outputs |
| 13 | 💾 Save Document | Store extracted text |
| 14 | 📋 Is JD? | Route JD vs unknown |
| 15 | 🧠 STEP 3: JD Analyzer | Full JD analysis via GPT-4o |
| 16 | ⚙️ Parse JD | JSON parsing + prep |
| 17 | 💾 Save JD Analysis | Persist to Supabase |
| 18-21 | 🌐📰⚔️🏢 Tavily Searches | 4 parallel web searches |
| 22 | 🔗 Consolidate Search | Merge Tavily results |
| 23 | 🏭 STEP 4: Company Researcher | GPT-4o company synthesis |
| 24 | ⚙️ Parse Company | JSON parsing |
| 25 | 💾 Save Company Research | Persist to Supabase |
| 26 | 📊 STEP 5: Resume Comparator | ATS + match analysis |
| 27 | ⚙️ Parse Resume Analysis | JSON parsing |
| 28 | 💾 Save Resume Analysis | Persist to Supabase |
| 29 | 🔀 Merge Branches | Unify parallel outputs |
| 30 | 🎯 STEP 6: Interview Prep | 80+ Q&A generation |
| 31 | 📚 STEP 7: Resources | Learning resources |
| 32 | 📅 STEP 8: Study Planner | Multi-timeline plans |
| 33 | 🔀 Merge 6-7-8 | Unify parallel outputs |
| 34 | ✉️ STEP 9: Cover Letter | Personalized cover letter |
| 35 | 💼 STEP 10: LinkedIn | Outreach messages |
| 36 | 📋 STEP 11: Assembler | Final report assembly |
| 37 | 📝 Markdown Generator | MD report generation |
| 38 | 💾 Save Report | Persist final report |
| 39 | 📱 Format Telegram | Split into 6 messages |
| 40-45 | 📤 Send Msgs 1-6 | Deliver to Telegram |
| 46 | 📤 Send JSON File | File attachment |
| 47 | ✅ Complete Session | Update session status |
| 48 | ⚠️ Error Handler | Global error catch |
| 49 | 💾 Log Error | Error persistence |
| 50 | 📤 Error Notification | User error message |
| 51 | ❓ Unknown Handler | Unknown type guidance |
| 52 | 📤 Unknown Message | User guidance |

---

## 🔧 Customization

### Changing the LLM
Replace `gpt-4o` with any OpenAI-compatible model in node parameters:
- `gpt-4o-mini` — Faster, cheaper, slightly less quality
- `gpt-4-turbo` — Alternative GPT-4 variant
- Any OpenAI-compatible endpoint (Groq, Together, etc.)

### Modifying Prompts
Edit files in the `prompts/` folder. The system prompts are embedded in the workflow nodes — update the `content` field of the `system` message in each OpenAI node.

### Adding More Search Queries
Duplicate any of the 4 Tavily search nodes and add new search queries for:
- LinkedIn company page
- Glassdoor reviews
- Patent filings
- Job postings on LinkedIn

### Retry Configuration
Add retry logic by:
1. Right-clicking any HTTP/OpenAI node
2. Selecting "Settings"
3. Setting "Retry on fail" to 3 attempts with 5000ms delay

---

## 💾 Database Schema Summary

| Table | Purpose |
|-------|---------|
| `sessions` | User session lifecycle |
| `documents` | Raw + extracted document text |
| `jd_analyses` | JD analysis results |
| `company_research` | Company intelligence |
| `resume_analyses` | Resume vs JD comparison |
| `interview_preps` | Q&A preparation packs |
| `study_plans` | Multi-timeline study plans |
| `resources` | Learning resource recommendations |
| `cover_letters` | Generated cover letters |
| `linkedin_messages` | Outreach message sets |
| `final_reports` | Complete assembled reports |
| `audit_logs` | Step-by-step execution audit |
| `error_logs` | Error tracking and resolution |

**Views:**
- `session_dashboard` — Overview of all sessions with scores
- `token_usage_summary` — API usage per session

---

## 💰 Estimated API Costs (per run)

| Service | Usage | Estimated Cost |
|---------|-------|----------------|
| OpenAI GPT-4o | ~30,000 tokens total | ~$0.45 |
| Tavily Search | 4 searches | ~$0.04 |
| **Total per run** | | **~$0.50** |

*Costs vary based on document length and model selection.*

---

## 🛡️ Production Checklist

- [ ] Supabase RLS policies verified
- [ ] n8n execution timeout set to 600s
- [ ] Error workflow configured
- [ ] Telegram webhook verified with `getWebhookInfo`
- [ ] OpenAI rate limits understood (TPM/RPM)
- [ ] Tavily rate limits checked
- [ ] Session expiry set (24h default)
- [ ] n8n execution log retention configured
- [ ] Backup Supabase database enabled
- [ ] Bot tested with each file type (PDF, DOCX, TXT, image)

---

## 🐛 Troubleshooting

**Bot not responding?**
- Check webhook: `https://api.telegram.org/bot<TOKEN>/getWebhookInfo`
- Verify n8n is publicly accessible
- Check n8n execution logs

**OpenAI errors?**
- Verify API key and billing
- Check token limits (GPT-4o: 128k context)
- Enable retry on fail in node settings

**Supabase connection failed?**
- Use the pooler connection string (port 6543)
- Verify SSL is enabled
- Check IP allowlist in Supabase settings

**OCR quality poor?**
- Ensure image resolution is >300 DPI
- Use PNG format for best results
- GPT-4o Vision works best with clear, high-contrast documents

---

## 📄 License

MIT — Free to use, modify, and distribute.

---

*Built with ❤️ using n8n, OpenAI GPT-4o, Tavily, and Supabase*

# n8n Operations Hub

A self-hosted automation platform built with **n8n**, **PostgreSQL**, **Qdrant** and **Google Gemini**. It takes in leads and support requests through a secured webhook, processes invoices from a PDF upload form, and puts a human approval step in front of every AI-generated customer reply.

All company names, customers, invoices and policies in this project are **fictional** (the demo company is "Acme Cloud").

![Intake Router workflow](docs/screenshots/intake-router.png)
*The Intake Router: a secured webhook, validation, deduplication and routing to the lead and support workflows.*

## What it does

| Input | What happens |
|---|---|
| Lead (webhook) | Validated, deduplicated, scored, enriched with domain age from a public API, stored in Postgres |
| Support request (webhook) | AI classifies it, an AI agent drafts a reply from a knowledge base (RAG), a person approves, edits or rejects the draft |
| Invoice PDF (upload form) | Text extracted, fields extracted by AI, totals verified with code, small invoices auto-approved, large or invalid ones wait for a person |
| Schedule (08:00 daily) | SQL statistics are summarised by an AI into a short operations report |
| Any failure | Caught by a global error workflow and logged to a database table |

## Architecture

```mermaid
flowchart LR
    W[Webhook<br/>header auth] --> V[Normalize and validate]
    V --> D[Dedupe<br/>SHA-256 key in Postgres]
    D --> S{Route by type}
    S -->|lead| L[02 Lead Pipeline]
    S -->|support| T[03 Support Agent]
    F[Upload form] --> I[05 Invoice Processor]
    L --> DB[(PostgreSQL)]
    T --> DB
    I --> DB
    T <--> Q[(Qdrant<br/>knowledge base)]
    R[06 Daily Report] --> DB
    E[99 Error Handler] --> DB
```

## Workflows

| # | Workflow | Key nodes and ideas |
|---|---|---|
| 01 | **Intake Router** | Webhook with header authentication, Edit Fields, IF with regex validation, Crypto (SHA-256), Postgres with `ON CONFLICT`, Switch, Respond to Webhook, Execute Workflow |
| 02 | **Lead Pipeline** | Sub-workflow, Code node scoring, HTTP Request to RDAP (retry and continue-on-error), branch merging, upsert, hot-lead routing |
| 03 | **Support Agent** | Information Extractor, AI Agent with a Qdrant retrieval tool, escalation rule, Wait node with a form for human approval, audit trail table |
| 04 | **Knowledge Base Loader** | Code node, Default Data Loader, Gemini embeddings, Qdrant Vector Store (insert) |
| 05 | **Invoice Processor** | Form Trigger with file upload, Extract From File (PDF), Information Extractor, validation code, threshold approval, unique constraint on vendor and invoice number |
| 06 | **Daily Report** | Schedule Trigger plus Manual Trigger, SQL aggregation, Basic LLM Chain, stored reports |
| 99 | **Error Handler** | Error Trigger, Postgres logging, set as the error workflow of every other workflow |

## Workflow screenshots

### Lead Pipeline
![Lead Pipeline workflow](docs/screenshots/lead-pipeline.png)
*Scoring, domain-age enrichment through an HTTP API, upsert into Postgres and a hot-lead check. The alert step is a placeholder until notifications are added.*

### Support Agent
![Support Agent workflow](docs/screenshots/support-agent.png)
*AI analysis, an AI agent that searches the Qdrant knowledge base, an escalation label, and a pause for human approval before anything is marked as approved.*

### Invoice Processor
![Invoice Processor workflow](docs/screenshots/invoice-processor.png)
*A PDF upload form, text extraction, AI field extraction, a validation step, and a threshold decision between automatic approval and human approval.*

### Knowledge base in Qdrant
![Qdrant collection acme-kb](docs/screenshots/qdrant-knowledge-base.png)
*The `acme-kb` collection holding the embedded FAQ entries. It survives container restarts because Qdrant runs with its own Docker volume.*

### Error Handler
![Error Handler workflow](docs/screenshots/error-handler.png)
*A global error workflow: any failing workflow triggers it, and it writes the workflow name, failed node and message to the `error_log` table.*

## Tech stack

n8n (self-hosted, Docker), PostgreSQL 16 (n8n database and application data), Qdrant (vector database), Google Gemini (chat and embeddings), Docker Compose.

## Database tables

`intake_requests` (dedupe keys), `leads`, `support_tickets`, `invoices`, `reports`, `error_log`. The layout is in [`db/schema.sql`](db/schema.sql).

## Design decisions

- **Reply first, process later.** The webhook answers `received` before the slow work starts, so senders never wait for AI or database steps.
- **Idempotency in the database.** A SHA-256 key over type, email and message is stored in a table with a `UNIQUE` constraint, so a retried request creates no second lead.
- **The AI never has the last word.** Every customer reply is held for human approval, and AI-extracted invoice numbers are checked with plain code before anything is saved.
- **Rules for risk, humans for exceptions.** Invoices under 1,000 EUR that pass validation are approved automatically. Everything else waits for a person.
- **Failures are never silent.** All workflows point to one error workflow that writes a queryable log.
- **Credentials stay out of the workflows.** Secrets live in n8n credentials and in a git-ignored `.env`. The exported workflow JSON holds only references.

## Setup

**Prerequisites:** Docker Desktop and a free Google AI Studio API key.

1. Copy `.env.example` to `.env` and fill in the values:
   - `POSTGRES_PASSWORD`: any long random string
   - `N8N_ENCRYPTION_KEY`: a random 64-character string, for example from `openssl rand -hex 32`. Back it up, because every saved credential depends on it.
2. Start everything:
   ```
   docker compose up -d
   ```
3. Open http://localhost:5678 and create the owner account.
4. Create the database tables:
   ```
   docker compose cp db/schema.sql postgres:/tmp/schema.sql
   docker compose exec postgres psql -U n8n -d n8n -f /tmp/schema.sql
   ```
5. Import the workflows:
   ```
   docker compose cp workflows n8n:/tmp/workflows
   docker compose exec n8n n8n import:workflow --separate --input=/tmp/workflows
   ```
6. In n8n, create these credentials and assign them to the nodes that use them:

   | Credential | Settings |
   |---|---|
   | Postgres | Host `postgres`, database, user and password from `.env`, port 5432, SSL disabled |
   | Google Gemini (PaLM) API | Your API key |
   | Qdrant | URL `http://qdrant:6333`, no API key |
   | Header Auth | Name `X-API-Key`, value a random key you generate |

7. Run `04 - Knowledge Base Loader` once to fill the knowledge base, then publish the workflows. Set `99 - Error Handler` as the error workflow of the others.

## Try it

Send a lead (PowerShell, replace `YOUR_KEY`):

```powershell
$body = @{ type="lead"; name="Julia Wagner"; email="julia@siemens.com"; message="We would like a demo and a quote for 200 users" } | ConvertTo-Json
Invoke-RestMethod -Method Post -Uri "http://localhost:5678/webhook/intake" -ContentType "application/json" -Headers @{ "X-API-Key" = "YOUR_KEY" } -Body $body
```

Send a support request, then open the review form link (stored in `support_tickets.review_url`) to approve, edit or reject the AI draft:

```powershell
$body = @{ type="support"; name="Nina Hoffmann"; email="nina@example.com"; message="How can I export all my account data?" } | ConvertTo-Json
Invoke-RestMethod -Method Post -Uri "http://localhost:5678/webhook/intake" -ContentType "application/json" -Headers @{ "X-API-Key" = "YOUR_KEY" } -Body $body
```

Upload an invoice through the form of workflow 05 (sample files are in [`samples/`](samples/)): the small one is approved automatically, the large one waits for approval.

Back up the database with `.\backup.ps1`.

<!-- Optional screenshots to add later: the support approval form, the invoice approval form, the daily report, the error_log table -->


## Limitations and next steps

Being honest about what this project does not do yet:

- **No outgoing email.** Approved replies are stored but not sent. A Gmail or SMTP step is the planned next piece.
- **No push notifications.** Review links are read from the database or the n8n Executions tab. Telegram or Slack alerts for errors and pending approvals are planned.
- **Single n8n process over plain HTTP.** Queue mode with Redis workers and an HTTPS reverse proxy are not set up.
- **Shared-secret authentication.** The intake webhook uses a header token. HMAC signature verification would be stronger.
- **Invoice rules are simplified.** The validation assumes 19% VAT, and only text-based PDFs are supported (no OCR for scans). Invoices cannot be submitted through the webhook.
- **Free-tier AI limits.** The Gemini free tier allows about 5 requests per minute, so batch processing needs a Loop and Wait node or a paid key.
- **Basic deduplication.** The same person with a different message counts as a new request.
- **No automated tests.** Behaviour was verified by hand with the test cases described above.

## Project structure

```
docker-compose.yml   n8n, Postgres and Qdrant services
.env.example         environment template (copy to .env)
backup.ps1           PostgreSQL backup script
db/schema.sql        application tables
workflows/           exported n8n workflows (JSON)
samples/             fictional test invoices (PDF)
```

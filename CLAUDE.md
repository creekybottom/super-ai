# CLAUDE.md

## Project Overview

AI Feedback Loop Webapp - A web application implementing a multi-AI feedback loop system. It enables iterative refinement of responses through collaborative input from three AI models (Claude, Gemini, and ChatGPT). Users submit tasks/questions, and the system orchestrates these models to review and improve responses through multiple feedback rounds.

## Tech Stack

- **Backend:** Node.js with Express.js
- **Frontend:** Vanilla HTML/CSS/JavaScript (no frameworks)
- **AI APIs:**
  - Anthropic Claude (`@anthropic-ai/sdk`) - Claude Sonnet 4
  - Google Gemini (`@google/generative-ai`) - Gemini 1.5 Flash
  - OpenAI (`openai`) - GPT-4o

## Directory Structure

```
super-ai/
├── public/           # Frontend static assets
│   ├── index.html    # Main UI with pipeline step components
│   ├── app.js        # Client-side JS (SSE handling, UI logic)
│   └── styles.css    # Dark theme styling with animations
├── server.js         # Express backend and pipeline orchestration
├── package.json      # Dependencies and scripts
├── .env.example      # Environment variables template
└── README.md         # Project documentation
```

## Commands

```bash
npm install     # Install dependencies
npm start       # Run the server (production)
npm run dev     # Run the server (development)
```

The server runs on `http://localhost:3000` by default.

## Environment Variables

Required in `.env` file:
- `ANTHROPIC_API_KEY` - Anthropic API key
- `GOOGLE_AI_API_KEY` - Google AI Studio API key
- `OPENAI_API_KEY` - OpenAI API key
- `PORT` - (optional) Server port, defaults to 3000

## Architecture

### Backend Pipeline (server.js)

The feedback loop follows a 5-step process:
1. **Claude Initial:** Generates first response
2. **Gemini Feedback:** Reviews Claude's response
3. **Claude Revision 1:** Incorporates Gemini feedback selectively
4. **ChatGPT Feedback:** Reviews revised response
5. **Claude Final:** Produces final refined response

Uses Server-Sent Events (SSE) via `/api/process` endpoint for real-time streaming.

### API Endpoints

- `POST /api/process` - Main pipeline endpoint (SSE stream)
- `GET /api/health` - Health check

### Frontend (public/)

- SSE stream processing with manual buffer management
- Step-based UI with collapsible sections
- Visual state indicators (waiting/processing/complete/error)
- `escapeHtml()` function for XSS prevention

## Conventions

- All AI API calls use `max_tokens: 4096`
- Stateless architecture (no data persistence)
- Dark theme with color coding: purple/blue (active), green (complete), red (error)
- Keyboard shortcut: Ctrl+Enter to submit

## Testing

No testing framework is currently configured.

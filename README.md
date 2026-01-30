# AI Feedback Loop Webapp

A web application that implements a multi-AI feedback loop using Claude, Gemini, and ChatGPT to iteratively refine responses.

## How It Works

1. **User submits a task** via the web interface
2. **Claude** processes the task and generates an initial response
3. **Gemini** reviews Claude's response and provides feedback
4. **Claude** revises its response based on Gemini's feedback (selectively incorporating valuable suggestions)
5. **ChatGPT** reviews the revised response and provides additional suggestions
6. **Claude** creates a final polished response based on ChatGPT's feedback
7. **Final response** is returned to the user

Each AI can choose to incorporate or ignore feedback based on its assessment of the value of each suggestion.

## Setup

### 1. Install dependencies

```bash
npm install
```

### 2. Configure API keys

Copy the example environment file and add your API keys:

```bash
cp .env.example .env
```

Edit `.env` with your API keys:
- `ANTHROPIC_API_KEY` - Get from [Anthropic Console](https://console.anthropic.com/)
- `GOOGLE_AI_API_KEY` - Get from [Google AI Studio](https://aistudio.google.com/)
- `OPENAI_API_KEY` - Get from [OpenAI Platform](https://platform.openai.com/)

### 3. Start the server

```bash
npm start
```

The app will be available at `http://localhost:3000`

## Architecture

```
User Input
    │
    ▼
┌─────────────────────┐
│  Claude (Initial)   │
└─────────────────────┘
    │
    ▼
┌─────────────────────┐
│  Gemini (Feedback)  │
└─────────────────────┘
    │
    ▼
┌─────────────────────┐
│ Claude (Revision 1) │
└─────────────────────┘
    │
    ▼
┌─────────────────────┐
│ ChatGPT (Feedback)  │
└─────────────────────┘
    │
    ▼
┌─────────────────────┐
│  Claude (Final)     │
└─────────────────────┘
    │
    ▼
Final Response to User
```

## API Endpoints

- `POST /api/process` - Main endpoint that processes tasks through the AI feedback loop (uses Server-Sent Events for real-time updates)
- `GET /api/health` - Health check endpoint

## Technologies

- **Backend**: Node.js, Express
- **Frontend**: Vanilla HTML/CSS/JavaScript
- **AI APIs**: Anthropic (Claude), Google Generative AI (Gemini), OpenAI (ChatGPT)

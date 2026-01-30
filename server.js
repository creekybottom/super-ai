require('dotenv').config();
const express = require('express');
const cors = require('cors');
const path = require('path');
const Anthropic = require('@anthropic-ai/sdk');
const { GoogleGenerativeAI } = require('@google/generative-ai');
const OpenAI = require('openai');

const app = express();
app.use(cors());
app.use(express.json());
app.use(express.static(path.join(__dirname, 'public')));

// Initialize API clients
const anthropic = new Anthropic({ apiKey: process.env.ANTHROPIC_API_KEY });
const genAI = new GoogleGenerativeAI(process.env.GOOGLE_AI_API_KEY);
const openai = new OpenAI({ apiKey: process.env.OPENAI_API_KEY });

// Claude API call
async function callClaude(systemPrompt, userMessage) {
  const response = await anthropic.messages.create({
    model: 'claude-sonnet-4-20250514',
    max_tokens: 4096,
    system: systemPrompt,
    messages: [{ role: 'user', content: userMessage }]
  });
  return response.content[0].text;
}

// Gemini API call
async function callGemini(prompt) {
  const model = genAI.getGenerativeModel({ model: 'gemini-1.5-flash' });
  const result = await model.generateContent(prompt);
  return result.response.text();
}

// ChatGPT API call
async function callChatGPT(systemPrompt, userMessage) {
  const response = await openai.chat.completions.create({
    model: 'gpt-4o',
    messages: [
      { role: 'system', content: systemPrompt },
      { role: 'user', content: userMessage }
    ],
    max_tokens: 4096
  });
  return response.choices[0].message.content;
}

// Main feedback pipeline endpoint
app.post('/api/process', async (req, res) => {
  const { task } = req.body;

  if (!task) {
    return res.status(400).json({ error: 'Task is required' });
  }

  // Set up SSE for streaming progress updates
  res.setHeader('Content-Type', 'text/event-stream');
  res.setHeader('Cache-Control', 'no-cache');
  res.setHeader('Connection', 'keep-alive');

  const sendUpdate = (step, data) => {
    res.write(`data: ${JSON.stringify({ step, ...data })}\n\n`);
  };

  try {
    // Step 1: Initial Claude response
    sendUpdate('claude_initial', { status: 'processing', message: 'Claude is processing your task...' });

    const claudeInitialResponse = await callClaude(
      'You are a helpful AI assistant. Provide a thorough and well-reasoned response to the user\'s task.',
      task
    );

    sendUpdate('claude_initial', {
      status: 'complete',
      message: 'Claude completed initial response',
      response: claudeInitialResponse
    });

    // Step 2: Gemini feedback
    sendUpdate('gemini_feedback', { status: 'processing', message: 'Gemini is reviewing Claude\'s response...' });

    const geminiPrompt = `You are a critical reviewer. Analyze the following AI response to a user's task and provide specific, constructive feedback on how to improve it.

ORIGINAL USER TASK:
${task}

AI RESPONSE TO REVIEW:
${claudeInitialResponse}

Please provide detailed feedback on:
1. Accuracy and correctness of the response
2. Completeness - are there any missing aspects?
3. Clarity and organization
4. Specific suggestions for improvement

Format your feedback as a numbered list of specific, actionable improvements.`;

    const geminiFeedback = await callGemini(geminiPrompt);

    sendUpdate('gemini_feedback', {
      status: 'complete',
      message: 'Gemini provided feedback',
      response: geminiFeedback
    });

    // Step 3: Claude revision based on Gemini feedback
    sendUpdate('claude_revision1', { status: 'processing', message: 'Claude is revising based on Gemini feedback...' });

    const claudeRevision1Response = await callClaude(
      `You are a helpful AI assistant. You previously provided a response to a task, and another AI (Gemini) has reviewed your response and provided feedback.

Your job is to revise your original response based on this feedback. You should:
- Carefully evaluate each piece of feedback
- Incorporate feedback that you judge to be valuable and accurate
- You may choose to ignore feedback that you assess as incorrect, unhelpful, or that would make the response worse
- Explain briefly at the end which feedback you incorporated and which you chose not to incorporate (and why)`,

      `ORIGINAL TASK:
${task}

YOUR ORIGINAL RESPONSE:
${claudeInitialResponse}

GEMINI'S FEEDBACK:
${geminiFeedback}

Please provide your revised response, incorporating the feedback you find valuable.`
    );

    sendUpdate('claude_revision1', {
      status: 'complete',
      message: 'Claude completed first revision',
      response: claudeRevision1Response
    });

    // Step 4: ChatGPT feedback
    sendUpdate('chatgpt_feedback', { status: 'processing', message: 'ChatGPT is reviewing Claude\'s revised response...' });

    const chatgptFeedback = await callChatGPT(
      'You are a critical reviewer. Your job is to analyze AI responses and provide specific, constructive suggestions for improvement.',

      `Analyze the following AI response to a user's task and provide specific suggestions to improve it.

ORIGINAL USER TASK:
${task}

AI RESPONSE TO REVIEW:
${claudeRevision1Response}

Please provide:
1. Strengths of the current response
2. Areas that could be improved
3. Specific, actionable suggestions for enhancement
4. Any factual corrections if needed

Format your feedback clearly with specific recommendations.`
    );

    sendUpdate('chatgpt_feedback', {
      status: 'complete',
      message: 'ChatGPT provided feedback',
      response: chatgptFeedback
    });

    // Step 5: Final Claude revision based on ChatGPT feedback
    sendUpdate('claude_final', { status: 'processing', message: 'Claude is creating final response based on ChatGPT feedback...' });

    const claudeFinalResponse = await callClaude(
      `You are a helpful AI assistant. You have been refining a response through multiple rounds of feedback. Another AI (ChatGPT) has now reviewed your latest response and provided additional feedback.

Your job is to create a final, polished response. You should:
- Carefully evaluate each piece of ChatGPT's feedback
- Incorporate feedback that you judge to be valuable and accurate
- You may choose to ignore feedback that you assess as incorrect, unhelpful, or that would make the response worse
- Focus on producing the best possible final response for the user
- Do NOT include meta-commentary about the feedback process in your final response - just provide the refined answer`,

      `ORIGINAL TASK:
${task}

YOUR CURRENT RESPONSE (after Gemini feedback):
${claudeRevision1Response}

CHATGPT'S FEEDBACK:
${chatgptFeedback}

Please provide your final, polished response incorporating any valuable feedback.`
    );

    sendUpdate('claude_final', {
      status: 'complete',
      message: 'Process complete!',
      response: claudeFinalResponse
    });

    // Send completion signal
    sendUpdate('complete', {
      status: 'complete',
      finalResponse: claudeFinalResponse
    });

    res.end();

  } catch (error) {
    console.error('Pipeline error:', error);
    sendUpdate('error', {
      status: 'error',
      message: error.message || 'An error occurred during processing'
    });
    res.end();
  }
});

// Health check endpoint
app.get('/api/health', (req, res) => {
  res.json({ status: 'ok' });
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  console.log(`Server running on http://localhost:${PORT}`);
});

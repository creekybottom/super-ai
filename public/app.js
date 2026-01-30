// Map step IDs to element IDs
const stepMap = {
  'claude_initial': 'claude-initial',
  'gemini_feedback': 'gemini-feedback',
  'claude_revision1': 'claude-revision1',
  'chatgpt_feedback': 'chatgpt-feedback',
  'claude_final': 'claude-final'
};

// Toggle step content visibility
function toggleStep(stepId) {
  const content = document.getElementById(`content-${stepId}`);
  const btn = content.parentElement.querySelector('.toggle-btn');

  if (content.classList.contains('visible')) {
    content.classList.remove('visible');
    btn.textContent = 'Show';
  } else {
    content.classList.add('visible');
    btn.textContent = 'Hide';
  }
}

// Update step status
function updateStep(stepId, status, message, response) {
  const elementId = stepMap[stepId] || stepId;
  const stepElement = document.getElementById(`step-${elementId}`);
  const contentElement = document.getElementById(`content-${elementId}`);
  const descriptionElement = stepElement.querySelector('.step-description');

  if (!stepElement) return;

  // Remove all status classes
  stepElement.classList.remove('active', 'complete', 'error');

  // Add appropriate class
  if (status === 'processing') {
    stepElement.classList.add('active');
  } else if (status === 'complete') {
    stepElement.classList.add('complete');
  } else if (status === 'error') {
    stepElement.classList.add('error');
  }

  // Update description
  if (message) {
    descriptionElement.textContent = message;
  }

  // Update content
  if (response) {
    contentElement.innerHTML = `<pre>${escapeHtml(response)}</pre>`;
  }
}

// Escape HTML to prevent XSS
function escapeHtml(text) {
  const div = document.createElement('div');
  div.textContent = text;
  return div.innerHTML;
}

// Submit task to the API
async function submitTask() {
  const taskInput = document.getElementById('task-input');
  const submitBtn = document.getElementById('submit-btn');
  const pipelineSection = document.getElementById('pipeline-section');
  const resultSection = document.getElementById('result-section');
  const finalResponse = document.getElementById('final-response');

  const task = taskInput.value.trim();

  if (!task) {
    alert('Please enter a task or question.');
    return;
  }

  // Reset UI
  submitBtn.disabled = true;
  submitBtn.querySelector('.btn-text').style.display = 'none';
  submitBtn.querySelector('.btn-loading').style.display = 'inline';
  pipelineSection.style.display = 'block';
  resultSection.style.display = 'none';
  finalResponse.textContent = '';

  // Reset all steps
  Object.values(stepMap).forEach(stepId => {
    const stepElement = document.getElementById(`step-${stepId}`);
    const contentElement = document.getElementById(`content-${stepId}`);
    stepElement.classList.remove('active', 'complete', 'error');
    stepElement.querySelector('.step-description').textContent = 'Waiting...';
    contentElement.innerHTML = '';
    contentElement.classList.remove('visible');
    stepElement.querySelector('.toggle-btn').textContent = 'Show';
  });

  try {
    // Use fetch with EventSource pattern for SSE
    const response = await fetch('/api/process', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json'
      },
      body: JSON.stringify({ task })
    });

    const reader = response.body.getReader();
    const decoder = new TextDecoder();
    let buffer = '';

    while (true) {
      const { done, value } = await reader.read();

      if (done) break;

      buffer += decoder.decode(value, { stream: true });

      // Process complete SSE messages
      const lines = buffer.split('\n\n');
      buffer = lines.pop() || ''; // Keep incomplete message in buffer

      for (const line of lines) {
        if (line.startsWith('data: ')) {
          try {
            const data = JSON.parse(line.slice(6));
            handleUpdate(data, finalResponse, resultSection);
          } catch (e) {
            console.error('Failed to parse SSE data:', e);
          }
        }
      }
    }

    // Process any remaining data in buffer
    if (buffer.startsWith('data: ')) {
      try {
        const data = JSON.parse(buffer.slice(6));
        handleUpdate(data, finalResponse, resultSection);
      } catch (e) {
        console.error('Failed to parse final SSE data:', e);
      }
    }

  } catch (error) {
    console.error('Request failed:', error);
    alert('An error occurred. Please check the console and ensure the server is running.');
  } finally {
    submitBtn.disabled = false;
    submitBtn.querySelector('.btn-text').style.display = 'inline';
    submitBtn.querySelector('.btn-loading').style.display = 'none';
  }
}

// Handle SSE updates
function handleUpdate(data, finalResponseElement, resultSectionElement) {
  const { step, status, message, response, finalResponse } = data;

  if (step === 'complete') {
    // Show final result
    resultSectionElement.style.display = 'block';
    finalResponseElement.textContent = finalResponse;
    resultSectionElement.scrollIntoView({ behavior: 'smooth' });
  } else if (step === 'error') {
    alert(`Error: ${message}`);
  } else {
    updateStep(step, status, message, response);

    // Auto-expand the current active step
    if (status === 'complete' && response) {
      const elementId = stepMap[step] || step;
      const content = document.getElementById(`content-${elementId}`);
      const btn = content.parentElement.querySelector('.toggle-btn');

      // Auto-show completed steps
      content.classList.add('visible');
      btn.textContent = 'Hide';
    }
  }
}

// Allow Ctrl+Enter to submit
document.addEventListener('DOMContentLoaded', () => {
  const taskInput = document.getElementById('task-input');
  taskInput.addEventListener('keydown', (e) => {
    if (e.key === 'Enter' && (e.ctrlKey || e.metaKey)) {
      submitTask();
    }
  });
});

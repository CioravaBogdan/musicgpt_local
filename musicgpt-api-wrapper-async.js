const express = require('express');
const WebSocket = require('ws');
const cors = require('cors');

const app = express();
app.use(express.json());
app.use(cors());

// Configuration from environment variables
const MUSICGPT_URL = process.env.MUSICGPT_URL || 'http://localhost:8642';
const MUSICGPT_WS_URL = process.env.MUSICGPT_WS_URL || 'ws://localhost:8642/ws';
const PORT = process.env.PORT || 8643;

// In-memory storage for async requests
const activeRequests = new Map();

// Health check endpoint
app.get('/health', (req, res) => {
  res.json({ status: 'ok', service: 'MusicGPT API Wrapper (Async)' });
});

// Generate proper UUIDs
function generateUUID() {
  return 'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.replace(/[xy]/g, function(c) {
    const r = Math.random() * 16 | 0;
    const v = c === 'x' ? r : (r & 0x3 | 0x8);
    return v.toString(16);
  });
}

// Start async music generation
app.post('/api/generate', async (req, res) => {
  try {
    const { prompt, duration = 30 } = req.body;
    
    if (!prompt) {
      return res.status(400).json({ error: 'Prompt is required' });
    }

    const requestId = generateUUID();
    const chatId = generateUUID();
    
    console.log(`[${requestId}] Starting async generation: ${prompt} (${duration}s)`);
    
    // Initialize request tracking
    activeRequests.set(requestId, {
      status: 'starting',
      prompt,
      duration,
      chatId,
      startTime: new Date(),
      progress: 0
    });

    // Start async generation
    startAsyncGeneration(requestId, chatId, prompt, duration);
    
    // Return immediately with request ID
    res.json({
      success: true,
      requestId,
      status: 'started',
      statusUrl: `http://localhost:8643/api/status/${requestId}`,
      message: 'Audio generation started. Use statusUrl to check progress.'
    });

  } catch (error) {
    console.error('API error:', error);
    res.status(500).json({ 
      error: 'Internal server error', 
      details: error.message 
    });
  }
});

// Check status of async generation
app.get('/api/status/:requestId', (req, res) => {
  const { requestId } = req.params;
  const request = activeRequests.get(requestId);
  
  if (!request) {
    return res.status(404).json({ error: 'Request not found' });
  }
  
  res.json({
    requestId,
    status: request.status,
    prompt: request.prompt,
    duration: request.duration,
    progress: request.progress,
    startTime: request.startTime,
    ...(request.audioFile && { 
      audioFile: request.audioFile,
      audioUrl: request.audioUrl,
      downloadUrl: `http://localhost:8643/audios/${request.audioFile}`
    }),
    ...(request.error && { error: request.error })
  });
});

// Async generation function
function startAsyncGeneration(requestId, chatId, prompt, duration) {
  const ws = new WebSocket(MUSICGPT_WS_URL);
  
  // Update status
  const updateStatus = (status, updates = {}) => {
    const request = activeRequests.get(requestId);
    if (request) {
      activeRequests.set(requestId, { ...request, status, ...updates });
    }
  };
  
  const timeout = setTimeout(() => {
    ws.close();
    updateStatus('timeout', { error: 'Request timed out after 5 minutes' });
    console.log(`[${requestId}] Generation timed out`);
  }, 300000); // 5 minutes timeout
  
  ws.on('open', () => {
    console.log(`[${requestId}] WebSocket connected to MusicGPT`);
    updateStatus('generating', { progress: 10 });
    
    const message = {
      "GenerateAudioNewChat": {
        "id": requestId,
        "chat_id": chatId,
        "prompt": prompt,
        "secs": duration
      }
    };
    
    ws.send(JSON.stringify(message));
    console.log(`[${requestId}] Sent generation request`);
  });
    ws.on('message', (data) => {
    try {
      const response = JSON.parse(data.toString());
      console.log(`[${requestId}] Received:`, response);
      
      // Handle generation result (completion)
      if (response.Generation && response.Generation.Result) {
        clearTimeout(timeout);
        ws.close();
        
        const result = response.Generation.Result;
        const audioFileName = result.relpath.split('/')[1]; // Extract filename from relpath
        const audioUrl = `/api/audios/${audioFileName}`;
        
        updateStatus('completed', {
          progress: 100,
          audioFile: audioFileName,
          audioUrl: audioUrl,
          completedAt: new Date()
        });
        
        console.log(`[${requestId}] Audio generation completed: ${audioFileName}`);
        
        // Clean up after 1 hour
        setTimeout(() => {
          activeRequests.delete(requestId);
          console.log(`[${requestId}] Request cleaned up`);
        }, 3600000);
        
      } else if (response.Generation && response.Generation.Progress) {
        // Handle progress updates
        const progressData = response.Generation.Progress;
        const progress = Math.min(99, Math.max(1, Math.round(progressData.progress * 100)));
        updateStatus('generating', { progress });
        console.log(`[${requestId}] Progress: ${progress}%`);
      }
    } catch (parseError) {
      console.error(`[${requestId}] Parse error:`, parseError);
    }
  });
  
  ws.on('error', (error) => {
    clearTimeout(timeout);
    ws.close();
    updateStatus('error', { error: `WebSocket error: ${error.message}` });
    console.error(`[${requestId}] WebSocket error:`, error);
  });
  
  ws.on('close', (code, reason) => {
    console.log(`[${requestId}] WebSocket closed: ${code} - ${reason}`);
  });
}

// Get audio file endpoint (proxy to MusicGPT)
app.get('/api/audios/:filename', (req, res) => {
  const { filename } = req.params;
  const audioUrl = `${MUSICGPT_URL}/api/audios/${filename}`;
  
  console.log(`Proxying audio request: ${filename}`);
  
  const http = require('http');
  const url = require('url');
  
  const options = url.parse(audioUrl);
  const proxyReq = http.request(options, (proxyRes) => {
    res.writeHead(proxyRes.statusCode, proxyRes.headers);
    proxyRes.pipe(res);
  });
  
  proxyReq.on('error', (error) => {
    console.error('Proxy error:', error);
    res.status(500).json({ error: 'Failed to fetch audio file' });
  });
  
  proxyReq.end();
});

// Legacy endpoint for direct audio access
app.get('/audios/:filename', (req, res) => {
  res.redirect(`/api/audios/${req.params.filename}`);
});

// List active requests (for debugging)
app.get('/api/requests', (req, res) => {
  const requests = Array.from(activeRequests.entries()).map(([id, data]) => ({
    requestId: id,
    ...data
  }));
  res.json({ activeRequests: requests });
});

// Start server
app.listen(PORT, () => {
  console.log(`🎵 MusicGPT API Wrapper (Async) running on port ${PORT}`);
  console.log(`📡 Health check: http://localhost:${PORT}/health`);
  console.log(`🎶 Generate endpoint: http://localhost:${PORT}/api/generate`);
  console.log(`📊 Status endpoint: http://localhost:${PORT}/api/status/{requestId}`);
  console.log(`📋 List requests: http://localhost:${PORT}/api/requests`);
  console.log(`🔗 Connecting to MusicGPT at ${MUSICGPT_WS_URL}`);
});

const express = require('express');
const WebSocket = require('ws');
const cors = require('cors');

const app = express();
app.use(express.json());
app.use(cors());

// Health check endpoint
app.get('/health', (req, res) => {
  res.json({ status: 'ok', service: 'MusicGPT API Wrapper' });
});

// Generate music endpoint
app.post('/api/generate', async (req, res) => {
  try {
    const { prompt, duration = 30 } = req.body;
    
    if (!prompt) {
      return res.status(400).json({ error: 'Prompt is required' });
    }

    console.log(`Received request: ${prompt} (${duration}s)`);
      // Connect to MusicGPT WebSocket
    const ws = new WebSocket('ws://localhost:8642/ws');
    // Generate proper UUIDs
    const requestId = 'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.replace(/[xy]/g, function(c) {
      const r = Math.random() * 16 | 0;
      const v = c === 'x' ? r : (r & 0x3 | 0x8);
      return v.toString(16);
    });
    const chatId = 'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.replace(/[xy]/g, function(c) {
      const r = Math.random() * 16 | 0;
      const v = c === 'x' ? r : (r & 0x3 | 0x8);
      return v.toString(16);
    });
      const timeout = setTimeout(() => {
      ws.close();
      res.status(504).json({ error: 'Request timeout after 120 seconds' });
    }, 120000);
    
    ws.on('open', () => {
      console.log('WebSocket connected to MusicGPT');
      // Send generation request
      const message = {
        "GenerateAudioNewChat": {
          "id": requestId,
          "chat_id": chatId,
          "prompt": prompt,
          "secs": duration
        }
      };
      ws.send(JSON.stringify(message));
      console.log('Sent generation request:', message);
    });
    
    ws.on('message', (data) => {
      try {
        const response = JSON.parse(data.toString());
        console.log('Received WebSocket message:', response);
        
        if (response.GenerateAudioDone) {
          clearTimeout(timeout);
          ws.close();
          
          const audioFileName = response.GenerateAudioDone.audio_path;
          const result = {
            success: true,
            audioFile: audioFileName,
            audioUrl: `http://localhost:8642/audios/${audioFileName}`,
            prompt: prompt,
            duration: duration,
            chatId: chatId,
            requestId: requestId
          };
          
          console.log('Audio generation completed:', result);
          res.json(result);
        } else if (response.GenerateAudioProgress) {
          // Optionally handle progress updates
          console.log('Generation progress:', response.GenerateAudioProgress);
        }
      } catch (parseError) {
        console.error('Error parsing WebSocket message:', parseError);
      }
    });
    
    ws.on('error', (error) => {
      clearTimeout(timeout);
      ws.close();
      console.error('WebSocket error:', error);
      res.status(500).json({ 
        error: 'WebSocket connection failed', 
        details: error.message 
      });
    });
    
    ws.on('close', (code, reason) => {
      console.log(`WebSocket closed: ${code} - ${reason}`);
    });

  } catch (error) {
    console.error('API error:', error);
    res.status(500).json({ 
      error: 'Internal server error', 
      details: error.message 
    });
  }
});

// Get audio file endpoint (proxy to MusicGPT)
app.get('/audios/:filename', (req, res) => {
  const { filename } = req.params;
  const audioUrl = `http://localhost:8642/audios/${filename}`;
  
  // Proxy the request to MusicGPT
  const http = require('http');
  const url = require('url');
  
  const options = url.parse(audioUrl);
  const proxyReq = http.request(options, (proxyRes) => {
    res.writeHead(proxyRes.statusCode, proxyRes.headers);
    proxyRes.pipe(res);
  });
  
  proxyReq.on('error', (error) => {
    res.status(500).json({ error: 'Failed to fetch audio file' });
  });
  
  proxyReq.end();
});

const PORT = process.env.PORT || 8643;
app.listen(PORT, () => {
  console.log(`🎵 MusicGPT API Wrapper running on port ${PORT}`);
  console.log(`📡 Health check: http://localhost:${PORT}/health`);
  console.log(`🎶 Generate endpoint: http://localhost:${PORT}/api/generate`);
  console.log(`🔗 Connecting to MusicGPT at ws://localhost:8642/ws`);
});

# 🎵 MusicGPT Local - Complete Setup and Integration

[![Docker](https://img.shields.io/badge/Docker-Ready-blue?logo=docker)](https://docker.com)
[![n8n](https://img.shields.io/badge/n8n-Integration-ff6b6b?logo=n8n)](https://n8n.io)
[![WebSocket](https://img.shields.io/badge/WebSocket-API-green)](ws://localhost:8642/ws)
[![Status](https://img.shields.io/badge/Status-Production%20Ready-brightgreen)](http://localhost:8642)

## 🎯 Overview

Complete MusicGPT local installation with Docker, n8n integration, and production-ready configurations. Generate AI music locally with GPU/CPU support, WebSocket API, and automated workflows.

This repository contains a fully configured, production-ready setup of MusicGPT with:
- ✅ **Working Docker setup** with pre-built image
- ✅ **n8n integration workflows** ready to import
- ✅ **WebSocket API** for real-time integration
- ✅ **Management scripts** for easy operation
- ✅ **Complete documentation** for all use cases

## ✨ Features

- 🎼 **AI Music Generation** - Generate music from text prompts
- 🐳 **Docker Ready** - Complete containerized setup using `gabotechs/musicgpt:latest`
- 🤖 **n8n Integration** - Multiple workflow templates for automation
- 🔌 **WebSocket API** - Real-time music generation at `ws://localhost:8642/ws`
- 🌐 **Web Interface** - Browser-based UI at `http://localhost:8642`
- 🛠️ **Management Scripts** - PowerShell automation tools (`manage.ps1`)
- 📊 **Monitoring** - Health checks and performance tracking
- 🔧 **Production Ready** - Error handling, logging, retry mechanisms
## 🚀 Quick Start

### Prerequisites
- Docker Desktop installed and running
- 8GB+ RAM (16GB recommended for GPU acceleration)
- Windows PowerShell 5.1+
- (Optional) NVIDIA GPU with Docker GPU support for CUDA acceleration

### Installation

1. **Clone Repository**
```bash
git clone https://github.com/CioravaBogdan/musicgpt_local.git
cd musicgpt_local
```

2. **Start MusicGPT**
```powershell
# Start all services
.\manage.ps1 start
```

3. **Verify Installation**
```powershell
# Test functionality
.\manage.ps1 test

# Check status
.\manage.ps1 status
```

4. **Access MusicGPT**
- **Web UI**: http://localhost:8642
- **WebSocket API**: ws://localhost:8642/ws
- **Generated Files**: http://localhost:8642/files/

### First Music Generation

1. Open http://localhost:8642 in your browser
2. Enter prompt: "peaceful guitar melody"  
3. Set duration: 15 seconds
4. Click "Generate"
5. Wait for generation to complete
6. Play or download your music!

## 📋 Project Structure

```
musicgpt_local/
├── 🐳 docker-compose.yml          # Main container configuration
├── 🛠️ manage.ps1                  # PowerShell management script
├── 📚 MUSICGPT_COMPLETE_GUIDE.md   # Complete documentation  
├── 📚 ACCESS_METHODS.md            # All access methods
├── 📚 N8N_INTEGRATION.md           # n8n integration guide
├── 🔄 n8n-workflow-*.json         # n8n workflow templates
├── 📁 data/                       # Persistent data storage
│   ├── audios/                    # Generated music files (.wav)
│   └── chats/                     # Chat history (JSON)
├── 📁 output/                     # External output directory  
├── 📁 src/                        # Rust source code
├── 📁 web/                        # Frontend React application
└── 📁 assets/                     # Static assets
```

## 🎵 Usage Examples

### 1. Web Interface (Easiest)
1. Open http://localhost:8642
2. Enter prompt: "peaceful guitar melody"
3. Set duration: 15 seconds  
4. Click Generate
5. Download or play the result

### 2. WebSocket API (Programming)
```javascript
const ws = new WebSocket('ws://localhost:8642/ws');

ws.onopen = () => {
  const request = {
    "GenerateAudioNewChat": {
      "id": crypto.randomUUID(),
      "chat_id": crypto.randomUUID(),
      "prompt": "upbeat electronic dance music",
      "secs": 20
    }
  };
  ws.send(JSON.stringify(request));
};

ws.onmessage = (event) => {
  const response = JSON.parse(event.data);
  if (response.Generation?.status === 'completed') {
    const audioUrl = `http://localhost:8642${response.Generation.audio_url}`;
    console.log('Music ready:', audioUrl);
  }
};
```

### 3. n8n Integration (Automation)
Import any of the provided workflow templates:
- `n8n-workflow-websocket.json` - Advanced WebSocket integration
- `n8n-workflow-functional.json` - HTTP-style workflow
- `n8n-workflow-template.json` - Basic template

**Example n8n HTTP trigger:**
```bash
POST http://your-n8n-instance/webhook/generate-music
Content-Type: application/json

{
  "prompt": "jazz piano solo",  
  "duration": 25
}
```

**Response:**
```json
{
  "status": "success",
  "audio_url": "http://localhost:8642/files/data/audios/uuid.wav",
  "duration": 25,
  "generation_id": "uuid"
}
```

## 🛠️ Management Commands

Use the PowerShell management script for easy operations:
```bash
# Start all services
.\manage.ps1 start

# Stop all services  
.\manage.ps1 stop

# Restart services
.\manage.ps1 restart

# View real-time logs
.\manage.ps1 logs

# Check status and health
.\manage.ps1 status

# Run comprehensive tests
.\manage.ps1 test
```

## 📊 API Reference

### WebSocket API Endpoints

**Base URL:** `ws://localhost:8642/ws`

#### Generate New Music (New Chat)
```json
{
  "GenerateAudioNewChat": {
    "id": "550e8400-e29b-41d4-a716-446655440000",
    "chat_id": "550e8400-e29b-41d4-a716-446655440001",
    "prompt": "description of desired music",
    "secs": 15
  }
}
```

#### Add to Existing Chat
```json
{
  "GenerateAudio": {
    "id": "550e8400-e29b-41d4-a716-446655440002", 
    "chat_id": "550e8400-e29b-41d4-a716-446655440001",
    "prompt": "continuation or variation", 
    "secs": 20
  }
}
```

#### Abort Generation
```json
{
  "AbortGeneration": {
    "id": "550e8400-e29b-41d4-a716-446655440002",
    "chat_id": "550e8400-e29b-41d4-a716-446655440001"
  }
}
```

### Response Format
```json
{
  "Generation": {
    "id": "550e8400-e29b-41d4-a716-446655440000",
    "status": "completed",
    "audio_url": "/files/data/audios/550e8400-e29b-41d4-a716-446655440000.wav",
    "duration": 15,
    "sample_rate": 32000,
    "channels": 1
  }
}
```

### Status Values
- `queued` - Request is waiting in queue
- `generating` - AI is creating the music
- `completed` - Music generation successful
- `failed` - Generation failed (check error field)

## 🤖 n8n Integration

### Webhook Workflow Setup
1. Import `n8n-workflow-websocket.json` into your n8n instance
2. Activate the workflow
3. Get the webhook URL from n8n
4. Send POST requests to trigger music generation

### Example Integration Code
```javascript
// Function Node in n8n for WebSocket integration
const WebSocket = require('ws');

return new Promise((resolve, reject) => {
  const ws = new WebSocket('ws://localhost:8642/ws');
  
  const request = {
    GenerateAudioNewChat: {
      id: require('crypto').randomUUID(),
      chat_id: require('crypto').randomUUID(),
      prompt: $input.json.prompt,
      secs: $input.json.duration || 15
    }
  };
  
  ws.on('open', () => ws.send(JSON.stringify(request)));
  
  ws.on('message', (data) => {
    const response = JSON.parse(data);
    if (response.Generation?.status === 'completed') {
      resolve([{
        json: {
          success: true,
          audio_url: `http://localhost:8642${response.Generation.audio_url}`,
          duration: response.Generation.duration
        }
      }]);
      ws.close();
    }
  });
});
```

## 🔍 Troubleshooting

### Common Issues and Solutions

#### Container Won't Start
```bash
# Check Docker is running
docker --version

# Check port availability
netstat -an | findstr :8642

# View container logs
docker logs musicgpt

# Restart Docker Desktop if needed
```

#### Web Interface Not Loading
```bash
# Test connectivity
curl -I http://localhost:8642

# Check container status
docker ps | grep musicgpt

# Restart container
.\manage.ps1 restart
```

#### Generation Fails/Slow
```bash
# Check memory usage
docker stats musicgpt

# View detailed logs
.\manage.ps1 logs

# Try smaller model if out of memory
# Edit docker-compose.yml environment section
```

#### WebSocket Connection Fails
```bash
# Test WebSocket endpoint
# Use browser dev tools: new WebSocket('ws://localhost:8642/ws')

# Check firewall settings
# Allow port 8642 through Windows Firewall

# Verify container networking
docker port musicgpt
```

### Performance Optimization

#### For GPU Acceleration
```yaml
# In docker-compose.yml, ensure GPU support:
deploy:
  resources:
    reservations:
      devices:
        - driver: nvidia
          count: 1
          capabilities: [gpu]
```

#### For CPU-Only Systems
```yaml
# Increase memory allocation
deploy:
  resources:
    limits:
      memory: 8G
    reservations:
      memory: 4G
```

## 🛡️ Production Deployment

### Security Considerations
- Run behind reverse proxy (nginx, Cloudflare)
- Add authentication for public access
- Use HTTPS in production
- Limit API rate to prevent abuse
- Monitor resource usage

### Scaling Options
- **Horizontal**: Multiple container instances with load balancer
- **Vertical**: Increase memory/CPU allocation per container
- **Storage**: Use shared storage for generated files
- **Queue**: Implement job queue for high-volume requests

### Monitoring Setup
```bash
# Health check endpoint
curl http://localhost:8642/health

# Container metrics
docker stats musicgpt --no-stream

# Log monitoring
docker logs musicgpt --tail 100 --follow
```

## 📖 Documentation

### Complete Guides
- **[MUSICGPT_COMPLETE_GUIDE.md](MUSICGPT_COMPLETE_GUIDE.md)** - Comprehensive documentation
- **[ACCESS_METHODS.md](ACCESS_METHODS.md)** - All ways to access MusicGPT
- **[N8N_INTEGRATION.md](N8N_INTEGRATION.md)** - Detailed n8n integration
- **[INTEGRATION.md](INTEGRATION.md)** - General integration patterns

### Workflow Templates
- **[n8n-workflow-websocket.json](n8n-workflow-websocket.json)** - Advanced WebSocket workflow
- **[n8n-workflow-functional.json](n8n-workflow-functional.json)** - HTTP-style workflow
- **[n8n-workflow-template.json](n8n-workflow-template.json)** - Basic template

## 🤝 Contributing

1. Fork the repository
2. Create feature branch: `git checkout -b feature/amazing-feature`
3. Commit changes: `git commit -m 'Add amazing feature'`
4. Push to branch: `git push origin feature/amazing-feature`
5. Open a Pull Request

### Development Setup
```bash
# Clone for development
git clone https://github.com/CioravaBogdan/musicgpt_local.git
cd musicgpt_local

# Start development environment
.\manage.ps1 start

# Make changes and test
.\manage.ps1 test
```

## 📝 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- **[MusicGPT](https://github.com/gabotechs/MusicGPT)** - Original MusicGPT project by @gabotechs
- **[Meta's MusicGen](https://audiocraft.metademolab.com/musicgen.html)** - AI model for music generation
- **[n8n](https://n8n.io)** - Workflow automation platform
- **[Docker](https://docker.com)** - Containerization platform

## 📞 Support & Community

- **🐛 Issues**: [GitHub Issues](https://github.com/CioravaBogdan/musicgpt_local/issues)
- **💬 Discussions**: [GitHub Discussions](https://github.com/CioravaBogdan/musicgpt_local/discussions)
- **📚 Wiki**: [Project Wiki](https://github.com/CioravaBogdan/musicgpt_local/wiki)

### Quick Links
- **Demo**: http://localhost:8642 (after installation)
- **WebSocket API**: ws://localhost:8642/ws
- **File Access**: http://localhost:8642/files/
- **Health Check**: http://localhost:8642/health

---

<div align="center">

**🎵 Ready to generate amazing music locally with full automation support!** 🚀

[![Made with ❤️](https://img.shields.io/badge/Made%20with-❤️-red.svg)](https://github.com/CioravaBogdan/musicgpt_local)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](http://makeapullrequest.com)

</div>


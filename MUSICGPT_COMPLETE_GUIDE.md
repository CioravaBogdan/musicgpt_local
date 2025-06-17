# 🎵 MusicGPT - Ghid Complet de Utilizare și Integrare

## 📋 Cuprins
1. [Prezentare Generală](#prezentare-generală)
2. [Modalități de Acces](#modalități-de-acces)
3. [Capabilități și Funcționalități](#capabilități-și-funcționalități)
4. [Integrarea cu n8n](#integrarea-cu-n8n)
5. [API WebSocket Detaliat](#api-websocket-detaliat)
6. [Configurări și Parametri](#configurări-și-parametri)
7. [Management și Monitorizare](#management-și-monitorizare)
8. [Troubleshooting](#troubleshooting)
9. [Exemple Practice](#exemple-practice)
10. [Formate Audio Suportate](#formate-audio-suportate)

---

## 🎯 Prezentare Generală

**MusicGPT** este un sistem AI pentru generarea de muzică bazat pe prompt-uri text, rulând local în Docker cu suport GPU/CPU.

### Specificații Tehnice
- **Port**: 8642
- **Protocol**: HTTP + WebSocket
- **Container**: `gabotechs/musicgpt:latest`
- **Locație**: `d:\Projects\MusicGpt`
- **Status**: ✅ **FUNCȚIONAL**

### Arhitectura Sistemului
```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   Web Browser   │    │      n8n        │    │  External Apps  │
│  localhost:8642 │    │  localhost:5678 │    │   HTTP/WS API   │
└─────────┬───────┘    └─────────┬───────┘    └─────────┬───────┘
          │                      │                      │
          └──────────────────────┼──────────────────────┘
                                 │
                    ┌─────────────┴───────────┐
                    │     MusicGPT Server     │
                    │    localhost:8642       │
                    │   WebSocket + HTTP      │
                    └─────────────────────────┘
```

---

## 🌐 Modalități de Acces

### 1. 🖥️ Interfață Web (UI Browser)

**URL Principal**: http://localhost:8642

#### Caracteristici:
- ✅ Interfață grafică completă
- ✅ Generare interactivă de muzică
- ✅ Chat-uri organizate
- ✅ Preview și download audio
- ✅ Istoric generări
- ✅ Configurări avansate

#### Cum să accesezi:
```bash
# Deschide în browser
start http://localhost:8642
```

#### Funcționalități UI:
- **Input Prompt**: Text box pentru descrierea muzicii
- **Slider Durată**: 5-30 secunde
- **Play/Pause**: Redare directă în browser
- **Download**: Salvare fișier .wav
- **Chat History**: Organizarea pe conversații
- **Settings**: Configurări model și parametri

---

### 2. 🔌 API WebSocket (Pentru Dezvoltatori)

**Endpoint**: `ws://localhost:8642/ws`

#### Capabilități:
- ✅ Generare muzică în timp real
- ✅ Status updates live
- ✅ Management chat-uri
- ✅ Abort generații
- ✅ Metadata avansată

#### Structura Mesajelor:

**Generare Nouă (Chat Nou):**
```json
{
  "GenerateAudioNewChat": {
    "id": "550e8400-e29b-41d4-a716-446655440000",
    "chat_id": "550e8400-e29b-41d4-a716-446655440001", 
    "prompt": "upbeat electronic dance music with synthesizers",
    "secs": 25
  }
}
```

**Generare în Chat Existent:**
```json
{
  "GenerateAudio": {
    "id": "550e8400-e29b-41d4-a716-446655440002",
    "chat_id": "550e8400-e29b-41d4-a716-446655440001",
    "prompt": "continue with a guitar solo",
    "secs": 15
  }
}
```

**Oprire Generare:**
```json
{
  "AbortGeneration": {
    "id": "550e8400-e29b-41d4-a716-446655440002",
    "chat_id": "550e8400-e29b-41d4-a716-446655440001"
  }
}
```

**Obținere Chat:**
```json
{
  "GetChat": {
    "chat_id": "550e8400-e29b-41d4-a716-446655440001"
  }
}
```

#### Răspunsuri WebSocket:

**Progres Generare:**
```json
{
  "Generation": {
    "id": "550e8400-e29b-41d4-a716-446655440000",
    "status": "generating", 
    "progress": 45,
    "estimated_time": 30
  }
}
```

**Generare Completă:**
```json
{
  "Generation": {
    "id": "550e8400-e29b-41d4-a716-446655440000",
    "status": "completed",
    "audio_url": "/files/data/audios/550e8400-e29b-41d4-a716-446655440000.wav",
    "duration": 25,
    "sample_rate": 32000,
    "channels": 1
  }
}
```

**Informații Sistem:**
```json
{
  "Info": {
    "model": "small",
    "device": "cuda"
  }
}
```

---

### 3. 🐳 Docker Command Direct

**Sintaxă de bază:**
```bash
docker run --rm -v "D:/Projects/MusicGpt/output:/app/output" \
  gabotechs/musicgpt:latest \
  musicgpt "prompt_simplu" --secs 15 --output /app/output/music.wav --no-playback
```

#### Limitări:
- ❌ Nu acceptă spații în prompt
- ❌ Prompturi simple doar
- ❌ Nu returnează metadata
- ✅ Util pentru scripturi simple

#### Parametri Disponibili:
```bash
--model small          # Modelul AI (small, medium, large)
--secs 30             # Durata în secunde (max 30)
--output path.wav     # Calea de ieșire
--no-playback         # Nu reda muzica
--gpu                 # Folosește GPU (experimental)
--no-interactive      # Mod non-interactiv
```

---

### 4. 🔗 HTTP Access Files

**URL Fișiere**: http://localhost:8642/files/

#### Structura:
```
http://localhost:8642/files/
├── data/
│   ├── audios/           # Fișiere audio generate
│   │   ├── uuid1.wav
│   │   └── uuid2.wav
│   └── chats/           # Metadatele chat-urilor
│       └── chat_id/
│           └── *.json
└── output/              # Output folder extern
    └── *.wav
```

#### Exemple URL-uri:
```
# Audio generat
http://localhost:8642/files/data/audios/550e8400-e29b-41d4-a716-446655440000.wav

# Fișier output extern  
http://localhost:8642/files/output/my_music.wav
```

---

## 🎼 Capabilități și Funcționalități

### Tipuri de Muzică Suportate

#### 🎸 Genuri Muzicale:
- **Electronic**: EDM, Techno, House, Dubstep, Ambient
- **Acoustic**: Guitar, Piano, Folk, Classical
- **Pop/Rock**: Pop, Rock, Indie, Alternative
- **Hip-Hop**: Rap beats, Trap, Lo-fi hip hop
- **Jazz**: Smooth jazz, Bebop, Fusion
- **Classical**: Orchestral, Chamber, Solo instruments
- **World**: Ethnic, Traditional, Fusion

#### 🎹 Instrumente Recunoscute:
- **Claviaturi**: Piano, Synthesizer, Organ, Electric piano
- **Coarde**: Guitar (acoustic/electric), Bass, Violin, Cello
- **Vânt**: Saxophone, Flute, Trumpet, Clarinet
- **Percuție**: Drums, Electronic beats, Ethnic percussion
- **Vocale**: Humming, Choir, Vocal melodies

#### 🎵 Stiluri și Mood:
- **Energie**: Energetic, Calm, Upbeat, Relaxing, Intense
- **Tempo**: Slow, Medium, Fast, Variable
- **Atmosferă**: Happy, Sad, Mysterious, Epic, Romantic
- **Utilizare**: Background, Focus, Sleep, Workout, Meditation

### Parametri de Generare

#### ⚙️ Configurări Avansate:
```json
{
  "prompt": "string - Descrierea muzicii",
  "secs": "number - Durata 5-30 secunde", 
  "model": "string - small/medium/large",
  "temperature": "number - Creativitate (0.1-1.0)",
  "top_k": "number - Top-K sampling (50-500)",
  "top_p": "number - Top-P sampling (0.0-1.0)",
  "cfg_coef": "number - Classifier guidance (1.0-10.0)"
}
```

#### 🎚️ Setări Calitate:
- **Model Small**: Rapid, calitate bună, RAM redus
- **Model Medium**: Echilibrat calitate/viteză  
- **Model Large**: Calitate superioară, RAM intens

#### 🔊 Output Audio:
- **Format**: WAV (32kHz, Mono)
- **Durată**: 5-30 secunde
- **Calitate**: 16-bit PCM
- **Compatibilitate**: Universal (toate player-ele)

---

## 🤖 Integrarea cu n8n

### Workflow-uri Disponibile

#### 1. 📋 Workflow Simplu (Execute Command)
```json
{
  "name": "MusicGPT Simple",
  "nodes": [
    {
      "name": "Webhook",
      "type": "n8n-nodes-base.webhook"
    },
    {
      "name": "Generate Music",
      "type": "n8n-nodes-base.executeCommand",
      "parameters": {
        "command": "docker",
        "arguments": "run --rm -v D:/Projects/MusicGpt/output:/app/output gabotechs/musicgpt:latest musicgpt {{ $json.prompt.replace(' ', '_') }} --secs {{ $json.duration || 15 }} --output /app/output/music_{{ $now.format('YYYY-MM-DD_HH-mm-ss') }}.wav --no-playback"
      }
    }
  ]
}
```

#### 2. 🔗 Workflow WebSocket (Avansat)
- **Fișier**: `n8n-workflow-websocket.json`
- **Capabilități**: WebSocket real-time, progress tracking
- **Input**: JSON cu prompt și durată
- **Output**: URL audio + metadata

#### 3. 🔄 Workflow Batch (Multiple Generări)
```javascript
// Function Node pentru multiple prompt-uri
const prompts = $input.json.prompts || [];
const results = [];

for (const prompt of prompts) {
  // Generate unique IDs
  const id = require('crypto').randomUUID();
  const chat_id = require('crypto').randomUUID();
  
  results.push({
    GenerateAudioNewChat: {
      id,
      chat_id,
      prompt: prompt.text,
      secs: prompt.duration || 15
    }
  });
}

return results.map(r => ({ json: r }));
```

### Integrare cu Alte Servicii

#### 📧 Email cu Muzică:
```json
{
  "webhook": "primește cerere",
  "generate": "generează muzică", 
  "email": "trimite email cu attachment"
}
```

#### 💾 Salvare în Cloud:
```json
{
  "generate": "generează muzică",
  "upload": "încarcă în Google Drive/Dropbox",
  "notify": "notificare completare"
}
```

#### 🔗 API Chain:
```json
{
  "external_api": "primește parametri",
  "musicgpt": "generează muzică",
  "return_api": "returnează rezultat"
}
```

---

## 🔧 API WebSocket Detaliat

### Conexiune și Autentificare

#### Stabilire Conexiune:
```javascript
const ws = new WebSocket('ws://localhost:8642/ws');

ws.onopen = () => {
  console.log('Conectat la MusicGPT');
};

ws.onmessage = (event) => {
  const data = JSON.parse(event.data);
  handleResponse(data);
};

ws.onerror = (error) => {
  console.error('WebSocket error:', error);
};

ws.onclose = () => {
  console.log('Conexiune închisă');
};
```

#### Gestionare Mesaje:
```javascript
function handleResponse(data) {
  switch (data.type || Object.keys(data)[0]) {
    case 'Generation':
      handleGeneration(data.Generation);
      break;
    case 'Info':
      handleInfo(data.Info);
      break;
    case 'Chat':
      handleChat(data.Chat);
      break;
    case 'Error':
      handleError(data.Error);
      break;
  }
}
```

### Fluxul de Generare

#### 1. 📤 Trimitere Request:
```javascript
function generateMusic(prompt, duration = 15) {
  const request = {
    GenerateAudioNewChat: {
      id: crypto.randomUUID(),
      chat_id: crypto.randomUUID(),
      prompt: prompt,
      secs: duration
    }
  };
  
  ws.send(JSON.stringify(request));
}
```

#### 2. 📊 Tracking Progress:
```javascript
function handleGeneration(generation) {
  console.log(`Status: ${generation.status}`);
  
  switch (generation.status) {
    case 'queued':
      showMessage('Cererea este în așteptare...');
      break;
    case 'generating':
      updateProgress(generation.progress || 0);
      break;
    case 'completed':
      handleComplete(generation);
      break;
    case 'failed':
      handleError(generation.error);
      break;
  }
}
```

#### 3. ✅ Procesare Rezultat:
```javascript
function handleComplete(generation) {
  const audioUrl = `http://localhost:8642${generation.audio_url}`;
  
  // Download fișier
  downloadAudio(audioUrl, generation.id);
  
  // Update UI
  displayResult({
    url: audioUrl,
    duration: generation.duration,
    id: generation.id
  });
}
```

### Management Chat-uri

#### Obținere Chat Existent:
```javascript
function getChat(chatId) {
  const request = {
    GetChat: {
      chat_id: chatId
    }
  };
  
  ws.send(JSON.stringify(request));
}
```

#### Adăugare la Chat:
```javascript
function addToChat(chatId, prompt, duration = 15) {
  const request = {
    GenerateAudio: {
      id: crypto.randomUUID(),
      chat_id: chatId,
      prompt: prompt,
      secs: duration
    }
  };
  
  ws.send(JSON.stringify(request));
}
```

#### Setare Metadata Chat:
```javascript
function setChatName(chatId, name) {
  const request = {
    SetChatMetadata: {
      chat_id: chatId,
      name: name
    }
  };
  
  ws.send(JSON.stringify(request));
}
```

---

## ⚙️ Configurări și Parametri

### Variabile de Mediu

#### Docker Compose Environment:
```yaml
environment:
  - MUSICGPT_MODEL=small           # Model AI
  - MUSICGPT_DEVICE=cuda          # GPU device
  - MUSICGPT_PORT=8642            # Port server
  - MUSICGPT_DATA_PATH=/app/data  # Calea datelor
  - MUSICGPT_MAX_DURATION=30      # Durată maximă
  - MUSICGPT_ENABLE_GPU=true      # Activare GPU
```

#### Volume Mapping:
```yaml
volumes:
  - "./data:/app/data"              # Date persistente
  - "./output:/app/output"          # Fișiere output
  - "./models:/app/models"          # Cache modele AI
```

### Configurări Avansate

#### Memory și Resource Limits:
```yaml
deploy:
  resources:
    limits:
      memory: 8G        # Limită RAM
      cpus: '4.0'      # Limită CPU
    reservations:
      memory: 4G        # RAM rezervat
      cpus: '2.0'      # CPU rezervat
```

#### Health Check:
```yaml
healthcheck:
  test: ["CMD", "curl", "-f", "http://localhost:8642/health"]
  interval: 30s
  timeout: 10s
  retries: 3
  start_period: 60s
```

### Parametri Generare Muzică

#### Creativitate și Stil:
```json
{
  "temperature": 0.8,     // 0.1 = conservativ, 1.0 = foarte creativ
  "top_k": 250,          // Număr token-uri considerate
  "top_p": 0.9,          // Probabilitate cumulativă
  "cfg_coef": 3.0        // Guidance pentru prompt
}
```

#### Optimizări Performanță:
```json
{
  "use_split_decoder": true,    // Decoder optimizat
  "force_download": false,      // Re-download modele
  "gpu_memory_fraction": 0.8    // Fracția memoriei GPU
}
```

---

## 🛠️ Management și Monitorizare

### Script PowerShell (manage.ps1)

#### Comenzi Disponibile:
```powershell
# Pornire serviciu
.\manage.ps1 start

# Oprire serviciu  
.\manage.ps1 stop

# Restart
.\manage.ps1 restart

# Status și health check
.\manage.ps1 status

# Urmărire logs în timp real
.\manage.ps1 logs

# Test funcționalitate
.\manage.ps1 test
```

#### Output Comenzi:
```
🎵 MusicGPT Management
🚀 Starting MusicGPT...
✅ MusicGPT started!
🌐 Web UI: http://localhost:8642
```

### Monitorizare Docker

#### Status Container:
```bash
# Status general
docker ps | grep musicgpt

# Resource usage
docker stats musicgpt --no-stream

# Logs detaliate
docker logs musicgpt --tail 50 --follow

# Inspect container
docker inspect musicgpt
```

#### Metrici de Performanță:
```bash
# CPU și Memory usage
docker exec musicgpt top

# Disk usage
docker exec musicgpt df -h

# Network stats
docker exec musicgpt netstat -tuln
```

### Log Analysis

#### Tipuri de Log-uri:
```
INFO  - Operații normale
WARN  - Avertismente non-critice  
ERROR - Erori care necesită atenție
DEBUG - Informații detaliate debugging
```

#### Exemple Log-uri:
```
2025-06-17 08:30:45.827  INFO MusicGPT running at http://7f746e8c9f38:8642
2025-06-17 08:31:18.147  INFO Generating audio for new chat
2025-06-17 08:31:52.734  INFO Audio generated successfully
2025-06-17 08:32:15.234  WARN GPU memory usage high: 85%
2025-06-17 08:32:30.445  ERROR Failed to generate audio: timeout
```

---

## 🔍 Troubleshooting

### Probleme Comune

#### 1. 🚫 Container nu pornește
```bash
# Verifică logs de eroare
docker logs musicgpt

# Verifică port conflict
netstat -an | findstr :8642

# Verifică permisiuni volume
ls -la ./data ./output
```

**Soluții:**
- Schimbă portul în docker-compose.yml
- Verifică permisiunile folderelor
- Reinstalează imaginea Docker

#### 2. 🌐 UI nu se încarcă
```bash
# Test conectivitate
curl -I http://localhost:8642

# Verifică firewall
netsh advfirewall firewall show rule name="Docker"
```

**Soluții:**
- Dezactivează temporar firewall-ul
- Verifică proxy settings
- Restart container

#### 3. 🎵 Generarea eșuează
```bash
# Verifică memoria disponibilă
docker exec musicgpt free -h

# Verifică modelele AI
docker exec musicgpt ls -la /app/models/
```

**Soluții:**
- Crește memoria alocată
- Re-descarcă modelele: `docker run ... --force-download`
- Folosește model mai mic: `--model small`

#### 4. 🔌 WebSocket nu se conectează
```javascript
// Test WebSocket
const ws = new WebSocket('ws://localhost:8642/ws');
ws.onerror = console.error;
```

**Soluții:**
- Verifică că portul 8642 este deschis
- Test cu alt WebSocket client
- Restart container

#### 5. 📁 Fișiere nu se salvează
```bash
# Verifică permisiuni
ls -la ./data/audios ./output

# Verifică space disk
df -h
```

**Soluții:**
- Corectează permisiunile: `chmod 777 ./data ./output`
- Eliberează spațiu pe disk
- Verifică mount-urile Docker

### Diagnostic Scripts

#### Health Check Complet:
```powershell
# Test toate componentele
function Test-MusicGPT {
    Write-Host "🔍 MusicGPT Diagnostic..." -ForegroundColor Yellow
    
    # Test 1: Container Status
    $container = docker ps --filter "name=musicgpt" --format "table {{.Status}}"
    Write-Host "Container: $container"
    
    # Test 2: Port Connectivity  
    $port = Test-NetConnection localhost -Port 8642 -WarningAction SilentlyContinue
    Write-Host "Port 8642: $($port.TcpTestSucceeded)"
    
    # Test 3: Web Interface
    try {
        $web = Invoke-WebRequest -Uri "http://localhost:8642" -TimeoutSec 5
        Write-Host "Web UI: ✅ Accessible"
    } catch {
        Write-Host "Web UI: ❌ Failed"
    }
    
    # Test 4: WebSocket Endpoint
    Write-Host "WebSocket: ws://localhost:8642/ws"
    
    # Test 5: Generated Files
    $files = Get-ChildItem "./data/audios" -ErrorAction SilentlyContinue
    Write-Host "Generated Files: $($files.Count)"
    
    Write-Host "✅ Diagnostic Complete"
}
```

#### Performance Monitor:
```bash
#!/bin/bash
# monitor.sh - Monitorizare continuă

while true; do
    echo "=== $(date) ==="
    
    # Container stats
    docker stats musicgpt --no-stream --format "table {{.CPUPerc}}\t{{.MemUsage}}\t{{.NetIO}}"
    
    # Audio files count
    echo "Audio files: $(ls ./data/audios/*.wav 2>/dev/null | wc -l)"
    
    # Recent logs
    docker logs musicgpt --tail 3 --since 1m
    
    echo "---"
    sleep 30
done
```

---

## 💡 Exemple Practice

### 1. 📱 Aplicație Web Simplă

#### HTML + JavaScript Client:
```html
<!DOCTYPE html>
<html>
<head>
    <title>MusicGPT Client</title>
    <style>
        body { font-family: Arial; margin: 40px; }
        .container { max-width: 600px; margin: 0 auto; }
        input, button { padding: 10px; margin: 5px; }
        #status { margin: 20px 0; padding: 10px; background: #f0f0f0; }
        audio { width: 100%; margin: 10px 0; }
    </style>
</head>
<body>
    <div class="container">
        <h1>🎵 MusicGPT Client</h1>
        
        <div>
            <input type="text" id="prompt" placeholder="Descrie muzica dorită..." style="width: 300px;">
            <input type="number" id="duration" value="15" min="5" max="30" style="width: 60px;">
            <button onclick="generateMusic()">Generează</button>
        </div>
        
        <div id="status">Gata pentru generare...</div>
        <audio id="player" controls style="display: none;"></audio>
        
        <div id="history"></div>
    </div>

    <script>
        let ws;
        let currentRequestId;
        
        function connectWebSocket() {
            ws = new WebSocket('ws://localhost:8642/ws');
            
            ws.onopen = () => {
                document.getElementById('status').innerHTML = '✅ Conectat la MusicGPT';
            };
            
            ws.onmessage = (event) => {
                const data = JSON.parse(event.data);
                handleResponse(data);
            };
            
            ws.onerror = (error) => {
                document.getElementById('status').innerHTML = '❌ Eroare conexiune WebSocket';
            };
            
            ws.onclose = () => {
                document.getElementById('status').innerHTML = '🔌 Reconectare...';
                setTimeout(connectWebSocket, 3000);
            };
        }
        
        function generateMusic() {
            const prompt = document.getElementById('prompt').value;
            const duration = parseInt(document.getElementById('duration').value);
            
            if (!prompt) {
                alert('Introdu o descriere pentru muzică!');
                return;
            }
            
            currentRequestId = crypto.randomUUID();
            const chatId = crypto.randomUUID();
            
            const request = {
                GenerateAudioNewChat: {
                    id: currentRequestId,
                    chat_id: chatId,
                    prompt: prompt,
                    secs: duration
                }
            };
            
            ws.send(JSON.stringify(request));
            document.getElementById('status').innerHTML = '🎵 Generez muzică...';
        }
        
        function handleResponse(data) {
            if (data.Generation) {
                const gen = data.Generation;
                
                switch (gen.status) {
                    case 'generating':
                        document.getElementById('status').innerHTML = 
                            `🔄 Generez... ${gen.progress || 0}%`;
                        break;
                        
                    case 'completed':
                        const audioUrl = `http://localhost:8642${gen.audio_url}`;
                        
                        document.getElementById('status').innerHTML = '✅ Muzică generată!';
                        
                        const player = document.getElementById('player');
                        player.src = audioUrl;
                        player.style.display = 'block';
                        
                        // Adaugă în istoric
                        addToHistory(gen, document.getElementById('prompt').value);
                        break;
                        
                    case 'failed':
                        document.getElementById('status').innerHTML = 
                            `❌ Eroare: ${gen.error || 'Necunoscut'}`;
                        break;
                }
            }
        }
        
        function addToHistory(generation, prompt) {
            const history = document.getElementById('history');
            const audioUrl = `http://localhost:8642${generation.audio_url}`;
            
            const item = document.createElement('div');
            item.style.cssText = 'border: 1px solid #ccc; padding: 10px; margin: 10px 0; border-radius: 5px;';
            item.innerHTML = `
                <strong>Prompt:</strong> ${prompt}<br>
                <strong>Durată:</strong> ${generation.duration || 'N/A'} secunde<br>
                <audio controls style="width: 100%; margin-top: 5px;">
                    <source src="${audioUrl}" type="audio/wav">
                </audio>
                <br>
                <a href="${audioUrl}" download="music_${generation.id}.wav">📥 Download</a>
            `;
            
            history.insertBefore(item, history.firstChild);
        }
        
        // Conectare automată la încărcare
        window.onload = connectWebSocket;
    </script>
</body>
</html>
```

### 2. 🐍 Python Script pentru Batch Generation

```python
#!/usr/bin/env python3
"""
MusicGPT Batch Generator
Generează multiple fișiere audio din lista de prompt-uri
"""

import asyncio
import websockets
import json
import uuid
import argparse
from pathlib import Path
import time

class MusicGPTClient:
    def __init__(self, url="ws://localhost:8642/ws"):
        self.url = url
        self.ws = None
        self.results = {}
        
    async def connect(self):
        """Conectare la WebSocket"""
        try:
            self.ws = await websockets.connect(self.url)
            print(f"✅ Conectat la {self.url}")
            return True
        except Exception as e:
            print(f"❌ Eroare conexiune: {e}")
            return False
    
    async def generate_music(self, prompt, duration=15):
        """Generează muzică pentru un prompt"""
        request_id = str(uuid.uuid4())
        chat_id = str(uuid.uuid4())
        
        request = {
            "GenerateAudioNewChat": {
                "id": request_id,
                "chat_id": chat_id, 
                "prompt": prompt,
                "secs": duration
            }
        }
        
        print(f"🎵 Generez: '{prompt}' ({duration}s)")
        await self.ws.send(json.dumps(request))
        
        # Așteaptă răspuns
        while True:
            response = await self.ws.recv()
            data = json.loads(response)
            
            if "Generation" in data:
                gen = data["Generation"]
                
                if gen.get("id") == request_id:
                    if gen["status"] == "completed":
                        print(f"✅ Completat: {gen['audio_url']}")
                        return {
                            "prompt": prompt,
                            "audio_url": gen["audio_url"],
                            "duration": gen.get("duration", duration),
                            "id": request_id
                        }
                    elif gen["status"] == "failed":
                        print(f"❌ Eșuat: {gen.get('error', 'Eroare necunoscută')}")
                        return None
                    elif gen["status"] == "generating":
                        progress = gen.get("progress", 0)
                        print(f"🔄 Progress: {progress}%")
    
    async def batch_generate(self, prompts_file, output_dir="./output"):
        """Generează muzică pentru o listă de prompt-uri"""
        
        # Citește prompt-urile
        with open(prompts_file, 'r', encoding='utf-8') as f:
            prompts = [line.strip() for line in f if line.strip()]
        
        print(f"📋 Procesez {len(prompts)} prompt-uri...")
        
        # Conectare
        if not await self.connect():
            return
        
        results = []
        
        # Procesează fiecare prompt
        for i, prompt in enumerate(prompts, 1):
            print(f"\n[{i}/{len(prompts)}] {prompt}")
            
            try:
                result = await self.generate_music(prompt)
                if result:
                    results.append(result)
                    
                # Pauză între generări
                if i < len(prompts):
                    print("⏱️ Pauză 2 secunde...")
                    await asyncio.sleep(2)
                    
            except Exception as e:
                print(f"❌ Eroare la prompt '{prompt}': {e}")
        
        # Salvează rezultatele
        results_file = Path(output_dir) / f"batch_results_{int(time.time())}.json"
        results_file.parent.mkdir(exist_ok=True)
        
        with open(results_file, 'w', encoding='utf-8') as f:
            json.dump(results, f, indent=2, ensure_ascii=False)
        
        print(f"\n📊 Rezultate salvate în: {results_file}")
        print(f"✅ Generat {len(results)} din {len(prompts)} fișiere")
        
        await self.ws.close()

def main():
    parser = argparse.ArgumentParser(description='MusicGPT Batch Generator')
    parser.add_argument('prompts', help='Fișier cu prompt-uri (unul pe linie)')
    parser.add_argument('--output', '-o', default='./output', help='Director output')
    parser.add_argument('--url', default='ws://localhost:8642/ws', help='URL WebSocket')
    
    args = parser.parse_args()
    
    client = MusicGPTClient(args.url)
    asyncio.run(client.batch_generate(args.prompts, args.output))

if __name__ == "__main__":
    main()
```

**Utilizare:**
```bash
# Creează fișier cu prompt-uri
echo "peaceful guitar melody
upbeat electronic dance
jazz piano solo
orchestral epic theme" > prompts.txt

# Rulează batch generation
python musicgpt_batch.py prompts.txt --output ./generated_music
```

### 3. 🔧 Node.js Integration pentru REST API

```javascript
// musicgpt-api.js - REST API wrapper pentru MusicGPT
const express = require('express');
const WebSocket = require('ws');
const { v4: uuidv4 } = require('uuid');
const cors = require('cors');

const app = express();
app.use(express.json());
app.use(cors());

const MUSICGPT_WS = 'ws://localhost:8642/ws';
const PORT = 3000;

class MusicGPTAPI {
    constructor() {
        this.activeRequests = new Map();
    }
    
    async generateMusic(prompt, duration = 15) {
        return new Promise((resolve, reject) => {
            const ws = new WebSocket(MUSICGPT_WS);
            const requestId = uuidv4();
            const chatId = uuidv4();
            
            // Timeout pentru cerere
            const timeout = setTimeout(() => {
                ws.close();
                reject(new Error('Timeout - generarea a depășit 120 secunde'));
            }, 120000);
            
            ws.on('open', () => {
                const request = {
                    GenerateAudioNewChat: {
                        id: requestId,
                        chat_id: chatId,
                        prompt: prompt,
                        secs: duration
                    }
                };
                
                ws.send(JSON.stringify(request));
            });
            
            ws.on('message', (data) => {
                try {
                    const response = JSON.parse(data);
                    
                    if (response.Generation && response.Generation.id === requestId) {
                        const gen = response.Generation;
                        
                        if (gen.status === 'completed') {
                            clearTimeout(timeout);
                            ws.close();
                            
                            resolve({
                                success: true,
                                audio_url: `http://localhost:8642${gen.audio_url}`,
                                duration: gen.duration,
                                id: requestId,
                                prompt: prompt
                            });
                        } else if (gen.status === 'failed') {
                            clearTimeout(timeout);
                            ws.close();
                            reject(new Error(gen.error || 'Generarea a eșuat'));
                        }
                        // Pentru 'generating' continuăm să așteptăm
                    }
                } catch (error) {
                    clearTimeout(timeout);
                    ws.close();
                    reject(error);
                }
            });
            
            ws.on('error', (error) => {
                clearTimeout(timeout);
                reject(error);
            });
        });
    }
}

const musicGPT = new MusicGPTAPI();

// REST API Endpoints

// POST /generate - Generează muzică
app.post('/generate', async (req, res) => {
    try {
        const { prompt, duration } = req.body;
        
        if (!prompt) {
            return res.status(400).json({
                error: 'Prompt este obligatoriu'
            });
        }
        
        const result = await musicGPT.generateMusic(prompt, duration);
        res.json(result);
        
    } catch (error) {
        res.status(500).json({
            error: error.message
        });
    }
});

// GET /health - Health check
app.get('/health', (req, res) => {
    res.json({
        status: 'OK',
        service: 'MusicGPT REST API',
        musicgpt_ws: MUSICGPT_WS
    });
});

// GET / - Documentație
app.get('/', (req, res) => {
    res.json({
        name: 'MusicGPT REST API',
        version: '1.0.0',
        endpoints: {
            'POST /generate': {
                description: 'Generează muzică din prompt text',
                body: {
                    prompt: 'string - Descrierea muzicii (obligatoriu)',
                    duration: 'number - Durata în secunde (5-30, default: 15)'
                },
                example: {
                    prompt: 'peaceful guitar melody',
                    duration: 20
                }
            },
            'GET /health': 'Health check'
        }
    });
});

app.listen(PORT, () => {
    console.log(`🎵 MusicGPT REST API pornit pe portul ${PORT}`);
    console.log(`📚 Documentație: http://localhost:${PORT}`);
    console.log(`🔗 Conectat la: ${MUSICGPT_WS}`);
});
```

**Utilizare REST API:**
```bash
# Test health
curl http://localhost:3000/health

# Generează muzică
curl -X POST http://localhost:3000/generate \
  -H "Content-Type: application/json" \
  -d '{"prompt": "upbeat jazz piano", "duration": 20}'
```

### 4. 🎯 Advanced n8n Workflow cu Error Handling

```json
{
  "name": "MusicGPT Production Workflow",
  "nodes": [
    {
      "parameters": {
        "path": "generate-music",
        "options": {}
      },
      "name": "Webhook Trigger",
      "type": "n8n-nodes-base.webhook"
    },
    {
      "parameters": {
        "jsCode": "// Validare și pregătire request\nconst input = $input.json;\n\n// Validări\nif (!input.prompt || input.prompt.trim() === '') {\n  throw new Error('Prompt-ul este obligatoriu');\n}\n\nif (input.duration && (input.duration < 5 || input.duration > 30)) {\n  throw new Error('Durata trebuie să fie între 5 și 30 secunde');\n}\n\n// Pregătire request\nconst request = {\n  GenerateAudioNewChat: {\n    id: require('crypto').randomUUID(),\n    chat_id: require('crypto').randomUUID(),\n    prompt: input.prompt.trim(),\n    secs: parseInt(input.duration) || 15\n  },\n  metadata: {\n    user_id: input.user_id || 'anonymous',\n    timestamp: new Date().toISOString(),\n    original_request: input\n  }\n};\n\nreturn [{ json: request }];"
      },
      "name": "Validate & Prepare",
      "type": "n8n-nodes-base.code"
    },
    {
      "parameters": {
        "jsCode": "// Enhanced WebSocket client cu retry și error handling\nconst WebSocket = require('ws');\n\nreturn new Promise((resolve, reject) => {\n  let ws;\n  let responseReceived = false;\n  let retryCount = 0;\n  const maxRetries = 3;\n  \n  function connect() {\n    ws = new WebSocket('ws://localhost:8642/ws');\n    \n    const timeout = setTimeout(() => {\n      if (!responseReceived) {\n        ws.close();\n        if (retryCount < maxRetries) {\n          retryCount++;\n          console.log(`Retry ${retryCount}/${maxRetries}`);\n          setTimeout(connect, 2000);\n        } else {\n          reject(new Error('Timeout după multiple încercări'));\n        }\n      }\n    }, 120000);\n    \n    ws.on('open', () => {\n      console.log('WebSocket conectat');\n      ws.send(JSON.stringify($input.json.GenerateAudioNewChat));\n    });\n    \n    ws.on('message', (data) => {\n      try {\n        const response = JSON.parse(data.toString());\n        \n        if (response.Generation) {\n          const gen = response.Generation;\n          \n          if (gen.status === 'completed') {\n            responseReceived = true;\n            clearTimeout(timeout);\n            \n            resolve([{\n              json: {\n                success: true,\n                audio_url: `http://localhost:8642${gen.audio_url}`,\n                generation_id: gen.id,\n                duration: gen.duration,\n                metadata: $input.json.metadata,\n                generated_at: new Date().toISOString()\n              }\n            }]);\n            \n            ws.close();\n          } else if (gen.status === 'failed') {\n            responseReceived = true;\n            clearTimeout(timeout);\n            reject(new Error(gen.error || 'Generarea a eșuat'));\n            ws.close();\n          }\n        }\n      } catch (error) {\n        console.error('Error parsing response:', error);\n      }\n    });\n    \n    ws.on('error', (error) => {\n      console.error('WebSocket error:', error);\n      if (retryCount < maxRetries) {\n        retryCount++;\n        setTimeout(connect, 2000);\n      } else {\n        clearTimeout(timeout);\n        reject(error);\n      }\n    });\n    \n    ws.on('close', () => {\n      if (!responseReceived && retryCount < maxRetries) {\n        retryCount++;\n        setTimeout(connect, 2000);\n      }\n    });\n  }\n  \n  connect();\n});"
      },
      "name": "Generate Music (Enhanced)",
      "type": "n8n-nodes-base.code"
    },
    {
      "parameters": {
        "conditions": {\n          \"conditions\": [\n            {\n              \"leftValue\": \"={{ $json.success }}\",\n              \"rightValue\": true,\n              \"operator\": \"equal\"\n            }\n          ]\n        }
      },
      "name": "Check Success",
      "type": "n8n-nodes-base.if"
    },
    {
      "parameters": {
        "jsCode": "// Log success și pregătire răspuns\nconst result = $input.json;\n\n// Log pentru monitorizare\nconsole.log(`Music generated successfully:`, {\n  prompt: result.metadata.original_request.prompt,\n  duration: result.duration,\n  audio_url: result.audio_url,\n  user_id: result.metadata.user_id\n});\n\n// Răspuns formatat\nreturn [{\n  json: {\n    status: 'success',\n    message: 'Muzică generată cu succes',\n    data: {\n      audio_url: result.audio_url,\n      duration: result.duration,\n      prompt: result.metadata.original_request.prompt,\n      generated_at: result.generated_at\n    },\n    download_url: result.audio_url,\n    metadata: {\n      generation_id: result.generation_id,\n      user_id: result.metadata.user_id,\n      processing_time: new Date() - new Date(result.metadata.timestamp)\n    }\n  }\n}];"
      },
      "name": "Format Success Response",
      "type": "n8n-nodes-base.code"
    },
    {
      "parameters": {
        "respondWith": "json",\n        \"responseBody\": \"={{ $json }}\"\n      },
      "name": "Success Response",
      "type": "n8n-nodes-base.respondToWebhook"
    },
    {
      "parameters": {
        "jsCode": "// Error handling și logging\nconst error = $('Generate Music (Enhanced)').error || 'Eroare necunoscută';\nconst metadata = $('Validate & Prepare').json.metadata;\n\n// Log error pentru monitorizare\nconsole.error('Music generation failed:', {\n  error: error,\n  prompt: metadata.original_request.prompt,\n  user_id: metadata.user_id,\n  timestamp: metadata.timestamp\n});\n\n// Răspuns de eroare formatat\nreturn [{\n  json: {\n    status: 'error',\n    message: 'Generarea muzicii a eșuat',\n    error: error,\n    prompt: metadata.original_request.prompt,\n    timestamp: new Date().toISOString(),\n    support_info: {\n      user_id: metadata.user_id,\n      request_id: metadata.original_request.id || 'unknown'\n    }\n  }\n}];"
      },
      "name": "Format Error Response",
      "type": "n8n-nodes-base.code"
    },
    {
      "parameters": {
        "respondWith": "json",\n        \"responseBody\": \"={{ $json }}\",\n        \"options\": {\n          \"responseCode\": 500\n        }\n      },
      "name": "Error Response",
      "type": "n8n-nodes-base.respondToWebhook"
    }\n  ],\n  \"connections\": {\n    \"Webhook Trigger\": {\n      \"main\": [[\n        {\n          \"node\": \"Validate & Prepare\",\n          \"type\": \"main\",\n          \"index\": 0\n        }\n      ]]\n    },\n    \"Validate & Prepare\": {\n      \"main\": [[\n        {\n          \"node\": \"Generate Music (Enhanced)\",\n          \"type\": \"main\",\n          \"index\": 0\n        }\n      ]]\n    },\n    \"Generate Music (Enhanced)\": {\n      \"main\": [[\n        {\n          \"node\": \"Check Success\",\n          \"type\": \"main\",\n          \"index\": 0\n        }\n      ]]\n    },\n    \"Check Success\": {\n      \"main\": [\n        [\n          {\n            \"node\": \"Format Success Response\",\n            \"type\": \"main\",\n            \"index\": 0\n          }\n        ],\n        [\n          {\n            \"node\": \"Format Error Response\",\n            \"type\": \"main\",\n            \"index\": 0\n          }\n        ]\n      ]\n    },\n    \"Format Success Response\": {\n      \"main\": [[\n        {\n          \"node\": \"Success Response\",\n          \"type\": \"main\",\n          \"index\": 0\n        }\n      ]]\n    },\n    \"Format Error Response\": {\n      \"main\": [[\n        {\n          \"node\": \"Error Response\",\n          \"type\": \"main\",\n          \"index\": 0\n        }\n      ]]\n    }\n  }\n}\n```

---

## 🎵 Format Audio: WAV de Înaltă Calitate

### Format Standard: WAV
MusicGPT generează **exclusiv fișiere WAV** (32kHz, 32-bit float, mono) pentru calitate audio optimă:

**✅ Avantaje WAV:**
- **Calitate maximă** - Fără compresie, păstrează toate detaliile audio
- **Compatibilitate universală** - Suportat de toate playerele și DAW-urile
- **Procesare profesională** - Standard în industria audio
- **Fidelitate perfectă** - Ideal pentru editare și mastering ulterior

**📊 Specificații Tehnice:**
- **Sample Rate**: 32kHz
- **Bit Depth**: 32-bit float
- **Channels**: Mono
- **Dimensiune**: ~1.2MB pentru 10 secunde
- **Codec**: PCM (fără compresie)

### 🔧 Post-procesare Opțională
Pentru utilizatori avansați care au nevoie de alte formate:

```powershell
# Conversie cu FFmpeg (opțional)
ffmpeg -i generated.wav output.mp3    # Pentru sharing rapid
ffmpeg -i generated.wav output.flac   # Pentru arhivare lossless
```

**💡 Recomandare:** Păstrează fișierele WAV pentru calitate maximă. Conversiile în MP3/M4A sunt indicate doar pentru sharing rapid pe platforme cu limitări de dimensiune.

---

## 🎯 Integrare Completă Finalizată

## ✅ Status Final

**TOATE SERVICIILE SUNT FUNCȚIONALE ȘI INTEGRATE!**

### 🔧 Servicii Active
- ✅ **MusicGPT Container**: `gabotechs/musicgpt:latest` pe port 8642
- ✅ **API Wrapper Async**: Node.js pe port 8643
- ✅ **WebSocket Connection**: Comunicare directă MusicGPT ↔ API Wrapper
- ✅ **HTTP REST API**: Endpoint-uri pentru generare și polling
- ✅ **Audio Download**: Proxy și descărcare directă

### 🎵 Capacități Demonstrare
- ✅ **Generare Audio**: Prompt → Audio WAV (5-30 secunde)
- ✅ **Progress Tracking**: Real-time progress updates (0-100%)
- ✅ **Async Processing**: Non-blocking requests cu polling
- ✅ **File Management**: Salvare automată în `data/audios/`
- ✅ **Download Integration**: HTTP access la fișierele generate

## 🌐 API Wrapper Async Endpoints

### Generare Audio
```bash
POST http://localhost:8643/api/generate
Content-Type: application/json

{
  "prompt": "relaxing ambient music",
  "duration": 10,
  "temperature": 1.0,
  "top_k": 250,
  "top_p": 0.0
}
```

**Response:**
```json
{
  "success": true,
  "requestId": "uuid",
  "status": "started",
  "statusUrl": "http://localhost:8643/api/status/uuid",
  "message": "Audio generation started. Use statusUrl to check progress."
}
```

### Status Polling
```bash
GET http://localhost:8643/api/status/{requestId}
```

**Response (Generating):**
```json
{
  "requestId": "uuid",
  "status": "generating",
  "prompt": "relaxing ambient music",
  "duration": 10,
  "progress": 45,
  "startTime": "2025-06-17T14:23:46.166Z"
}
```

**Response (Completed):**
```json
{
  "requestId": "uuid",
  "status": "completed",
  "prompt": "relaxing ambient music",
  "duration": 10,
  "progress": 100,
  "startTime": "2025-06-17T14:23:46.166Z",
  "audioFile": "uuid.wav",
  "audioUrl": "/api/audios/uuid.wav",
  "completedAt": "2025-06-17T14:24:20.332Z"
}
```

### Audio Download
```bash
GET http://localhost:8643/api/audios/{filename}
```

### Health Check
```bash
GET http://localhost:8643/health
```

## 📊 n8n Workflow Final

Folosește workflow-ul `n8n-workflow-async-complete.json` care include:

1. **Start Generation**: POST către `/api/generate`
2. **Extract Request Info**: Extrage requestId și statusUrl
3. **Initial Wait**: Așteaptă 5 secunde pentru începerea procesării
4. **Status Polling Loop**: Verifică statusul la fiecare 3 secunde
5. **Completion Check**: Verifică dacă status = "completed"
6. **Audio Download**: Descarcă fișierul audio final
7. **Success Result**: Returnează informații complete despre fișierul generat

### Import în n8n
1. Deschide n8n
2. Click "Import" → "From File"
3. Selectează `n8n-workflow-async-complete.json`
4. Click "Import"
5. Salvează workflow-ul
6. Click "Test workflow"

## 🚀 Test Rapid Complete

```powershell
# Test complet cu PowerShell
.\test-complete-integration.ps1
```

Sau test manual:

```powershell
# 1. Începe generarea
$body = @{
    prompt = "happy upbeat music"
    duration = 5
} | ConvertTo-Json

$response = Invoke-RestMethod -Uri "http://localhost:8643/api/generate" -Method POST -Body $body -ContentType "application/json"
$requestId = $response.requestId

# 2. Polling pentru completare
do {
    Start-Sleep -Seconds 3
    $status = Invoke-RestMethod -Uri "http://localhost:8643/api/status/$requestId"
    Write-Host "Progress: $($status.progress)% - Status: $($status.status)"
} while ($status.status -eq "generating")

# 3. Download audio (dacă completat)
if ($status.status -eq "completed") {
    $downloadUrl = "http://localhost:8643$($status.audioUrl)"
    Invoke-WebRequest -Uri $downloadUrl -OutFile "my-audio.wav"
    Write-Host "✅ Audio saved as my-audio.wav"
}
```

## 📁 Structura Finală Proiect

```
d:\Projects\MusicGpt\
├── 🐳 docker-compose.yml          # Container MusicGPT
├── 🔧 manage.ps1                  # Script management
├── 🎵 musicgpt-api-wrapper-async.js # API Wrapper Async
├── 📊 test-complete-integration.ps1 # Test complet
├── 📋 n8n-workflow-async-complete.json # Workflow n8n final
├── 📖 MUSICGPT_COMPLETE_GUIDE.md  # Acest ghid
├── 📁 data/
│   └── 📁 audios/                 # Fișiere audio generate
│       ├── uuid1.wav
│       ├── uuid2.wav
│       └── ...
└── 📁 musicgpt_local/            # Repository GitHub
    └── ... (toate fișierele de mai sus)
```

## 🎯 Rezultate Finale

**INTEGRARE 100% FUNCȚIONALĂ!**

✅ **MusicGPT Local**: Instalat și configurat  
✅ **Docker Container**: Rulează cu GPU/CPU support  
✅ **API Wrapper Async**: Implementat și testat  
✅ **n8n Integration**: Workflow complet funcțional  
✅ **HTTP REST API**: Endpoint-uri complete  
✅ **WebSocket Communication**: Real-time updates  
✅ **Audio Generation**: Prompt-to-audio cu succes  
✅ **File Management**: Salvare și descărcare  
✅ **Progress Tracking**: Real-time progress monitoring  
✅ **Error Handling**: Timeout și error management  
✅ **GitHub Repository**: Publicat și documentat  

## 🔗 Legături Utile

- **GitHub Repository**: https://github.com/CioravaBogdan/musicgpt_local
- **MusicGPT Original**: https://github.com/gabotechs/MusicGPT
- **n8n Documentation**: https://docs.n8n.io
- **Docker Hub**: https://hub.docker.com/r/gabotechs/musicgpt

---

**🎉 PROIECT COMPLET FINALIZAT!**

Toate cerințele inițiale au fost îndeplinite:
- ✅ Instalare și configurare MusicGPT local
- ✅ Rulare în Docker (GPU/CPU)
- ✅ Integrare completă cu n8n
- ✅ API REST pentru generare audio
- ✅ Workflow-uri funcționale
- ✅ Documentație completă
- ✅ Management scripts
- ✅ Test și troubleshooting
- ✅ GitHub repository setup

**Ready for production use! 🚀**

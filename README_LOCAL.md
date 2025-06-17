# 🎵 MusicGPT Local - Complete Setup

**Status: ✅ FUNCȚIONAL COMPLET** | **Audio Output: WAV 32kHz** | **Docker Ready**

Implementare completă MusicGPT local cu API wrapper async și integrare n8n pentru generare audio automatizată.

## 🚀 Quick Start

```powershell
# 1. Clone repository
git clone https://github.com/CioravaBogdan/musicgpt_local.git
cd musicgpt_local

# 2. Creează directoarele necesare
mkdir data, output -Force

# 3. Start serviciile
docker-compose up -d

# 4. Verifică statusul
.\manage.ps1 -status

# 5. Testează generarea
.\test-complete-integration.ps1 -Prompt "jazz piano solo"
```

## 📋 Componente Principale

- **🎼 MusicGPT Core** - Port 8642 (WebUI + WebSocket)
- **🔗 API Wrapper** - Port 8643 (REST API async)
- **📚 Documentație** - `MUSICGPT_COMPLETE_GUIDE.md`
- **🔧 Management** - `manage.ps1` (start/stop/logs/test)
- **🧪 Testing** - Scripts PowerShell pentru validare

## 🎯 Endpoints Funcționale

### MusicGPT Direct
- **WebUI**: http://localhost:8642
- **WebSocket**: ws://localhost:8642/ws
- **Files**: http://localhost:8642/files/audios/{id}.wav

### API Wrapper
- **Generate**: POST http://localhost:8643/api/generate
- **Status**: GET http://localhost:8643/api/status/{requestId}
- **Download**: GET http://localhost:8643/api/audios/{filename}
- **Health**: GET http://localhost:8643/health

## 🎵 Format Audio

**Specificații WAV:**
- Sample Rate: 32kHz
- Bit Depth: 32-bit float
- Channels: Mono
- Dimensiune: ~1.2MB pentru 10 secunde
- Calitate: Lossless, compatibil universal

## 🔧 Integrare n8n

### Workflow-uri Incluse:
- `n8n-workflow-docker-async.json` - Async cu polling
- `n8n-workflow-docker-ai-content.json` - Input AI structurat  
- `n8n-workflow-ai-content-to-audio.json` - Pipeline complet

### Configurare n8n:
```json
{
  "method": "POST",
  "url": "http://host.docker.internal:8643/api/generate",
  "body": {
    "prompt": "{{ $json.prompt }}",
    "duration": 10
  }
}
```

## 🧪 Testing & Validare

### Scripts Disponibile:
```powershell
# Test complet end-to-end
.\test-complete-integration.ps1

# Test pipeline AI structurat
.\test-ai-content-pipeline.ps1

# Test simplu cu prompt custom
.\test-simple-pipeline.ps1 -Prompt "ambient space music"
```

### Management Rapid:
```powershell
# Start toate serviciile
.\manage.ps1 -start

# Verifică logs
.\manage.ps1 -logs

# Test health
.\manage.ps1 -test

# Stop toate
.\manage.ps1 -stop
```

## 🔧 Fix Major Aplicat

**Problema**: Fișiere audio corupte (263KB HTML)
**Soluție**: Corectat endpoint `/api/audios/` → `/files/audios/`
**Rezultat**: Fișiere WAV complete 3-4MB ✅

## 💾 Cerințe Sistem

- **Docker Desktop** cu support containers
- **PowerShell 5.1+** pentru scripturi management
- **8GB RAM** minim (16GB recomandat)
- **GPU NVIDIA** (opțional, pentru performanță)
- **Porturi disponibile**: 8642, 8643

## 📖 Documentație Completă

Consultă `MUSICGPT_COMPLETE_GUIDE.md` pentru:
- Setup detaliat pas cu pas
- Troubleshooting și debugging
- Configurări avansate
- Integrări cu alte sisteme

## 🐛 Troubleshooting

### Probleme Comune:
1. **Port ocupat**: Modifică porturile în `docker-compose.yml`
2. **GPU nu detectat**: Elimină `--gpus all` din compose
3. **Fișiere corupte**: Asigură-te că folosești API wrapper-ul fix-uit
4. **N8N connection refused**: Folosește `host.docker.internal:8643`

### Logs Utile:
```powershell
# Logs MusicGPT
docker logs musicgpt

# Logs API Wrapper  
docker logs musicgpt-api-wrapper

# Verifică toate serviciile
docker ps
```

## 🤝 Contribuții

Pull requests și issues sunt binevenite! Pentru schimbări majore, te rog să deschizi mai întâi o issue pentru discuție.

## 📄 License

Acest proiect este licențiat sub MIT License - vezi `LICENSE` pentru detalii.

---

**🎯 Ready for Production** | **🔧 Fully Tested** | **📚 Well Documented**

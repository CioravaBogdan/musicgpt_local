# MusicGPT - Modalități de Acces și Integrare

## Status Instalare: ✅ COMPLET

MusicGPT este instalat și funcțional pe portul **8642**.

## Modalități de Acces

### 1. Interfață Web (Browser)
- **URL**: http://localhost:8642
- **Descriere**: Interfață web completă pentru generare interactivă de muzică
- **Utilizare**: Deschide în browser pentru acces manual

### 2. WebSocket API (Pentru n8n și alte integrări)

#### Endpoint Principal
```
ws://localhost:8642/ws
```

#### Structura Mesajelor WebSocket:

**Pentru generare muzică nouă:**
```json
{
  "GenerateAudioNewChat": {
    "id": "uuid-aici",
    "chat_id": "uuid-aici", 
    "prompt": "acoustic guitar melody, peaceful",
    "secs": 30
  }
}
```

**Pentru generare în chat existent:**
```json
{
  "GenerateAudio": {
    "id": "uuid-aici",
    "chat_id": "uuid-existent",
    "prompt": "continuation of previous melody",
    "secs": 30
  }
}
```

#### Răspunsuri WebSocket:
```json
{
  "Generation": {
    "id": "uuid",
    "status": "completed",
    "audio_url": "/files/output/generated_123.wav"
  }
}
```

#### Exemple de utilizare JavaScript:

```javascript
const ws = new WebSocket('ws://localhost:8642/ws');

ws.onopen = () => {
  const request = {
    "GenerateAudioNewChat": {
      "id": crypto.randomUUID(),
      "chat_id": crypto.randomUUID(),
      "prompt": "peaceful piano music",
      "secs": 15
    }
  };
  ws.send(JSON.stringify(request));
};

ws.onmessage = (event) => {
  const response = JSON.parse(event.data);
  if (response.Generation && response.Generation.audio_url) {
    console.log('Music generated:', response.Generation.audio_url);
  }
};
```

### 3. Docker Command Direct (Pentru rulări unice - LIMITATĂ)

**ATENȚIE**: Comanda directă Docker are limitări de sintaxă cu spațiile în prompt.

Sintaxa corectă (prompt simplu):
```bash
docker run --rm -v "D:/Projects/MusicGpt/output:/app/output" gabotechs/musicgpt:latest musicgpt simple_prompt --secs 10 --output /app/output/music.wav --no-playback
```

Opțiuni disponibile:
- `--secs 10` - Durata în secunde (max 30)
- `--output /path/file.wav` - Calea de ieșire
- `--no-playback` - Nu reda muzica
- `--gpu` - Folosește GPU (experimental)
- `--model small` - Modelul de folosit (small, medium, large)

**RECOMANDARE**: Pentru n8n, folosește metoda WebSocket sau containerul care rulează deja.

## Integrare cu n8n

### Metodă 1: Execute Command Node (Pentru integrări simple)

**ATENȚIE**: Docker command are limitări cu spațiile în prompt. Se recomandă WebSocket pentru prompturi complexe.

1. **Tip Node**: Execute Command  
2. **Command**: docker
3. **Arguments** (pentru prompturi simple):
```
run --rm -v D:/Projects/MusicGpt/output:/app/output gabotechs/musicgpt:latest musicgpt simple_prompt --secs {{ $json.duration || 30 }} --output /app/output/music_{{ $now.format('YYYY-MM-DD_HH-mm-ss') }}.wav --no-playback
```

### Metodă 2: WebSocket Node (Avansată)

1. **Tip Node**: WebSocket
2. **URL**: `ws://localhost:8642/ws`
3. **Message**:
```json
{
  "GenerateAudioNewChat": {
    "id": "{{ $generateUuid() }}",
    "chat_id": "{{ $generateUuid() }}",
    "prompt": "{{ $json.prompt }}",
    "secs": {{ $json.duration || 30 }}
  }
}
```

### Metodă 3: Function Node + WebSocket (Completă)

1. **Function Node** pentru pregătire:
```javascript
const WebSocket = require('ws');

return new Promise((resolve, reject) => {
  const ws = new WebSocket('ws://localhost:8642/ws');
  
  ws.on('open', () => {
    const request = {
      "GenerateAudioNewChat": {
        "id": require('crypto').randomUUID(),
        "chat_id": require('crypto').randomUUID(),
        "prompt": $input.json.prompt,
        "secs": $input.json.duration || 30
      }
    };
    ws.send(JSON.stringify(request));
  });
  
  ws.on('message', (data) => {
    const response = JSON.parse(data);
    if (response.Generation && response.Generation.status === 'completed') {
      resolve([{
        json: {
          status: 'success',
          audio_url: `http://localhost:8642${response.Generation.audio_url}`,
          metadata: response.Generation
        }
      }]);
      ws.close();
    }
  });
  
  ws.on('error', reject);
  setTimeout(() => reject(new Error('Timeout')), 120000);
});
```

## Configurare Rețea pentru n8n

### Opțiunea 1: Host Network (Actuală)
- MusicGPT: `localhost:8642`
- n8n: `localhost:5678`
- **Avantaj**: Simplu, fără configurări suplimentare
- **Dezavantaj**: Limitare la localhost

### Opțiunea 2: Docker Network Comună

Pentru a conecta MusicGPT la rețeaua n8n:

```bash
# Oprește MusicGPT
docker-compose -f d:\Projects\MusicGpt\docker-compose.yml down

# Modifică docker-compose.yml să folosească rețeaua n8n
# Apoi repornește
docker-compose -f d:\Projects\MusicGpt\docker-compose.yml up -d
```

În n8n, folosește: `http://musicgpt:8642/api/generate`

## Management MusicGPT

Folosește scriptul PowerShell pentru management rapid:

```powershell
# Pornire
.\manage.ps1 start

# Oprire
.\manage.ps1 stop

# Restart
.\manage.ps1 restart

# Logs
.\manage.ps1 logs

# Status
.\manage.ps1 status

# Test API
.\manage.ps1 test
```

## Parametri WebSocket Detaliați

### Mesaje de intrare (Inbound):

1. **GenerateAudioNewChat** - Creează chat nou și generează muzică:
```json
{
  "GenerateAudioNewChat": {
    "id": "uuid - ID unic pentru această generare",
    "chat_id": "uuid - ID unic pentru chat nou",
    "prompt": "string - Descrierea muzicii dorite",
    "secs": "number - Durata în secunde (max 30)"
  }
}
```

2. **GenerateAudio** - Generează în chat existent:
```json
{
  "GenerateAudio": {
    "id": "uuid - ID unic pentru această generare", 
    "chat_id": "uuid - ID chat existent",
    "prompt": "string - Descrierea muzicii",
    "secs": "number - Durata în secunde"
  }
}
```

3. **AbortGeneration** - Anulează generarea:
```json
{
  "AbortGeneration": {
    "id": "uuid - ID generarea de anulat",
    "chat_id": "uuid - ID chat"
  }
}
```

### Mesaje de ieșire (Outbound):

1. **Generation** - Status generare:
```json
{
  "Generation": {
    "id": "string",
    "status": "pending|processing|completed|failed",
    "audio_url": "/files/output/generated_123.wav",
    "error": "mesaj eroare (dacă există)"
  }
}
```

2. **Info** - Informații sistem:
```json
{
  "Info": {
    "model": "musicgen-small",
    "device": "cuda"
  }
}
```

### URL-uri pentru fișiere generate:
- Fișierele sunt accesibile la: `http://localhost:8642/files/output/numele_fisierului.wav`
- Exemplu complet: `http://localhost:8642/files/output/generated_2024-12-17_10-30-45.wav`

## Troubleshooting

### Container nu pornește:
```bash
docker logs musicgpt
```

### Port conflict:
```bash
netstat -an | findstr :8642
```

### API nu răspunde:
```bash
curl -I http://localhost:8642
```

### Verificare modele descărcate:
```bash
docker exec musicgpt ls -la /app/models/
```

---

**Status**: ✅ Funcțional
**Port**: 8642
**API**: http://localhost:8642/api/generate
**UI**: http://localhost:8642
**Docker Network**: bridge (local)

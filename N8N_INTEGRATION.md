# MusicGPT Integration Guide pentru n8n

## Setup Rapid

### 1. Pornire MusicGPT
```powershell
# Cu GPU (recomandat)
docker-compose up -d musicgpt

# SAU cu CPU (backup)
docker-compose --profile cpu-only up -d musicgpt-cpu
```

### 2. Verificare Status
- UI: http://localhost:8642
- Health: http://localhost:8642/health

### 3. Integrarea în n8n

#### Metoda 1: Docker Run pentru Generare Unică (cea pe care o vrei)
```javascript
// Nod "Generează Muzică cu MusicGPT" în n8n
const musicPrompt = $json.message.content;

// Pregătește prompt-ul pentru MusicGPT
const promptEnglish = `Create a ${musicPrompt.mood} children's instrumental song, 30 seconds, ${musicPrompt.instruments.join(', ')}`;

// Generează numele fișierului
const filename = `song_${Date.now()}`;
const outputPath = `/tmp/music/${filename}.wav`;

// Comanda Docker pentru generarea muzicii
const dockerCommand = `docker run --rm -v /tmp/music:/output gabotechs/musicgpt --model small "${promptEnglish}" --output /output/${filename}.wav`;

console.log('🎵 Generez muzică cu prompt:', promptEnglish);

return [{
  json: {
    command: dockerCommand,
    prompt: promptEnglish,
    outputPath: outputPath,
    filename: filename,
    duration: 30,
    model: 'small' // Opțiuni: 'small', 'medium', 'large'
  }
}];
```

#### Metoda 2: API Call la serviciul persistent
```javascript
// Alternativă: HTTP Request la serviciul MusicGPT care rulează
const musicPrompt = $json.message.content;
const promptEnglish = `Create a ${musicPrompt.mood} children's instrumental song, 30 seconds, ${musicPrompt.instruments.join(', ')}`;

// HTTP Request Node configuration:
{
  "method": "POST",
  "url": "http://musicgpt:8642/api/generate", // sau localhost:8642 dacă n8n nu e în Docker
  "headers": {
    "Content-Type": "application/json"
  },
  "body": {
    "prompt": promptEnglish,
    "duration": 30,
    "model": "small"
  }
}
```

### 4. Execute Command Node pentru Docker
```json
{
  "command": "sh",
  "args": [
    "-c",
    "{{ $json.command }}"
  ]
}
```

### 5. Exemplu de Workflow Complet n8n
```javascript
// Nod 1: Generează prompt
const mood = "happy";
const instruments = ["piano", "guitar"];
const promptEnglish = `Create a ${mood} children's instrumental song, 30 seconds, ${instruments.join(', ')}`;

// Nod 2: Generează muzică
const filename = `song_${Date.now()}`;
const dockerCommand = `docker run --rm -v /tmp/music:/output gabotechs/musicgpt --model small "${promptEnglish}" --output /output/${filename}.wav --duration 30`;

// Nod 3: Execute Command
// Folosește dockerCommand din pasul anterior

// Nod 4: Verifică output
const outputPath = `/tmp/music/${filename}.wav`;
// Verifică dacă fișierul există și returnează path-ul
```

## Comenzi Utile

### Managementul containerului
```powershell
# Start
docker-compose up -d

# Stop
docker-compose down

# Logs
docker-compose logs -f musicgpt

# Update la imaginea latest
docker-compose pull && docker-compose up -d
```

### Testare din terminal
```powershell
# Test generare muzică direct
docker run --rm -v ${PWD}/output:/output gabotechs/musicgpt --model small "Create a happy children's song" --output /output/test.wav

# Test cu GPU
docker run --rm --gpus all -v ${PWD}/output:/output gabotechs/musicgpt --gpu --model small "Create a relaxing piano melody" --output /output/test_gpu.wav
```

## Modele Disponibile
- `small`: Rapid, calitate OK (recomandat pentru dezvoltare)
- `medium`: Balansat între viteză și calitate
- `large`: Cea mai bună calitate, cel mai lent

## Troubleshooting
1. **Nu găsește GPU**: Folosește versiunea CPU cu `--profile cpu-only`
2. **Port ocupat**: Schimbă portul în docker-compose.yml
3. **Memorie insuficientă**: Folosește modelul 'small'
4. **n8n nu se conectează**: Verifică că sunt în aceeași rețea Docker

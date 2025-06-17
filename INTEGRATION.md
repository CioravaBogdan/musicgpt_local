# MusicGPT - Integrare cu n8n

Acest proiect configurează MusicGPT pentru a rula în Docker și a fi integrat cu n8n pentru generarea automată de muzică.

## 🚀 Instalare și Rulare

### 1. Build și Start Docker Container

```bash
# Build și start cu GPU (recomandat)
docker-compose up --build -d

# SAU pentru CPU only
docker-compose --profile cpu-only up --build -d

# Verifică statusul
docker-compose ps
```

### 2. Verificare Funcționare

- **UI Web**: http://localhost:8642
- **API Health**: http://localhost:8642/health
- **Logs**: `docker-compose logs -f musicgpt`

### 3. Oprire

```bash
docker-compose down
```

## 🔗 Integrare cu n8n

### API Endpoints pentru n8n

MusicGPT expune un API REST pe portul `8642` pe care îl poți folosi în n8n:

#### 1. Generare muzică via HTTP Request
```http
POST http://localhost:8642/api/generate
Content-Type: application/json

{
  "prompt": "Create a relaxing lofi track with piano",
  "duration": 10,
  "model": "small"
}
```

#### 2. Verificare status
```http
GET http://localhost:8642/health
```

### Exemplu Workflow n8n

1. **HTTP Request Node**:
   - Method: POST
   - URL: `http://musicgpt:8642/api/generate`
   - Body:
     ```json
     {
       "prompt": "{{ $json.music_prompt }}",
       "duration": 15,
       "model": "small"
     }
     ```

2. **Wait Node**: Așteaptă generarea (2-5 minute)

3. **Download Audio**: Descarcă fișierul generat

## 📁 Structura Fișierelor

```
/data/          # Modele AI și configurări (persistent)
/output/        # Fișiere audio generate
/logs/          # Log-uri aplicație
```

## 🛠️ Configurări Avansate

### Variabile de Mediu

- `RUST_LOG=debug` - Pentru log-uri detaliate
- `NVIDIA_VISIBLE_DEVICES=all` - Pentru toate GPU-urile
- `MUSICGPT_MODEL=medium` - Model implicit

### Modele Disponibile

- `small` - Cel mai rapid, calitate bună (512MB)
- `medium` - Echilibru între viteză și calitate (1.5GB)
- `large` - Cea mai bună calitate, cel mai lent (3.3GB)

### Performance Tips

1. **GPU vs CPU**: GPU este de 10-50x mai rapid
2. **Memorie**: Asigură-te că ai suficientă RAM (4GB+ pentru medium)
3. **Storage**: Primul run descarcă modelele (1-3GB)

## 🔧 Troubleshooting

### Container nu pornește
```bash
# Verifică logs
docker-compose logs musicgpt

# Rebuild clean
docker-compose down -v
docker system prune -f
docker-compose up --build
```

### Out of Memory
```bash
# Folosește modelul mai mic
docker-compose exec musicgpt musicgpt --model small "test prompt"
```

### GPU nu funcționează
```bash
# Verifică NVIDIA Docker support
docker run --gpus all nvidia/cuda:12.0-base-ubuntu20.04 nvidia-smi

# Fallback la CPU
docker-compose --profile cpu-only up
```

## 📊 Monitoring

### Verificare Health
```bash
curl http://localhost:8642/health
```

### Verificare Resurse
```bash
docker stats musicgpt
```

### Logs în timp real
```bash
docker-compose logs -f
```

## 🔐 Securitate

Pentru producție, adaugă:
- Reverse proxy (nginx/traefik)
- Rate limiting
- Authentication
- HTTPS

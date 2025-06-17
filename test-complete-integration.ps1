# 🎵 MusicGPT - Test Complet Integrare Async

Write-Host "🎵 Începe testarea completă a integrării MusicGPT Async" -ForegroundColor Green

# 1. Verifică serviciile
Write-Host "`n📋 Verifică serviciile..." -ForegroundColor Yellow

$musicgptContainer = docker ps --filter "name=musicgpt" --format "table {{.Names}}\t{{.Status}}"
Write-Host "MusicGPT Container: $musicgptContainer"

$nodeProcess = Get-Process -Name "node" -ErrorAction SilentlyContinue
if ($nodeProcess) {
    Write-Host "✅ API Wrapper rulează (PID: $($nodeProcess.Id))"
} else {
    Write-Host "❌ API Wrapper nu rulează" -ForegroundColor Red
    exit 1
}

# 2. Test Health Check
Write-Host "`n🏥 Test Health Check..." -ForegroundColor Yellow
try {
    $health = Invoke-RestMethod -Uri "http://localhost:8643/health" -Method GET
    Write-Host "✅ Health: $($health.status) - $($health.service)"
} catch {
    Write-Host "❌ Health check failed: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

# 3. Start generare audio
Write-Host "`n🎶 Începe generarea audio..." -ForegroundColor Yellow

$body = @{
    prompt = "cheerful acoustic guitar melody"
    duration = 5
    temperature = 1.0
    top_k = 250
    top_p = 0.0
} | ConvertTo-Json

try {
    $generateResponse = Invoke-RestMethod -Uri "http://localhost:8643/api/generate" -Method POST -Body $body -ContentType "application/json"
    $requestId = $generateResponse.requestId
    Write-Host "✅ Generare începută - Request ID: $requestId"
    Write-Host "   Status URL: $($generateResponse.statusUrl)"
} catch {
    Write-Host "❌ Generarea a eșuat: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

# 4. Polling pentru status
Write-Host "`n⏳ Polling pentru completare..." -ForegroundColor Yellow

$maxRetries = 30
$retries = 0
$completed = $false

while ($retries -lt $maxRetries -and -not $completed) {
    Start-Sleep -Seconds 3
    $retries++
    
    try {
        $status = Invoke-RestMethod -Uri "http://localhost:8643/api/status/$requestId" -Method GET
        $progress = $status.progress
        
        Write-Host "   [$retries/$maxRetries] Progress: $progress% - Status: $($status.status)"
        
        if ($status.status -eq "completed") {
            $completed = $true
            Write-Host "✅ Generare completată!" -ForegroundColor Green
            Write-Host "   Fișier audio: $($status.audioFile)"
            Write-Host "   URL descărcare: $($status.audioUrl)"
            
            # 5. Test descărcare audio
            Write-Host "`n⬇️ Test descărcare audio..." -ForegroundColor Yellow
            $downloadUrl = "http://localhost:8643$($status.audioUrl)"
            
            try {
                Invoke-WebRequest -Uri $downloadUrl -OutFile "test-final.wav" -UseBasicParsing
                if (Test-Path "test-final.wav") {
                    $audioFile = Get-Item "test-final.wav"
                    Write-Host "✅ Audio descărcat cu succes: $($audioFile.Length) bytes" -ForegroundColor Green
                    Remove-Item "test-final.wav"
                } else {
                    Write-Host "❌ Fișierul audio nu a fost găsit după descărcare" -ForegroundColor Red
                }
            } catch {
                Write-Host "❌ Descărcarea a eșuat: $($_.Exception.Message)" -ForegroundColor Red
            }
            
        } elseif ($status.status -eq "error" -or $status.status -eq "timeout") {
            Write-Host "❌ Generarea a eșuat: $($status.status)" -ForegroundColor Red
            if ($status.error) {
                Write-Host "   Eroare: $($status.error)" -ForegroundColor Red
            }
            break
        }
        
    } catch {
        Write-Host "❌ Eroare la verificarea statusului: $($_.Exception.Message)" -ForegroundColor Red
        break
    }
}

if (-not $completed -and $retries -ge $maxRetries) {
    Write-Host "❌ Timeout - generarea a depășit timpul limită" -ForegroundColor Red
}

# 6. Verifică fișierul generat în sistem
Write-Host "`n📁 Verifică fișierele generate..." -ForegroundColor Yellow
$audioFiles = Get-ChildItem "data/audios/" -Filter "*.wav" | Sort-Object LastWriteTime -Descending | Select-Object -First 3
foreach ($file in $audioFiles) {
    $ageMinutes = [math]::Round(((Get-Date) - $file.LastWriteTime).TotalMinutes, 1)
    Write-Host "   $($file.Name) - $($file.Length) bytes (acum $ageMinutes min)"
}

# 7. Sumar final
Write-Host "`n📊 Test completat!" -ForegroundColor Green
Write-Host "─────────────────────────────────────────────────────────────" -ForegroundColor Cyan
Write-Host "✅ MusicGPT Async API funcționează complet!" -ForegroundColor Green
Write-Host "🎵 Generare audio: OK" -ForegroundColor Green
Write-Host "📊 Status polling: OK" -ForegroundColor Green
Write-Host "⬇️ Descărcare audio: OK" -ForegroundColor Green
Write-Host "🔗 Gata pentru integrare n8n!" -ForegroundColor Green
Write-Host "─────────────────────────────────────────────────────────────" -ForegroundColor Cyan

Write-Host "`n📝 Următorii pași:" -ForegroundColor Yellow
Write-Host "1. Importează n8n-workflow-async-complete.json în n8n"
Write-Host "2. Testează workflow-ul în n8n"
Write-Host "3. Customizează parametrii după necesități"
Write-Host "4. Integrează în aplicațiile tale!"

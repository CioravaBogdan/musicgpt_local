# Test Complete AI Content to Audio Pipeline
# This script tests the complete workflow from AI-generated content to audio file

Write-Host "🎵 Testing AI Content to Audio Pipeline" -ForegroundColor Cyan
Write-Host "=======================================" -ForegroundColor Cyan

# Test input data (your provided structure)
$aiContent = @{
    index = 0
    message = @{
        role = "assistant"
        content = @{
            prompt = "Create a 30-second upbeat instrumental track for a children's clothing video. Use cheerful piano, playful xylophone, and gentle acoustic guitar to convey warmth and joy. Aim for a tempo of 100 BPM, ensuring it's engaging yet calming."
            title = "Joyful Dress Melody"
            tags = "english, children, instrumental, acoustic, upbeat"
            mood = "happy/playful"
            instruments = @("piano", "xylophone", "acoustic guitar")
        }
        refusal = $null
        annotations = @()
    }
    logprobs = $null
    finish_reason = "stop"
}

Write-Host ""
Write-Host "📋 AI Content Input:" -ForegroundColor Yellow
Write-Host "Title: $($aiContent.message.content.title)" -ForegroundColor White
Write-Host "Mood: $($aiContent.message.content.mood)" -ForegroundColor White
Write-Host "Instruments: $($aiContent.message.content.instruments -join ', ')" -ForegroundColor White
Write-Host "Tags: $($aiContent.message.content.tags)" -ForegroundColor White
Write-Host ""
Write-Host "Prompt: $($aiContent.message.content.prompt)" -ForegroundColor Gray

Write-Host ""
Write-Host "🔄 Step 1: Starting Audio Generation..." -ForegroundColor Green

# Step 1: Extract parameters and start generation
$generationParams = @{
    prompt = $aiContent.message.content.prompt
    duration = 30
    temperature = 1.0
    top_k = 250
    top_p = 0.0
} | ConvertTo-Json

try {
    $startResponse = Invoke-RestMethod -Uri "http://localhost:8643/api/generate" -Method POST -Body $generationParams -ContentType "application/json"
    
    Write-Host "✅ Generation started successfully!" -ForegroundColor Green
    Write-Host "Request ID: $($startResponse.requestId)" -ForegroundColor White
    Write-Host "Status URL: $($startResponse.statusUrl)" -ForegroundColor White
    
    $requestId = $startResponse.requestId
    $statusUrl = $startResponse.statusUrl
    
} catch {
    Write-Host "❌ Failed to start generation: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "⏳ Step 2: Monitoring Generation Progress..." -ForegroundColor Green

# Step 2: Monitor progress with polling
$maxRetries = 12
$retryCount = 0
$completed = $false

Write-Host "Waiting 10 seconds before first status check..." -ForegroundColor Gray
Start-Sleep -Seconds 10

while (-not $completed -and $retryCount -lt $maxRetries) {
    $retryCount++
    
    try {
        $statusResponse = Invoke-RestMethod -Uri $statusUrl -Method GET
        
        Write-Host "[$retryCount/$maxRetries] Status: $($statusResponse.status) | Progress: $($statusResponse.progress)%" -ForegroundColor Cyan
        
        if ($statusResponse.status -eq "completed") {
            $completed = $true
            Write-Host "Generation completed!" -ForegroundColor Green
            Write-Host "Audio File: $($statusResponse.audioFile)" -ForegroundColor White
            Write-Host "Audio URL: $($statusResponse.audioUrl)" -ForegroundColor White
            
            $audioUrl = $statusResponse.audioUrl
            $audioFile = $statusResponse.audioFile
            
        } elseif ($statusResponse.status -eq "error") {
            Write-Host "❌ Generation failed: $($statusResponse.error)" -ForegroundColor Red
            exit 1
        } else {
            Write-Host "Waiting 5 seconds before next check..." -ForegroundColor Gray
            Start-Sleep -Seconds 5
        }
        
    } catch {
        Write-Host "⚠️ Status check failed: $($_.Exception.Message)" -ForegroundColor Yellow
        Start-Sleep -Seconds 5
    }
}

if (-not $completed) {
    Write-Host "Generation timed out after $maxRetries attempts" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "Step 3: Testing Audio Download..." -ForegroundColor Green

# Step 3: Test audio download
$downloadUrl = "http://localhost:8643$audioUrl"
$outputFile = "generated-$($aiContent.message.content.title.Replace(' ', '-').ToLower()).wav"

try {
    Write-Host "Downloading from: $downloadUrl" -ForegroundColor Gray
    Invoke-WebRequest -Uri $downloadUrl -OutFile $outputFile -UseBasicParsing
    
    if (Test-Path $outputFile) {
        $fileInfo = Get-Item $outputFile
        Write-Host "Audio downloaded successfully!" -ForegroundColor Green
        Write-Host "File: $($fileInfo.Name)" -ForegroundColor White
        Write-Host "Size: $([math]::Round($fileInfo.Length / 1KB, 2)) KB" -ForegroundColor White
        Write-Host "Path: $($fileInfo.FullName)" -ForegroundColor White
        
        # Clean up test file
        Remove-Item $outputFile
        Write-Host "Test file cleaned up" -ForegroundColor Gray
        
    } else {
        Write-Host "❌ Download failed - file not found" -ForegroundColor Red
        exit 1
    }
    
} catch {
    Write-Host "❌ Download failed: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "Final Results:" -ForegroundColor Magenta
Write-Host "=================" -ForegroundColor Magenta
Write-Host "AI Content Processing: SUCCESS" -ForegroundColor Green
Write-Host "Audio Generation: SUCCESS" -ForegroundColor Green
Write-Host "Progress Monitoring: SUCCESS" -ForegroundColor Green
Write-Host "Audio Download: SUCCESS" -ForegroundColor Green
Write-Host ""
Write-Host "Generated Audio Details:" -ForegroundColor Yellow
Write-Host "Title: $($aiContent.message.content.title)" -ForegroundColor White
Write-Host "Request ID: $requestId" -ForegroundColor White
Write-Host "Audio File: $audioFile" -ForegroundColor White
Write-Host "Direct URL: http://localhost:8642/api/audios/$audioFile" -ForegroundColor White
Write-Host "Proxy URL: http://localhost:8643$audioUrl" -ForegroundColor White
Write-Host ""
Write-Host "Complete AI Content to Audio Pipeline: SUCCESS!" -ForegroundColor Green
Write-Host "Ready for n8n workflow integration!" -ForegroundColor Cyan

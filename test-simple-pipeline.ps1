# Test AI Content to Audio Pipeline
Write-Host "Testing AI Content to Audio Pipeline" -ForegroundColor Cyan

# Test data
$prompt = "Create a 30-second upbeat instrumental track for a children's clothing video. Use cheerful piano, playful xylophone, and gentle acoustic guitar to convey warmth and joy. Aim for a tempo of 100 BPM, ensuring it's engaging yet calming."
$title = "Joyful Dress Melody"

Write-Host "Title: $title" -ForegroundColor Yellow
Write-Host "Starting generation..." -ForegroundColor Green

# Start generation
$body = @{
    prompt = $prompt
    duration = 30
    temperature = 1.0
    top_k = 250
    top_p = 0.0
} | ConvertTo-Json

try {
    $response = Invoke-RestMethod -Uri "http://localhost:8643/api/generate" -Method POST -Body $body -ContentType "application/json"
    Write-Host "Generation started: $($response.requestId)" -ForegroundColor Green
    
    $requestId = $response.requestId
    $statusUrl = $response.statusUrl
    
    # Wait and check status
    Start-Sleep -Seconds 10
    
    $maxRetries = 12
    $retryCount = 0
    $completed = $false
    
    while (-not $completed -and $retryCount -lt $maxRetries) {
        $retryCount++
        
        $status = Invoke-RestMethod -Uri $statusUrl -Method GET
        Write-Host "[$retryCount] Status: $($status.status) | Progress: $($status.progress)%" -ForegroundColor Cyan
        
        if ($status.status -eq "completed") {
            $completed = $true
            Write-Host "COMPLETED! Audio: $($status.audioFile)" -ForegroundColor Green
            Write-Host "Download URL: http://localhost:8643$($status.audioUrl)" -ForegroundColor White
            break
        }
        
        Start-Sleep -Seconds 5
    }
    
    if (-not $completed) {
        Write-Host "TIMEOUT after $maxRetries attempts" -ForegroundColor Red
    }
    
} catch {
    Write-Host "ERROR: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "Test completed!" -ForegroundColor Cyan

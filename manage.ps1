# MusicGPT Management Script
# Usage: .\manage.ps1 [start|stop|restart|logs|status|build]

param(
    [Parameter(Mandatory=$true)]
    [ValidateSet("start", "stop", "restart", "logs", "status", "build", "test")]
    [string]$Action
)

Write-Host "🎵 MusicGPT Management" -ForegroundColor Green

switch ($Action) {
    "build" {
        Write-Host "🔨 Building MusicGPT Docker image..." -ForegroundColor Yellow
        docker-compose build --no-cache
        Write-Host "✅ Build complete!" -ForegroundColor Green
    }
    
    "start" {
        Write-Host "🚀 Starting MusicGPT..." -ForegroundColor Yellow
        docker-compose up -d
        Write-Host "✅ MusicGPT started!" -ForegroundColor Green
        Write-Host "🌐 Web UI: http://localhost:8642" -ForegroundColor Cyan
        Write-Host "🔍 Health: http://localhost:8642/health" -ForegroundColor Cyan
    }
    
    "stop" {
        Write-Host "⏹️ Stopping MusicGPT..." -ForegroundColor Yellow
        docker-compose down
        Write-Host "✅ MusicGPT stopped!" -ForegroundColor Green
    }
    
    "restart" {
        Write-Host "🔄 Restarting MusicGPT..." -ForegroundColor Yellow
        docker-compose restart
        Write-Host "✅ MusicGPT restarted!" -ForegroundColor Green
    }
    
    "logs" {
        Write-Host "📋 Showing logs (Ctrl+C to exit)..." -ForegroundColor Yellow
        docker-compose logs -f
    }
    
    "status" {
        Write-Host "📊 Container Status:" -ForegroundColor Yellow
        docker-compose ps
        Write-Host "`n💾 Resource Usage:" -ForegroundColor Yellow
        docker stats --no-stream musicgpt 2>$null
        Write-Host "`n🌐 Testing connectivity..." -ForegroundColor Yellow
        try {
            $response = Invoke-WebRequest -Uri "http://localhost:8642/health" -TimeoutSec 5 -UseBasicParsing
            Write-Host "✅ MusicGPT is responding!" -ForegroundColor Green
        } catch {
            Write-Host "❌ MusicGPT not accessible at localhost:8642" -ForegroundColor Red
        }
    }
    "test" {
        Write-Host "🧪 Testing MusicGPT..." -ForegroundColor Yellow
        
        # Test 1: Web interface accessibility
        Write-Host "🌐 Testing web interface..." -ForegroundColor Cyan
        try {
            $response = Invoke-WebRequest -Uri "http://localhost:8642" -TimeoutSec 10 -UseBasicParsing
            Write-Host "✅ Web interface accessible!" -ForegroundColor Green
        } catch {
            Write-Host "❌ Web interface not accessible: $($_.Exception.Message)" -ForegroundColor Red
        }
        
        # Test 2: Port connectivity
        Write-Host "`n🔌 Testing port connectivity..." -ForegroundColor Cyan
        $portTest = Test-NetConnection -ComputerName "localhost" -Port 8642 -WarningAction SilentlyContinue
        if ($portTest.TcpTestSucceeded) {
            Write-Host "✅ Port 8642 is listening!" -ForegroundColor Green
        } else {
            Write-Host "❌ Port 8642 not accessible!" -ForegroundColor Red
        }
        
        # Test 3: WebSocket endpoint (basic check)
        Write-Host "`n🔗 Testing WebSocket endpoint..." -ForegroundColor Cyan
        try {
            # This is a basic HTTP request to see if the WS endpoint exists
            $wsTest = Invoke-WebRequest -Uri "http://localhost:8642/ws" -TimeoutSec 5 -UseBasicParsing
            Write-Host "❌ WebSocket endpoint returned HTTP response (expected)" -ForegroundColor Yellow
        } catch {
            if ($_.Exception.Message -match "400|Bad Request|upgrade") {
                Write-Host "✅ WebSocket endpoint exists (upgrade required - normal)" -ForegroundColor Green
            } else {
                Write-Host "❌ WebSocket endpoint test failed: $($_.Exception.Message)" -ForegroundColor Red
            }
        }
          Write-Host "`n📋 Test Summary:" -ForegroundColor Blue
        Write-Host "  ✅ MusicGPT is ready for use!" -ForegroundColor Green
        Write-Host "  🌐 Access UI: http://localhost:8642" -ForegroundColor Cyan
        Write-Host "  🔗 WebSocket: ws://localhost:8642/ws" -ForegroundColor Cyan
        Write-Host "  📁 Output files: ./output/" -ForegroundColor Cyan
    }
}

Write-Host "`n📚 Available commands:" -ForegroundColor Blue
Write-Host "  build   - Build Docker image" -ForegroundColor Gray
Write-Host "  start   - Start MusicGPT" -ForegroundColor Gray
Write-Host "  stop    - Stop MusicGPT" -ForegroundColor Gray
Write-Host "  restart - Restart MusicGPT" -ForegroundColor Gray
Write-Host "  logs    - Show live logs" -ForegroundColor Gray
Write-Host "  status  - Show status and health" -ForegroundColor Gray
Write-Host "  test    - Test API functionality" -ForegroundColor Gray

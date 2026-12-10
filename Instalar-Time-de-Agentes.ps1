# Instalador do Time de Agentes Local v1.0.0 (Windows)
# O que ele faz, em ordem:
#   1. Confere espaco livre em disco (minimo 2 GB).
#   2. Confere Python 3.8+ (se faltar, abre o download oficial e para).
#   3. Confere o Ollama (se faltar, baixa o instalador oficial e instala).
#   4. Garante que o Ollama esta rodando.
#   5. Baixa o modelo qwen3:0.6b (aprox. 0,5 GB, so na primeira vez).
#   6. Cria um atalho na Area de Trabalho.
#   7. Inicia o aplicativo e abre o navegador.
# Pode rodar de novo sem problema: os passos ja concluidos sao pulados.
# Nao envia nada para a internet alem do download do Ollama e do modelo.
# Requer Windows 10/11 e conexao com a internet na primeira instalacao.
# Observacao: este arquivo usa apenas caracteres ASCII de proposito,
# para o Windows PowerShell 5.1 ler o texto sem problemas de acento.

$ErrorActionPreference = "Stop"

$Model = "qwen3:0.6b"
$OllamaInstallerUrl = "https://ollama.com/download/OllamaSetup.exe"
$PythonDownloadUrl = "https://www.python.org/downloads/windows/"
$AppPort = $env:AGENT_APP_PORT
if (-not $AppPort) { $AppPort = "8000" }
$AppUrl = "http://127.0.0.1:$AppPort"
$OllamaUrl = "http://127.0.0.1:11434"

function Write-Step($text) { Write-Host ""; Write-Host "==> $text" -ForegroundColor Cyan }
function Write-Ok($text) { Write-Host "    [OK] $text" -ForegroundColor Green }
function Write-Warn($text) { Write-Host "    [AVISO] $text" -ForegroundColor Yellow }
function Write-Fail($text) { Write-Host "    [ERRO] $text" -ForegroundColor Red }

function Refresh-Path {
    $machine = [System.Environment]::GetEnvironmentVariable("Path", "Machine")
    $user = [System.Environment]::GetEnvironmentVariable("Path", "User")
    $env:Path = "$machine;$user"
}

function Test-OllamaUp {
    try {
        $response = Invoke-WebRequest -Uri "$OllamaUrl/api/tags" -UseBasicParsing -TimeoutSec 5
        return ($response.StatusCode -eq 200)
    } catch { return $false }
}

try {
    Write-Host "=============================================="
    Write-Host "  Time de Agentes Local - Instalador v1.0.0"
    Write-Host "=============================================="

    $ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
    if (-not $ScriptDir) { $ScriptDir = (Get-Location).Path }

    # 1. Espaco livre em disco
    Write-Step "1/7 - Conferindo espaco livre em disco..."
    $drive = (Get-Item $ScriptDir).PSDrive.Name
    $freeGB = [math]::Round((Get-PSDrive $drive).Free / 1GB, 1)
    if ($freeGB -lt 2) {
        throw "Espaco livre insuficiente na unidade ${drive}: (${freeGB} GB). Libere pelo menos 2 GB e rode o instalador de novo."
    }
    Write-Ok "Unidade ${drive}: com $freeGB GB livres."

    # 2. Python 3.8+
    Write-Step "2/7 - Conferindo Python..."
    $pythonCmd = Get-Command python -ErrorAction SilentlyContinue
    $pythonArgs = @("--version")
    if (-not $pythonCmd) {
        $pythonCmd = Get-Command py -ErrorAction SilentlyContinue
        $pythonArgs = @("-3", "--version")
    }
    if (-not $pythonCmd) {
        Write-Fail "Python nao encontrado."
        Write-Host "    Instale o Python 3 pelo site oficial e rode este instalador de novo."
        Write-Host "    O site vai abrir no navegador."
        Start-Process $PythonDownloadUrl
        throw "Python nao instalado. Instale pelo site oficial e rode o instalador novamente."
    }
    $versionOutput = & $pythonCmd.Source @pythonArgs 2>&1 | Out-String
    if ($versionOutput -match "Python (\d+)\.(\d+)") {
        $major = [int]$Matches[1]; $minor = [int]$Matches[2]
        if ($major -lt 3 -or ($major -eq 3 -and $minor -lt 8)) {
            throw "Python $major.$minor encontrado, mas e preciso o Python 3.8 ou mais novo."
        }
        Write-Ok "Python $major.$minor encontrado."
    } else {
        Write-Warn "Nao consegui ler a versao do Python, seguindo assim mesmo."
    }

    # 3. Ollama
    Write-Step "3/7 - Conferindo Ollama..."
    Refresh-Path
    $ollamaCmd = Get-Command ollama -ErrorAction SilentlyContinue
    if (-not $ollamaCmd) {
        Write-Host "    Ollama nao encontrado. Baixando o instalador oficial..."
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
        $installerPath = Join-Path $env:TEMP "OllamaSetup.exe"
        Invoke-WebRequest -Uri $OllamaInstallerUrl -OutFile $installerPath -UseBasicParsing
        Write-Host "    Instalando o Ollama (pode pedir permissao do Windows)..."
        Start-Process -FilePath $installerPath -Wait
        Refresh-Path
        $ollamaCmd = Get-Command ollama -ErrorAction SilentlyContinue
        if (-not $ollamaCmd) {
            throw "Ollama nao foi encontrado depois da instalacao. Instale manualmente pelo site https://ollama.com/download e rode este instalador de novo."
        }
    }
    Write-Ok "Ollama encontrado."

    # 4. Ollama rodando
    Write-Step "4/7 - Garantindo que o Ollama esta rodando..."
    if (-not (Test-OllamaUp)) {
        Write-Host "    Iniciando o Ollama em segundo plano..."
        Start-Process -FilePath "ollama" -ArgumentList "serve" -WindowStyle Hidden
        $tries = 0
        while (-not (Test-OllamaUp) -and $tries -lt 12) {
            Start-Sleep -Seconds 5
            $tries++
        }
        if (-not (Test-OllamaUp)) {
            throw "Nao consegui falar com o Ollama. Abra o aplicativo Ollama e rode este instalador de novo."
        }
    }
    Write-Ok "Ollama respondendo em $OllamaUrl."

    # 5. Modelo
    Write-Step "5/7 - Baixando o modelo $Model (aprox. 0,5 GB, so na primeira vez)..."
    & ollama pull $Model
    if ($LASTEXITCODE -ne 0) {
        throw "Falha ao baixar o modelo $Model. Confira a internet e rode o instalador de novo."
    }
    Write-Ok "Modelo $Model pronto."

    # 6. Atalho na Area de Trabalho
    Write-Step "6/7 - Criando atalho na Area de Trabalho..."
    $desktop = [System.Environment]::GetFolderPath("Desktop")
    $shell = New-Object -ComObject WScript.Shell
    $shortcut = $shell.CreateShortcut((Join-Path $desktop "Time de Agentes.lnk"))
    $shortcut.TargetPath = Join-Path $ScriptDir "Iniciar-Time-de-Agentes.bat"
    $shortcut.WorkingDirectory = $ScriptDir
    $shortcut.Description = "Time de Agentes Local - chat de IA no seu computador"
    $shortcut.Save()
    Write-Ok "Atalho 'Time de Agentes' criado na Area de Trabalho."

    # 7. Iniciar o aplicativo
    Write-Step "7/7 - Iniciando o aplicativo..."
    $launcher = Join-Path $ScriptDir "Iniciar-Time-de-Agentes.bat"
    if (-not (Test-Path $launcher)) {
        throw "Arquivo Iniciar-Time-de-Agentes.bat nao encontrado nesta pasta."
    }
    Start-Process -FilePath $launcher
    Write-Host "    Aguardando o aplicativo responder em $AppUrl ..."
    $ready = $false
    for ($i = 0; $i -lt 18; $i++) {
        Start-Sleep -Seconds 5
        try {
            $health = Invoke-WebRequest -Uri "$AppUrl/api/health" -UseBasicParsing -TimeoutSec 5
            if ($health.StatusCode -eq 200) { $ready = $true; break }
        } catch { }
    }
    if (-not $ready) {
        Write-Warn "O aplicativo pode ainda estar aquecendo o modelo. Abra o atalho da Area de Trabalho e aguarde ate 1 minuto."
    }

    Write-Host ""
    Write-Host "==============================================" -ForegroundColor Green
    Write-Host "  Instalacao concluida!" -ForegroundColor Green
    Write-Host "  O navegador abre em $AppUrl" -ForegroundColor Green
    Write-Host "  Da proxima vez, use o atalho 'Time de Agentes'"
    Write-Host "  na Area de Trabalho."
    Write-Host "==============================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "Lembretes honestos:"
    Write-Host "  - O modelo pode errar; confira fatos importantes."
    Write-Host "  - Nao ha busca na internet nesta versao."
    Write-Host "  - As conversas nao sao salvas; ficam so na aba aberta."
} catch {
    Write-Host ""
    Write-Fail $_
    Write-Host ""
    Write-Host "A instalacao parou. Corrija o ponto acima e rode o instalador de novo."
    Write-Host "Detalhes no guia INSTALACAO.md desta pasta."
    exit 1
} finally {
    Read-Host "Pressione Enter para fechar"
}

@echo off
REM ============================================================
REM CURSO DE PROGRAMADOR WEB - NODE.JS + MONGODB
REM ============================================================
REM OBJETIVO:
REM Preparar e iniciar o ambiente Docker e acompanhar a aplicacao.
REM
REM PRE-REQUISITOS:
REM Docker Desktop em execucao, Docker Compose, PowerShell,
REM docker-compose.yml, app/package.json e .env (ou modelo env).
REM Internet para baixar imagens e instalar pacotes, se preciso.
REM
REM OPCOES DE EXECUCAO:
REM
REM run.bat
REM     Baixa a imagem e instala as dependencias com npm ci.
REM     Se o lock estiver ausente ou npm ci falhar, tenta npm install.
REM     Inicia a API e acompanha os logs da aplicacao.
REM
REM run.bat iniciar
REM     Reutiliza dependencias validas. Se estiverem ausentes
REM     ou invalidas, instala automaticamente e reinicia a API.
REM     Acompanha os logs da aplicacao.
REM
REM run.bat atualizar
REM     Baixa a imagem e executa npm install, ajustando o
REM     package-lock.json conforme necessario.
REM     Indicado quando o package.json for alterado.
REM
REM run.bat logs
REM     Acompanha os logs da aplicacao e erros do MongoDB.
REM     Nao reinicia o container nem instala dependencias.
REM
REM run.bat logs-errors
REM     Acompanha somente mensagens identificadas como erros.
REM     Nao reinicia o container nem instala dependencias.
REM
REM run.bat logs-all
REM     Acompanha todos os logs, inclusive os informativos.
REM     Util para diagnosticar problemas de inicializacao.
REM
REM run.bat status
REM     Exibe a situacao do container, inclusive se parado.
REM
REM run.bat ajuda / run.bat --help / run.bat /?
REM     Exibem as instrucoes de utilizacao, sem exigir Docker.
REM
REM EXEMPLOS:
REM     Primeira aula:           run.bat
REM     Proximas aulas:          run.bat iniciar
REM     Alterou package.json:    run.bat atualizar
REM     Consultar aplicacao:     run.bat logs
REM     Consultar erros:         run.bat logs-errors
REM     Diagnostico completo:    run.bat logs-all
REM     Executar testes:         test.bat (em outro terminal)
REM     Finalizar a aula:        stop.bat
REM
REM OBSERVACOES:
REM - O codigo-fonte fica em app e os dados em mongo-data.
REM - O volume nomeado node_modules guarda os pacotes Linux.
REM - CTRL+C interrompe os logs, mas nao encerra o container.
REM - O console padrao omite logs rotineiros do MongoDB e
REM   instrucoes do Nodemon, preservando os logs da aplicacao.
REM - logs-errors utiliza padroes textuais e nao e infalivel.
REM - Em caso de falha na inicializacao, os logs completos
REM   sao exibidos para facilitar o diagnostico.
REM - Se npm ci falhar, npm install pode atualizar o lock.
REM - O script nao apaga dados nem executa npm audit fix.
REM ============================================================

REM Limita o escopo das variaveis ao script e evita a expansao
REM de caracteres de exclamacao nos argumentos.
setlocal EnableExtensions DisableDelayedExpansion

REM Executa a partir da pasta do proprio arquivo BAT.
cd /d "%~dp0"
if errorlevel 1 (
    echo ERRO: Nao foi possivel acessar a pasta do projeto.
    endlocal
    exit /b 1
)

REM ============================================================
REM CONFIGURACOES
REM ============================================================
set "DCCMD=docker compose"
set "SERVICO=curso-node"
set "API_URL=http://localhost:3000"
set "HEALTH_URL=http://localhost:3000/health"
set "MAX_TENTATIVAS=30"
set "INTERVALO=2"
set "LINHAS_LOG=100"
set "CONTAINER_INICIADO=N"
set "MODO=%~1"
if not defined MODO set "MODO=normal"

REM Valida os argumentos antes de consultar o Docker.
if /I "%MODO%"=="ajuda" goto ajuda
if /I "%MODO%"=="--help" goto ajuda
if /I "%MODO%"=="/?" goto ajuda
if /I "%MODO%"=="normal" goto parametros_validos
if /I "%MODO%"=="atualizar" goto parametros_validos
if /I "%MODO%"=="iniciar" goto parametros_validos
if /I "%MODO%"=="logs" goto parametros_validos
if /I "%MODO%"=="logs-errors" goto parametros_validos
if /I "%MODO%"=="logs-all" goto parametros_validos
if /I "%MODO%"=="status" goto parametros_validos

echo ERRO: Opcao invalida: "%MODO%"
echo Execute run.bat ajuda.
endlocal
exit /b 1

:parametros_validos
cls
echo ============================================================
echo              CURSO NODE.JS + MONGODB
echo ============================================================
echo Modo de execucao: %MODO%
echo.

REM ============================================================
REM 1. VERIFICAR O DOCKER
REM WHERE procura o executavel no PATH. INFO verifica se o
REM servico Docker esta em execucao.
REM ============================================================
echo [1/10] Verificando o Docker...
where docker >nul 2>&1
if errorlevel 1 (
    echo ERRO: Docker nao encontrado.
    goto erro
)
docker info >nul 2>&1
if errorlevel 1 (
    echo ERRO: Abra o Docker Desktop antes de continuar.
    goto erro
)

REM ============================================================
REM 2. VERIFICAR O DOCKER COMPOSE
REM ============================================================
echo [2/10] Verificando o Docker Compose...
%DCCMD% version >nul 2>&1
if errorlevel 1 (
    echo ERRO: Docker Compose indisponivel.
    goto erro
)
if not exist "docker-compose.yml" (
    echo ERRO: docker-compose.yml nao encontrado.
    goto erro
)

REM Os modos de consulta nao executam a inicializacao.
if /I "%MODO%"=="logs" goto somente_logs
if /I "%MODO%"=="logs-errors" goto somente_logs
if /I "%MODO%"=="logs-all" goto somente_logs
if /I "%MODO%"=="status" goto status

REM ============================================================
REM 3. VERIFICAR A ESTRUTURA DO PROJETO
REM A pasta mongo-data preserva os dados fora do container.
REM ============================================================
echo [3/10] Verificando a estrutura do projeto...
if not exist "app\package.json" (
    echo ERRO: app\package.json nao encontrado.
    goto erro
)
if not exist "mongo-data" (
    mkdir "mongo-data"
    if errorlevel 1 goto erro
)

REM ============================================================
REM 4. PREPARAR AS VARIAVEIS DE AMBIENTE
REM Cria .env a partir do modelo, sem sobrescrever um existente.
REM ============================================================
echo [4/10] Verificando as variaveis de ambiente...
if not exist ".env" (
    if not exist "env" (
        echo ERRO: Arquivos .env e env ausentes.
        goto erro
    )
    copy "env" ".env" >nul
    if errorlevel 1 goto erro
)
%DCCMD% config --quiet
if errorlevel 1 (
    echo ERRO: Configuracao invalida do Docker Compose.
    goto erro
)

REM ============================================================
REM 5. BAIXAR A IMAGEM
REM A tag e obtida do Compose. No modo iniciar, nao se faz
REM pull explicito; o Compose pode baixar uma imagem ausente.
REM ============================================================
if /I "%MODO%"=="iniciar" goto ignorar_download
echo [5/10] Baixando a imagem Docker...
%DCCMD% pull %SERVICO%
if errorlevel 1 (
    echo ERRO: Nao foi possivel baixar a imagem.
    goto erro
)
goto iniciar_container

:ignorar_download
echo [5/10] Download explicito ignorado.

REM ============================================================
REM 6. INICIAR O CONTAINER
REM O parametro -d mantem os processos em segundo plano.
REM ============================================================
:iniciar_container
echo [6/10] Inicializando o container...
set "CONTAINER_INICIADO=S"
%DCCMD% up -d %SERVICO%
if errorlevel 1 (
    echo ERRO: Nao foi possivel iniciar o container.
    goto erro
)

REM ============================================================
REM 7. AJUSTAR PERMISSOES
REM Usa root apenas para atribuir os diretorios ao UID/GID
REM 10001. Nao altera recursivamente o codigo-fonte em /app.
REM ============================================================
echo [7/10] Ajustando as permissoes dos volumes...
%DCCMD% exec -T -u 0 %SERVICO% sh -c "mkdir -p /app/node_modules /data/db && chown -R 10001:10001 /app/node_modules /data/db"
if errorlevel 1 (
    echo ERRO: Nao foi possivel ajustar as permissoes.
    goto erro
)

REM ============================================================
REM 8. INSTALAR OU VERIFICAR DEPENDENCIAS
REM npm ci instala as versoes exatas do package-lock.json.
REM npm install pode atualizar o arquivo de lock.
REM --engine-strict rejeita incompatibilidades declaradas.
REM --include=dev inclui Jest, Nodemon e outros pacotes de dev.
REM ============================================================
echo [8/10] Verificando as dependencias do Node.js...
%DCCMD% exec -T %SERVICO% node --version
if errorlevel 1 goto erro
%DCCMD% exec -T %SERVICO% npm --version
if errorlevel 1 goto erro

if /I "%MODO%"=="iniciar" goto verificar_dependencias
if /I "%MODO%"=="atualizar" goto npm_install

goto instalar_dependencias

:verificar_dependencias
REM Verifica os pacotes diretos e o executavel local do Nodemon.
REM Um volume novo ou incompleto e recuperado automaticamente.
echo Verificando os pacotes existentes...
%DCCMD% exec -T -w /app %SERVICO% npm ls --depth=0 --include=dev
if errorlevel 1 goto recuperar_dependencias
%DCCMD% exec -T -w /app %SERVICO% sh -c "test -x /app/node_modules/.bin/nodemon"
if errorlevel 1 goto recuperar_dependencias
echo Dependencias existentes verificadas.
echo [9/10] Reinicio adicional ignorado.
goto verificar_health

:recuperar_dependencias
echo.
echo ATENCAO: Dependencias ausentes ou invalidas.
echo O ambiente sera recuperado automaticamente.

:instalar_dependencias
REM Se existe um lock, tenta primeiro uma instalacao reproduzivel.
REM Se o lock nao existe, npm install ira cria-lo.
if not exist "app\package-lock.json" goto npm_install
echo Instalando as versoes registradas no package-lock.json...
%DCCMD% exec -T -w /app %SERVICO% npm ci --engine-strict --include=dev
if not errorlevel 1 goto validar_instalacao

REM Uma falha no npm ci pode indicar um lock desatualizado.
REM Tenta npm install uma vez, sem apagar o lock manualmente.
REM Os erros originais permanecem visiveis no console.
echo.
echo ATENCAO: npm ci falhou. Tentando npm install.
echo O package-lock.json podera ser atualizado.

:npm_install
echo Instalando dependencias conforme o package.json...
%DCCMD% exec -T -w /app %SERVICO% npm install --engine-strict --include=dev
if errorlevel 1 (
    echo ERRO: Falha no npm install. Consulte o erro do NPM acima.
    goto erro
)

:validar_instalacao
REM Nao considera a instalacao concluida sem verificar os pacotes.
REM O Supervisor depende da existencia do executavel Nodemon.
echo Validando as dependencias instaladas...
%DCCMD% exec -T -w /app %SERVICO% npm ls --depth=0 --include=dev
if errorlevel 1 (
    echo ERRO: Dependencias ausentes ou invalidas apos a instalacao.
    goto erro
)
%DCCMD% exec -T -w /app %SERVICO% sh -c "test -x /app/node_modules/.bin/nodemon"
if errorlevel 1 (
    echo ERRO: Nodemon nao encontrado ou nao executavel.
    goto erro
)
echo Dependencias instaladas e verificadas com sucesso.

REM ============================================================
REM 9. REINICIAR APOS INSTALAR DEPENDENCIAS
REM Garante que a aplicacao carregue os pacotes instalados.
REM ============================================================
echo [9/10] Reiniciando o container...
%DCCMD% restart %SERVICO%
if errorlevel 1 (
    echo ERRO: Nao foi possivel reiniciar o container.
    goto erro
)

REM ============================================================
REM 10. VERIFICAR A API E O MONGODB
REM O endpoint /health deve retornar ok=true e mongoReady=1.
REM PowerShell consulta a API ate atingir o limite de tentativas.
REM ============================================================
:verificar_health
echo [10/10] Aguardando a API e o MongoDB...
powershell -NoProfile -Command "for ($i=1; $i -le %MAX_TENTATIVAS%; $i++) { try { $r=Invoke-RestMethod -Uri '%HEALTH_URL%' -TimeoutSec 2 -ErrorAction Stop; if ($r.ok -eq $true -and $r.mongoReady -eq 1) { exit 0 } } catch {}; Write-Host ('Aguardando aplicacao - tentativa ' + $i + '/%MAX_TENTATIVAS%'); Start-Sleep -Seconds %INTERVALO% }; exit 1"
if errorlevel 1 (
    echo ERRO: API ou MongoDB indisponivel.
    goto erro
)

REM Abre o navegador apenas depois de validar a API.
start "" "%HEALTH_URL%"
echo.
echo ============================================================
echo        AMBIENTE INICIALIZADO COM SUCESSO
echo ============================================================
echo API:     %API_URL%
echo Health:  %HEALTH_URL%
echo MongoDB: localhost:27017
echo.
echo Em outro terminal: test.bat, run.bat status ou stop.bat.
goto monitorar_logs

REM ============================================================
REM CONSULTAR LOGS SEM INICIAR OU REINICIAR O CONTAINER
REM Permite consultar inclusive os logs de um container parado.
REM ============================================================
:somente_logs
if /I "%MODO%"=="logs-all" goto monitorar_todos_logs
goto monitorar_logs

REM ============================================================
REM MONITORAR A APLICACAO SEM O RUIDO DO MONGODB
REM -f acompanha novas mensagens; --tail limita o historico.
REM O filtro preserva os logs do Node.js, inclusive console.log,
REM stack traces e reinicializacoes do Nodemon.
REM MongoDB: apenas severidades E (erro) e F (fatal).
REM O modo logs-errors aplica um filtro textual adicional.
REM A expressao \x22 representa aspas duplas na regex.
REM O CMD conecta diretamente a saida do Docker ao PowerShell.
REM ReadLine le cada linha e Flush envia a mensagem ao console.
REM O codigo de retorno do pipeline corresponde ao filtro,
REM nao necessariamente ao processo Docker.
REM ============================================================
:monitorar_logs
if /I "%MODO%"=="logs-errors" goto monitorar_erros
echo.
echo ============================================================
echo                  CONSOLE DA APLICACAO
echo ============================================================
echo Logs do Node.js e erros do MongoDB.
echo Para somente erros, execute run.bat logs-errors.
echo Para todos os logs, execute run.bat logs-all.
echo CTRL+C interrompe os logs sem parar o container.
echo.

%DCCMD% logs -f --tail %LINHAS_LOG% --timestamps --no-log-prefix --no-color %SERVICO% 2>&1 | powershell -NoProfile -Command "while ($null -ne ($line = [Console]::ReadLine())) { if ($line -match '^\s*(?:\S+\s+)?\{\s*\x22t\x22\s*:' -and $line -match '\x22s\x22\s*:\s*\x22([A-Z][0-9]?)\x22') { if ($Matches[1] -in @('E','F')) { [Console]::WriteLine($line); [Console]::Out.Flush() } } elseif ($line -notmatch '\[nodemon\]\s+(?:to restart at any time|watching path|watching extensions|\d+\.\d+\.\d+\s*$)') { [Console]::WriteLine($line); [Console]::Out.Flush() } }"
set "RESULTADO=%ERRORLEVEL%"
goto finalizar_logs

REM ============================================================
REM MONITORAR SOMENTE MENSAGENS IDENTIFICADAS COMO ERROS
REM O filtro textual nao reconhece todos os erros arbitrarios.
REM ============================================================
:monitorar_erros
echo.
echo ============================================================
echo                    CONSOLE DE ERROS
echo ============================================================
echo Somente mensagens identificadas como erros serao exibidas.
echo Para os logs da aplicacao, execute run.bat logs.
echo Para todos os logs, execute run.bat logs-all.
echo CTRL+C interrompe os logs sem parar o container.
echo.

%DCCMD% logs -f --tail %LINHAS_LOG% --timestamps --no-log-prefix --no-color %SERVICO% 2>&1 | powershell -NoProfile -Command "while ($null -ne ($line = [Console]::ReadLine())) { if ($line -match '^\s*(?:\S+\s+)?\{\s*\x22t\x22\s*:' -and $line -match '\x22s\x22\s*:\s*\x22([A-Z][0-9]?)\x22') { if ($Matches[1] -in @('E','F')) { [Console]::WriteLine($line); [Console]::Out.Flush() } } elseif ($line -match '(?i)\b(?:\w*Error|Exception|Fatal|Falha|Erro|EADDRINUSE|ECONNREFUSED|ECONNRESET|ENOTFOUND|EACCES|ENOENT|ETIMEDOUT)\b|\bERR_[A-Z0-9_]+\b|app crashed|^\S+\s+\s*at\s+\S+|daemon is not running|no such (?:service|container)|cannot connect|not found|failed to') { [Console]::WriteLine($line); [Console]::Out.Flush() } }"
set "RESULTADO=%ERRORLEVEL%"
goto finalizar_logs

REM ============================================================
REM MONITORAR TODOS OS LOGS
REM Nao aplica filtros, preservando todas as mensagens.
REM ============================================================
:monitorar_todos_logs
echo.
echo ============================================================
echo                    CONSOLE COMPLETO
echo ============================================================
echo Todas as mensagens do container serao exibidas.
echo CTRL+C interrompe os logs sem parar o container.
echo.
%DCCMD% logs -f --tail %LINHAS_LOG% --timestamps --no-log-prefix %SERVICO%
set "RESULTADO=%ERRORLEVEL%"

:finalizar_logs
endlocal & exit /b %RESULTADO%

REM ============================================================
REM CONSULTAR O ESTADO DO CONTAINER
REM ============================================================
:status
%DCCMD% ps -a %SERVICO%
set "RESULTADO=%ERRORLEVEL%"
endlocal & exit /b %RESULTADO%

REM ============================================================
REM AJUDA - DISPONIVEL MESMO SEM DOCKER
REM ============================================================
:ajuda
echo.
echo ============================================================
echo              CURSO NODE.JS + MONGODB - AJUDA
echo ============================================================
echo run.bat
echo     Instala dependencias e inicia o ambiente.
echo     Se npm ci falhar, tenta npm install.
echo run.bat iniciar
echo     Reutiliza pacotes validos ou instala os ausentes automaticamente.
echo run.bat atualizar
echo     Executa npm install e ajusta o package-lock.json.
echo run.bat logs
echo     Exibe os logs da aplicacao e erros do MongoDB.
echo run.bat logs-errors
echo     Exibe somente mensagens identificadas como erros.
echo run.bat logs-all
echo     Exibe todas as mensagens do container.
echo run.bat status
echo     Consulta a situacao do container.
echo run.bat ajuda / run.bat --help / run.bat /?
echo     Exibem esta ajuda.
echo.
echo COMANDOS COMPLEMENTARES:
echo test.bat - Executa os testes automatizados.
echo stop.bat - Encerra o ambiente.
echo ============================================================
endlocal
exit /b 0

REM ============================================================
REM TRATAMENTO DE ERROS
REM Exibe os logs completos quando a inicializacao falha,
REM pois mensagens informativas podem ajudar no diagnostico.
REM ============================================================
:erro
echo.
echo ============================================================
echo             FALHA NA EXECUCAO DO AMBIENTE
echo ============================================================
if /I "%CONTAINER_INICIADO%"=="S" (
    echo PROCESSOS EM EXECUCAO:
    %DCCMD% top %SERVICO%
    echo LOGS COMPLETOS PARA DIAGNOSTICO:
    %DCCMD% logs --tail %LINHAS_LOG% --timestamps --no-log-prefix %SERVICO%
)
echo.
echo Comandos para diagnostico:
echo     run.bat status
echo     run.bat logs-all
echo.
pause
endlocal
exit /b 1


@echo off

REM ============================================================
REM CURSO DE PROGRAMADOR WEB
REM EXECUCAO DE TESTES AUTOMATIZADOS - JEST + SUPERTEST
REM ============================================================
REM
REM OBJETIVO:
REM
REM Executar os testes automatizados da aplicacao Node.js
REM dentro do container Docker, utilizando Jest e Supertest.
REM
REM PRE-REQUISITOS:
REM
REM - Docker Desktop instalado e em execucao.
REM - Ambiente inicializado por meio do run.bat.
REM - Dependencias do projeto devidamente instaladas.
REM
REM ============================================================
REM OPCOES DE EXECUCAO
REM ============================================================
REM
REM test.bat
REM     Executa todos os testes automatizados do projeto.
REM
REM test.bat health
REM     Executa os testes cujos caminhos contenham "health".
REM
REM test.bat usuario.test.js
REM     Executa os testes correspondentes ao arquivo informado.
REM
REM test.bat --coverage
REM     Executa os testes e gera um relatorio de cobertura
REM     do codigo-fonte da aplicacao.
REM
REM test.bat --listTests
REM     Lista os arquivos de teste encontrados pelo Jest,
REM     sem executar os testes.
REM
REM test.bat --verbose
REM     Exibe detalhadamente o resultado de cada teste.
REM
REM test.bat --watchAll
REM     Monitora alteracoes nos arquivos e executa novamente
REM     os testes, utilizando um terminal interativo.
REM     Deve ser informado como primeiro argumento.
REM
REM test.bat --testNamePattern="Healthcheck"
REM     Executa apenas os testes cujos nomes correspondam
REM     ao padrao informado.
REM
REM test.bat --detectOpenHandles
REM     Auxilia na identificacao de conexoes, processos ou
REM     outros recursos que permanecem abertos apos os testes.
REM
REM test.bat --clearCache
REM     Limpa o cache utilizado pelo Jest, sem executar testes.
REM
REM test.bat ajuda
REM     Exibe as opcoes de utilizacao deste script.
REM
REM test.bat --help
REM     Equivalente a opcao ajuda.
REM
REM test.bat /?
REM     Equivalente a opcao ajuda.
REM
REM test.bat --jest-help
REM     Exibe a documentacao completa dos parametros do Jest.
REM
REM ============================================================
REM COMBINACAO DE PARAMETROS
REM ============================================================
REM
REM E possivel combinar mais de uma opcao de execucao.
REM
REM Exemplos:
REM
REM test.bat health --verbose
REM     Executa os testes de health com resultados detalhados.
REM
REM test.bat usuario --coverage
REM     Executa os testes de usuario e gera a cobertura.
REM
REM test.bat --coverage --verbose
REM     Executa todos os testes, gera a cobertura e apresenta
REM     os resultados detalhados.
REM
REM test.bat --testNamePattern="Healthcheck" --verbose
REM     Executa os testes pelo nome e detalha os resultados.
REM
REM test.bat --watchAll health
REM     Monitora alteracoes e reexecuta os testes de health.
REM
REM ============================================================
REM COMANDOS COMPLEMENTARES
REM ============================================================
REM
REM run.bat
REM     Prepara e inicializa o ambiente completo.
REM
REM run.bat iniciar
REM     Inicializa o ambiente sem reinstalar as dependencias.
REM
REM run.bat atualizar
REM     Instala as dependencias conforme o package.json.
REM
REM run.bat logs
REM     Exibe as mensagens e os erros da aplicacao.
REM
REM run.bat status
REM     Exibe a situacao atual do container.
REM
REM stop.bat
REM     Encerra o ambiente de desenvolvimento.
REM
REM ============================================================
REM OBSERVACOES
REM ============================================================
REM
REM - Execute este arquivo em um terminal separado do run.bat.
REM
REM - O run.bat continuara exibindo as mensagens e os erros
REM   da aplicacao Node.js durante a execucao dos testes.
REM
REM - Este script nao inicia nem encerra o container.
REM
REM - Este script nao instala nem atualiza dependencias.
REM
REM - Os parametros adicionais sao encaminhados ao Jest.
REM
REM - Alguns comandos, como --jest-help, --listTests e
REM   --clearCache, nao executam efetivamente os testes.
REM
REM - As opcoes de ajuda deste script podem ser consultadas
REM   mesmo quando o Docker nao estiver em execucao.
REM
REM ============================================================

REM Limita o escopo das variaveis de ambiente a este script.
REM
REM EnableExtensions habilita os recursos adicionais do CMD.
REM
REM DisableDelayedExpansion evita a expansao de variaveis
REM delimitadas por pontos de exclamacao.

setlocal EnableExtensions DisableDelayedExpansion

REM Garante que o script seja executado a partir do diretorio
REM onde o proprio arquivo test.bat esta localizado.

cd /d "%~dp0"

if errorlevel 1 (
    echo ERRO: Nao foi possivel acessar o diretorio do projeto.
    endlocal
    exit /b 1
)

REM ============================================================
REM CONFIGURACOES DO AMBIENTE
REM ============================================================

REM Define o comando utilizado para gerenciar o Docker Compose.

set "DCCMD=docker compose"

REM Define o nome do servico no arquivo docker-compose.yml.

set "SERVICO=curso-node"

REM ============================================================
REM VERIFICAR SOLICITACAO DE AJUDA
REM ============================================================
REM A ajuda deste script nao depende do Docker.
REM
REM Por isso, a verificacao dos parametros de ajuda deve
REM ocorrer antes das verificacoes do ambiente.
REM
REM O parametro /I realiza comparacoes sem diferenciar
REM letras maiusculas de letras minusculas.
REM
REM O parametro %~1 representa o primeiro argumento
REM informado pelo usuario, sem as aspas externas.

if /I "%~1"=="ajuda" goto ajuda
if /I "%~1"=="--help" goto ajuda
if /I "%~1"=="/?" goto ajuda

REM Limpa o console antes de iniciar a execucao.

cls

echo.
echo ============================================================
echo              CURSO DE PROGRAMADOR WEB
echo              TESTES AUTOMATIZADOS
echo ============================================================
echo.

REM ============================================================
REM 1. VERIFICAR A INSTALACAO DO DOCKER
REM ============================================================
REM O comando WHERE verifica se o executavel do Docker esta
REM disponivel nas pastas definidas na variavel PATH.
REM
REM O redirecionamento para NUL evita a exibicao de mensagens
REM desnecessarias durante a verificacao.

echo [1/4] Verificando o Docker...

where docker >nul 2>&1

if errorlevel 1 (
    echo ERRO: Docker nao encontrado.
    echo Instale o Docker Desktop antes de continuar.
    goto erro
)

REM O comando DOCKER INFO verifica se o servico do Docker
REM esta em execucao e pode receber comandos.

docker info >nul 2>&1

if errorlevel 1 (
    echo ERRO: Docker indisponivel.
    echo Verifique se o Docker Desktop esta em execucao.
    goto erro
)

echo Docker disponivel.
echo.

REM ============================================================
REM 2. VERIFICAR O DOCKER COMPOSE
REM ============================================================
REM Verifica se o Docker Compose esta disponivel e se
REM os arquivos de configuracao do projeto existem.
REM
REM O Docker Compose permite gerenciar os containers
REM definidos no arquivo docker-compose.yml.

echo [2/4] Verificando o Docker Compose...

%DCCMD% version >nul 2>&1

if errorlevel 1 (
    echo ERRO: Docker Compose indisponivel.
    goto erro
)

REM Verifica se o arquivo de configuracao do Docker existe.

if not exist "docker-compose.yml" (
    echo ERRO: Arquivo docker-compose.yml nao encontrado.
    goto erro
)

REM Verifica se o arquivo de configuracao da aplicacao existe.

if not exist "app\package.json" (
    echo ERRO: Arquivo app\package.json nao encontrado.
    goto erro
)

REM Verifica se o arquivo de variaveis de ambiente existe.
REM Esse arquivo e utilizado pelo Docker Compose.

if not exist ".env" (
    echo ERRO: Arquivo .env nao encontrado.
    echo Execute run.bat para preparar o ambiente.
    goto erro
)

echo Docker Compose disponivel.
echo.

REM ============================================================
REM 3. VERIFICAR O CONTAINER
REM ============================================================
REM Executa comandos simples dentro do container para
REM confirmar que ele esta em execucao e que o Node.js
REM e o NPM estao disponiveis.
REM
REM Caso o ambiente esteja parado, o aluno devera
REM executar o run.bat antes de iniciar os testes.
REM
REM O parametro -T desabilita a alocacao de um terminal
REM interativo dentro do container.

echo [3/4] Verificando o container...
echo.

echo Versao do Node.js:

%DCCMD% exec -T %SERVICO% node --version

if errorlevel 1 (
    echo ERRO: Container ou Node.js indisponivel.
    echo Execute run.bat antes de iniciar os testes.
    goto erro
)

echo.
echo Versao do NPM:

%DCCMD% exec -T %SERVICO% npm --version

if errorlevel 1 (
    echo ERRO: NPM indisponivel.
    goto erro
)

echo.

REM Verifica se o Jest esta instalado no projeto.
REM
REM O comando NPM LS consulta as dependencias instaladas.
REM
REM O parametro --depth=0 limita a verificacao
REM as dependencias diretas do projeto.

echo Verificando a instalacao do Jest...

%DCCMD% exec -T -w /app %SERVICO% npm ls jest --depth=0 >nul 2>&1

if errorlevel 1 (
    echo ERRO: Jest nao instalado corretamente.
    echo Execute run.bat para instalar as dependencias.
    goto erro
)

echo Jest disponivel.
echo Container disponivel.
echo.

REM ============================================================
REM 4. EXECUTAR OS TESTES AUTOMATIZADOS
REM ============================================================
REM O comando NPM TEST executa o script test definido
REM no arquivo package.json.
REM
REM O parametro -T desabilita a alocacao de um terminal
REM interativo dentro do container.
REM
REM O parametro -w /app define o diretorio de trabalho
REM dentro do container.
REM
REM O parametro -- separa os argumentos do NPM dos
REM argumentos adicionais enviados ao Jest.
REM
REM O parametro --colors habilita a exibicao colorida
REM dos resultados dos testes.
REM
REM O parametro %%* representa todos os argumentos adicionais
REM informados pelo usuario ao executar este arquivo.
REM
REM Dessa forma, nao e necessario alterar este script
REM para utilizar outras funcionalidades do Jest.

echo [4/4] Executando o Jest...
echo.
echo ============================================================
echo                  RESULTADOS DA EXECUCAO
echo ============================================================
echo.

REM Verifica se o usuario solicitou a documentacao
REM completa do Jest.
REM
REM A opcao --jest-help e uma opcao deste arquivo BAT,
REM sendo convertida para o parametro --help do Jest.

if /I "%~1"=="--jest-help" goto jest_help

REM O modo watchAll utiliza um terminal interativo.
REM Quando informado como primeiro argumento, executa
REM o Jest sem o parametro -T do Docker Compose.

if /I "%~1"=="--watchAll" goto jest_watch

REM ============================================================
REM EXECUCAO NORMAL DO JEST
REM ============================================================

%DCCMD% exec -T -w /app %SERVICO% npm test -- --colors %*

REM Armazena imediatamente o codigo de retorno do comando.

set "RESULTADO=%ERRORLEVEL%"

goto verificar_resultado

REM ============================================================
REM EXIBIR A DOCUMENTACAO COMPLETA DO JEST
REM ============================================================
REM Este bloco e utilizado quando o aluno executa:
REM
REM     test.bat --jest-help
REM
REM A documentacao apresentada e fornecida pela propria
REM versao do Jest instalada no projeto.

:jest_help

%DCCMD% exec -T -w /app %SERVICO% npm test -- --help

set "RESULTADO=%ERRORLEVEL%"

goto verificar_resultado

REM ============================================================
REM EXECUTAR O JEST EM MODO DE MONITORAMENTO
REM ============================================================
REM Este bloco e utilizado quando o aluno executa:
REM
REM     test.bat --watchAll
REM
REM Diferentemente da execucao normal, este modo utiliza
REM um terminal interativo.
REM
REM O Jest monitora alteracoes nos arquivos e executa
REM novamente os testes.
REM
REM O parametro --forceExit=false desabilita a finalizacao
REM forcada presente no script test do package.json.
REM
REM O monitoramento pode ser encerrado pressionando Q
REM na interface interativa do Jest ou utilizando CTRL+C.
REM
REM Quando combinar outros parametros com --watchAll,
REM informe --watchAll como primeiro argumento.

:jest_watch

echo Modo de monitoramento de testes habilitado.
echo Pressione Q ou CTRL+C para encerrar.
echo.

%DCCMD% exec -w /app %SERVICO% npm test -- --colors %* --forceExit=false

set "RESULTADO=%ERRORLEVEL%"

goto verificar_resultado

REM ============================================================
REM VERIFICAR O RESULTADO DA EXECUCAO
REM ============================================================
REM O codigo de retorno indica o resultado do comando.
REM
REM Codigo 0:
REM     Comando executado com sucesso.
REM
REM Codigo diferente de 0:
REM     Falha nos testes ou na execucao do comando.
REM
REM O codigo foi armazenado imediatamente apos a execucao
REM porque outros comandos podem alterar o ERRORLEVEL.

:verificar_resultado

if not "%RESULTADO%"=="0" goto testes_falharam

REM ============================================================
REM EXECUCAO CONCLUIDA COM SUCESSO
REM ============================================================
REM A mensagem abaixo tambem contempla comandos que nao
REM executam testes, como --jest-help, --listTests
REM e --clearCache.

echo.
echo ============================================================
echo            EXECUCAO CONCLUIDA COM SUCESSO
echo ============================================================
echo.
echo Codigo de retorno: %RESULTADO%
echo.

REM Mantem a janela aberta para que o aluno possa analisar
REM os resultados apresentados pelo Jest.

pause

REM Encerra o script indicando sucesso.

endlocal
exit /b 0

REM ============================================================
REM FALHA NA EXECUCAO DOS TESTES
REM ============================================================
REM As mensagens detalhadas do Jest permanecem no console,
REM permitindo identificar:
REM
REM - Testes que falharam.
REM - Valores esperados e valores retornados.
REM - Erros de sintaxe.
REM - Excecoes ocorridas durante a execucao.
REM - Problemas de conexao com a API.
REM - Problemas de configuracao dos testes.

:testes_falharam

echo.
echo ============================================================
echo              FALHA NA EXECUCAO DO JEST
echo ============================================================
echo.
echo Codigo de retorno: %RESULTADO%
echo.
echo Analise as mensagens apresentadas pelo Jest.
echo Verifique o codigo-fonte e os arquivos de teste.
echo.
echo Consulte tambem o console do run.bat para identificar
echo possiveis erros ocorridos na aplicacao Node.js.
echo.
echo Para acompanhar os logs da aplicacao, execute:
echo.
echo     run.bat logs
echo.

REM Mantem a janela aberta para analise dos erros.

pause

REM Encerra o script preservando o codigo de retorno
REM original da execucao do Jest.
REM
REM Isso permite que outros scripts ou ferramentas
REM identifiquem automaticamente uma falha.

endlocal & exit /b %RESULTADO%

REM ============================================================
REM EXIBIR AS OPCOES DE AJUDA
REM ============================================================
REM Este bloco apresenta as principais formas de utilizacao
REM do script, sem exigir que o Docker esteja em execucao.
REM
REM As seguintes opcoes direcionam a execucao para este bloco:
REM
REM     test.bat ajuda
REM     test.bat --help
REM     test.bat /?

:ajuda

echo.
echo ============================================================
echo              CURSO DE PROGRAMADOR WEB
echo              AJUDA - TESTES AUTOMATIZADOS
echo ============================================================
echo.
echo OPCOES DE EXECUCAO
echo ------------------------------------------------------------
echo.
echo test.bat
echo     Executa todos os testes automatizados.
echo.
echo test.bat health
echo     Executa os testes cujos caminhos contenham health.
echo.
echo test.bat usuario.test.js
echo     Executa os testes do arquivo informado.
echo.
echo test.bat --coverage
echo     Executa os testes e gera o relatorio de cobertura.
echo.
echo test.bat --listTests
echo     Lista os arquivos de teste sem executa-los.
echo.
echo test.bat --verbose
echo     Apresenta os resultados detalhados dos testes.
echo.
echo test.bat --watchAll
echo     Monitora alteracoes e executa novamente os testes.
echo     Deve ser informado como primeiro argumento.
echo.
echo test.bat --testNamePattern="Healthcheck"
echo     Executa testes pelo nome informado.
echo.
echo test.bat --detectOpenHandles
echo     Identifica recursos que permanecem abertos.
echo.
echo test.bat --clearCache
echo     Limpa o cache do Jest.
echo.
echo test.bat --jest-help
echo     Exibe a documentacao completa do Jest.
echo.
echo test.bat ajuda
echo test.bat --help
echo test.bat /?
echo     Exibem esta mensagem de ajuda.
echo.
echo ============================================================
echo COMBINACAO DE PARAMETROS
echo ============================================================
echo.
echo test.bat health --verbose
echo     Executa testes de health com resultados detalhados.
echo.
echo test.bat usuario --coverage
echo     Executa testes de usuario e gera a cobertura.
echo.
echo test.bat --coverage --verbose
echo     Executa todos os testes com cobertura e detalhes.
echo.
echo test.bat --watchAll health
echo     Monitora continuamente os testes de health.
echo.
echo ============================================================
echo COMANDOS COMPLEMENTARES
echo ============================================================
echo.
echo run.bat
echo     Prepara e inicializa o ambiente completo.
echo.
echo run.bat iniciar
echo     Inicializa sem reinstalar as dependencias.
echo.
echo run.bat atualizar
echo     Instala dependencias conforme o package.json.
echo.
echo run.bat logs
echo     Exibe as mensagens e os erros da aplicacao.
echo.
echo run.bat status
echo     Exibe a situacao atual do container.
echo.
echo stop.bat
echo     Encerra o ambiente de desenvolvimento.
echo.
echo ============================================================
echo OBSERVACOES
echo ============================================================
echo.
echo O ambiente deve estar inicializado para executar os testes.
echo.
echo Utilize um terminal separado do run.bat para executar
echo o test.bat e acompanhar simultaneamente os logs da API.
echo.
echo A ajuda deste script pode ser consultada sem o Docker.
echo.
echo ============================================================
echo.

endlocal
exit /b 0

REM ============================================================
REM TRATAMENTO DE ERROS DO AMBIENTE
REM ============================================================
REM Este bloco centraliza o tratamento das falhas ocorridas
REM antes da execucao dos testes automatizados.
REM
REM Exemplos:
REM
REM - Docker nao instalado.
REM - Docker Desktop nao inicializado.
REM - Docker Compose indisponivel.
REM - Arquivos de configuracao ausentes.
REM - Container parado.
REM - Node.js ou NPM indisponivel.
REM - Jest nao instalado corretamente.

:erro

echo.
echo ============================================================
echo          NAO FOI POSSIVEL EXECUTAR OS TESTES
echo ============================================================
echo.
echo Verifique as mensagens de erro apresentadas.
echo.
echo Para preparar e inicializar o ambiente, execute:
echo.
echo     run.bat
echo.
echo Para verificar a situacao do ambiente, execute:
echo.
echo     run.bat status
echo.
echo Para consultar os logs da aplicacao, execute:
echo.
echo     run.bat logs
echo.
echo Para consultar as opcoes de execucao, execute:
echo.
echo     test.bat ajuda
echo.
echo ============================================================
echo.

REM Mantem a janela aberta para analise dos erros.

pause

REM Encerra o script indicando falha.

endlocal
exit /b 1

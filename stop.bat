
@echo off

REM ============================================================
REM CURSO DE PROGRAMADOR WEB
REM ENCERRAMENTO DO AMBIENTE - NODE.JS + MONGODB
REM ============================================================
REM
REM OBJETIVO:
REM
REM Encerrar o ambiente de desenvolvimento utilizando Docker,
REM preservando o codigo-fonte e os dados do MongoDB.
REM
REM ============================================================
REM OPCOES DE EXECUCAO
REM ============================================================
REM
REM stop.bat
REM     Interrompe a execucao do container, sem remove-lo.
REM     Preserva as dependencias instaladas e permite uma
REM     inicializacao mais rapida na proxima utilizacao.
REM
REM stop.bat remover
REM     Interrompe e remove os containers e a rede do projeto.
REM     Preserva as imagens Docker e os dados do MongoDB.
REM     O volume anonimo de node_modules pode nao ser
REM     reutilizado na proxima inicializacao.
REM
REM stop.bat status
REM     Exibe a situacao atual dos containers do projeto.
REM
REM stop.bat ajuda
REM     Exibe as opcoes de utilizacao deste script.
REM
REM stop.bat --help
REM     Equivalente a opcao ajuda.
REM
REM ============================================================
REM EXEMPLOS DE UTILIZACAO
REM ============================================================
REM
REM ENCERRAR O AMBIENTE AO FINAL DA AULA:
REM
REM     stop.bat
REM
REM REINICIAR O AMBIENTE NA PROXIMA AULA:
REM
REM     run.bat iniciar
REM
REM REMOVER OS CONTAINERS DO PROJETO:
REM
REM     stop.bat remover
REM
REM RECRIAR O AMBIENTE APOS A REMOCAO:
REM
REM     run.bat
REM
REM VERIFICAR A SITUACAO DO CONTAINER:
REM
REM     stop.bat status
REM
REM ============================================================
REM OBSERVACOES
REM ============================================================
REM
REM - O modo padrao utiliza o comando docker compose stop.
REM
REM - O modo remover utiliza o comando docker compose down.
REM
REM - Nenhuma opcao remove o codigo-fonte da aplicacao.
REM
REM - Nenhuma opcao remove os dados da pasta mongo-data.
REM
REM - Nenhuma opcao remove as imagens Docker.
REM
REM - Este script nao utiliza o parametro --volumes,
REM   evitando a exclusao intencional dos volumes Docker.
REM
REM - O encerramento do container interrompe a API Node.js,
REM   o MongoDB e os demais processos internos.
REM
REM ============================================================

REM Limita o escopo das variaveis de ambiente a este script.
setlocal EnableExtensions DisableDelayedExpansion

REM Garante que o script seja executado a partir do diretorio
REM onde o proprio arquivo stop.bat esta localizado.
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

REM Define o tempo de encerramento gracioso dos processos.
REM O valor e informado em segundos.
set "TIMEOUT=30"

REM Recupera o modo de execucao informado pelo usuario.
set "MODO=%~1"

REM Caso nenhum parametro seja informado, utiliza
REM o modo normal de encerramento.
if not defined MODO set "MODO=normal"

REM ============================================================
REM VALIDAR OS PARAMETROS INFORMADOS
REM ============================================================
REM O parametro /I realiza comparacoes sem diferenciar
REM letras maiusculas de letras minusculas.

if /I "%MODO%"=="ajuda" goto ajuda
if /I "%MODO%"=="--help" goto ajuda
if /I "%MODO%"=="/?" goto ajuda

if /I "%MODO%"=="normal" goto parametros_validos
if /I "%MODO%"=="remover" goto parametros_validos
if /I "%MODO%"=="status" goto parametros_validos

echo.
echo ERRO: Opcao de execucao invalida: "%MODO%"
echo.
echo Execute stop.bat ajuda para consultar as opcoes disponiveis.
echo.

endlocal
exit /b 1

:parametros_validos

cls

echo.
echo ============================================================
echo              CURSO DE PROGRAMADOR WEB
echo              ENCERRAMENTO DO AMBIENTE
echo ============================================================
echo.
echo Modo de execucao: %MODO%
echo.

REM ============================================================
REM 1. VERIFICAR A INSTALACAO DO DOCKER
REM ============================================================
REM O comando WHERE verifica se o executavel do Docker esta
REM disponivel nas pastas definidas na variavel PATH.

echo [1/4] Verificando a instalacao do Docker...

where docker >nul 2>&1

if errorlevel 1 (
    echo ERRO: Docker nao encontrado.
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
REM o arquivo de configuracao do projeto existe.

echo [2/4] Verificando o Docker Compose...

%DCCMD% version >nul 2>&1

if errorlevel 1 (
    echo ERRO: Docker Compose indisponivel.
    goto erro
)

if not exist "docker-compose.yml" (
    echo ERRO: Arquivo docker-compose.yml nao encontrado.
    goto erro
)

echo Docker Compose disponivel.
echo.

REM O modo STATUS apenas consulta a situacao do ambiente.
REM Nenhum container sera interrompido ou removido.

if /I "%MODO%"=="status" goto status

REM ============================================================
REM 3. ENCERRAR O AMBIENTE
REM ============================================================

echo [3/4] Encerrando o ambiente Docker...
echo.

REM Direciona a execucao conforme a opcao informada.

if /I "%MODO%"=="remover" goto remover_container

REM ============================================================
REM MODO NORMAL - DOCKER COMPOSE STOP
REM ============================================================
REM O comando STOP interrompe a execucao do container,
REM mas preserva sua estrutura e os volumes associados.
REM
REM Isso permite reiniciar o ambiente sem recriar o
REM container ou reinstalar as dependencias.
REM
REM O parametro -t informa o tempo maximo concedido aos
REM processos para realizarem um encerramento gracioso.
REM
REM Esse intervalo e importante para permitir que o MongoDB
REM finalize suas operacoes antes de ser interrompido.
REM
REM Caso os processos nao terminem dentro desse intervalo,
REM o Docker podera forcar seu encerramento.

echo Interrompendo o container sem remove-lo...

%DCCMD% stop -t %TIMEOUT% %SERVICO%

if errorlevel 1 (
    echo ERRO: Nao foi possivel interromper o container.
    goto erro
)

echo Container interrompido com sucesso.
echo.

goto verificar_status

REM ============================================================
REM MODO REMOVER - DOCKER COMPOSE DOWN
REM ============================================================
REM O comando DOWN interrompe e remove os containers
REM e as redes gerenciadas pelo projeto Docker Compose.
REM
REM As imagens Docker permanecem armazenadas localmente.
REM
REM Os dados do MongoDB permanecem na pasta mongo-data,
REM pois essa pasta esta associada a um volume do tipo
REM bind mount.
REM
REM O volume anonimo de node_modules pode permanecer
REM armazenado, mas nao sera necessariamente reutilizado
REM quando o container for recriado.
REM
REM Por isso, apos utilizar este modo, recomenda-se
REM executar run.bat em vez de run.bat iniciar.

:remover_container

echo ATENCAO:
echo Os containers e a rede do projeto serao removidos.
echo O codigo-fonte e os dados do MongoDB serao preservados.
echo.

REM Solicita confirmacao antes de remover os containers.
REM
REM O parametro /C define as respostas permitidas.
REM O parametro /N oculta a apresentacao automatica
REM das opcoes.
REM O parametro /M define a mensagem apresentada.
REM
REM S corresponde ao codigo de retorno 1.
REM N corresponde ao codigo de retorno 2.

choice /C SN /N /M "Confirma a remocao dos containers? [S/N] "

if errorlevel 3 goto erro
if errorlevel 2 goto cancelado
if not errorlevel 1 goto cancelado

echo.
echo Removendo os containers e a rede do projeto...

%DCCMD% down -t %TIMEOUT%

if errorlevel 1 (
    echo ERRO: Nao foi possivel remover o ambiente.
    goto erro
)

echo Containers removidos com sucesso.
echo.

REM ============================================================
REM 4. VERIFICAR A SITUACAO FINAL
REM ============================================================
REM O comando PS apresenta informacoes sobre os containers.
REM
REM O parametro -a inclui containers em execucao e parados.
REM
REM No modo normal, o container deve aparecer como encerrado.
REM No modo remover, ele nao deve aparecer na listagem.

:verificar_status

echo [4/4] Verificando a situacao final do ambiente...
echo.

%DCCMD% ps -a

if errorlevel 1 (
    echo ERRO: Nao foi possivel consultar o estado do ambiente.
    goto erro
)

REM ============================================================
REM FINALIZACAO COM SUCESSO
REM ============================================================

echo.
echo ============================================================
echo           AMBIENTE ENCERRADO COM SUCESSO
echo ============================================================
echo.
echo O codigo-fonte e os dados do MongoDB foram preservados.
echo.

REM Apresenta a orientacao adequada para a proxima execucao.

if /I "%MODO%"=="remover" (

    echo Para recriar o ambiente e instalar as dependencias:
    echo.
    echo     run.bat

) else (

    echo Para iniciar novamente sem reinstalar as dependencias:
    echo.
    echo     run.bat iniciar

)

echo.
echo ============================================================
echo.

endlocal
exit /b 0

REM ============================================================
REM EXIBIR A SITUACAO DO AMBIENTE
REM ============================================================
REM Este bloco e utilizado quando o aluno executa:
REM
REM     stop.bat status
REM
REM Nenhum container sera interrompido ou removido.

:status

echo.
echo ============================================================
echo              SITUACAO DO AMBIENTE DOCKER
echo ============================================================
echo.

%DCCMD% ps -a

set "RESULTADO=%ERRORLEVEL%"

echo.

REM Preserva o codigo de retorno do Docker Compose.

endlocal & exit /b %RESULTADO%

REM ============================================================
REM OPERACAO CANCELADA
REM ============================================================
REM Este bloco e utilizado quando o usuario nao confirma
REM a remocao dos containers.

:cancelado

echo.
echo Operacao cancelada pelo usuario.
echo Nenhum container foi removido.
echo.

endlocal
exit /b 0

REM ============================================================
REM EXIBIR AS OPCOES DE AJUDA
REM ============================================================
REM A ajuda pode ser consultada mesmo sem o Docker instalado.

:ajuda

echo.
echo ============================================================
echo              CURSO DE PROGRAMADOR WEB
echo              AJUDA - ENCERRAMENTO DO AMBIENTE
echo ============================================================
echo.
echo stop.bat
echo     Interrompe o container sem remove-lo.
echo.
echo stop.bat remover
echo     Interrompe e remove os containers e a rede do projeto.
echo.
echo stop.bat status
echo     Exibe a situacao atual dos containers.
echo.
echo stop.bat ajuda
echo     Exibe esta mensagem de ajuda.
echo.
echo stop.bat --help
echo     Exibe esta mensagem de ajuda.
echo.
echo run.bat iniciar
echo     Reinicia o ambiente sem reinstalar as dependencias.
echo.
echo run.bat
echo     Prepara e inicializa o ambiente completo.
echo.
echo ============================================================
echo.

endlocal
exit /b 0

REM ============================================================
REM TRATAMENTO DE ERROS
REM ============================================================
REM Este bloco centraliza o tratamento das falhas ocorridas
REM durante o encerramento do ambiente.
REM
REM O comando PAUSE mantem a janela aberta para que o aluno
REM possa analisar as mensagens antes de fechar o console.
REM
REM O comando EXIT /B 1 encerra o script indicando erro.

:erro

echo.
echo ============================================================
echo          FALHA NO ENCERRAMENTO DO AMBIENTE
echo ============================================================
echo.
echo Verifique as mensagens de erro apresentadas.
echo.
echo Comandos que podem auxiliar no diagnostico:
echo.
echo     docker compose ps -a
echo     docker compose logs --tail 100 %SERVICO%
echo.
echo ============================================================
echo.

pause

endlocal
exit /b 1

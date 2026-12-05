# Baixador Rápido do Google Drive para Windows (`BaixarDrive.bat`)

Uma ferramenta portátil para Windows que permite **baixar arquivos ou pastas inteiras do Google Drive direto para o seu computador**, sem passar pela lentidão do navegador e sem esperar o Google Drive compactar tudo em vários arquivos `.zip` (que costumam dar erro no meio do download).

Basta copiar o link do arquivo ou da pasta compartilhada, abrir o script e escolher exatamente o que você quer baixar.

## O que ele faz

* **Sem compactação em `.zip`:** Baixa os arquivos originais diretamente, preservando a estrutura de subpastas.
* **Configuração automática no 1º uso:** Se o `rclone` ainda não estiver instalado no seu PC, o próprio script baixa a versão portátil e abre o navegador uma única vez para você autorizar sua conta Google.
* **Detecção automática do `Ctrl+C`:** Se você já copiou o link do Google Drive antes de abrir o programa, ele detecta sozinho — basta apertar **Enter**.
* **Escolha visual do que baixar:** Ao colar o link de uma pasta, abre uma janela onde você pode digitar para filtrar pelo nome, marcar apenas os arquivos que precisa (ou apertar `Ctrl+A` para selecionar tudo) e clicar em **OK**.
* **Download acelerado:** Usa até 8 transferências simultâneas para aproveitar toda a velocidade da sua internet.

## Como usar

1. Baixe o arquivo **`Baixar_GDrive.bat`** deste repositório e salve em qualquer pasta do seu PC.
2. Copie o link do arquivo ou da pasta do Google Drive (`Ctrl+C`).
3. Dê dois cliques em **`Baixar_GDrive.bat`**.
   * *No primeiro uso, aguarde alguns segundos enquanto ele configura o `rclone` e faça login na janela do navegador que abrir para liberar o acesso ao Drive.*
4. Aperte **Enter** para confirmar o link detectado no seu `Ctrl+C` (ou cole outro link).
5. Se for uma pasta, selecione na janela que abrir quais arquivos deseja baixar e clique em **OK**.
6. Ao terminar, a pasta **`EXPORT`** abrirá automaticamente com todos os seus arquivos.

## Requisitos

* Windows 10 ou Windows 11 com acesso à internet.
* *Nota:* Na primeira execução, o Windows SmartScreen pode exibir um aviso por ser um script baixado da internet — basta clicar em **Mais informações** > **Executar assim mesmo**.

# PS2-Game-Bench

🇺🇸 **[English](#english)** | 🇧🇷 **[Português](#português)**

---

## English

> **Disclaimer:** Personal automation utility built with AI assistance and shared **as-is**, without warranty or active support.

Lightweight Windows PowerShell CLI inspired by **PFS BatchKit Manager** for PlayStation 2 internal HDD management over Ethernet. It combines fast batch game transfers via **HDL Server** (`hdl_dump`) with one-key access to the **WSL2 NBD-to-iSCSI bridge** (`~/ps2.sh`) for managing OPL assets (`ART`, `.cfg`, cheats) and 3D Browser 2.0 partition icons via **PFS2 HDD Manager**.

### Features

- **Batch HDL Transfer (`[1]`):** Scans your configured games folder, automatically converts CD images (`.cue` + single or multi-track `.bin` via `binmerge` + `bchunk`), extracts Game IDs via `hdl_dump cdvd_info2`, looks up clean official titles in `TitlesDB_PS2_English.txt`, and transfers CD/DVD5/DVD9 queues at ~5 MB/s with live progress bar, speed, and ETA.
- **Optional File Renaming:** Choose whether to standardize files on disk to `Title [ID].iso` or keep your original filenames untouched (internal APA partition titles are always sanitized).
- **WSL2 NBD Bridge Launcher (`[2]`):** Launches `~/ps2.sh` inside WSL2 Ubuntu to mount the PS2 HDD over iSCSI (**[PFS2 HDD Manager](https://github.com/GDX-X/PFS2-HDD-Manager)** is recommended for managing covers, `.cfg`, cheats, and 3D icons).
- **Interactive Settings & Bilingual UI (`[3]`):** Built-in **English (`EN`)** and **Portuguese (`pt_BR`)** support with persistent `config.json` and detailed session logs under `.\log\`.

### Folder Structure & Required Third-Party Files

This repository only hosts the launcher, PowerShell script, and language files. Before running `launcher.bat` (or download a pre-packaged archive from **Releases**), place the required external binaries and database in the folders below:

```text
PS2-Game-Bench/
├── launcher.bat
├── PS2-Game-Bench.ps1
├── data/
│   ├── TitlesDB_PS2_English.txt   <-- Download from OPL-Games-Infos-Database-Project
│   └── lang/
│       ├── EN.json
│       └── pt_BR.json
├── tools/
│   ├── hdl_dump.exe               <-- Download from ps2homebrew/hdl-dump
│   ├── bchunk.exe                 <-- Download from extramaster/bchunk (Windows build)
│   └── binmerge.exe               <-- Download from putnam/binmerge
├── Games/                         <-- Created automatically on first run
└── log/                           <-- Created automatically on first run
```

### Usage

1. On your PS2, launch **HDL Server** (`HDLD_SVR.ELF` or OPL built-in HDL Server) for game transfers, or **OPL / RiptOPL NBD Server** for PFS2 HDD Manager access.
2. Double-click **`launcher.bat`** (automatically requests Administrator privileges).
3. Complete the **First-Time Setup** (Language, PS2 IP, Games Folder, and ISO renaming preference).
4. Choose **`[1]` HDL Transfer** for batch installs or **`[2]` NBD (ps2.sh via WSL2)** to mount the HDD and open **[PFS2 HDD Manager](https://github.com/GDX-X/PFS2-HDD-Manager)**.

### Credits & Third-Party Projects

- **[PFS2 HDD Manager](https://github.com/GDX-X/PFS2-HDD-Manager)** by **GDX-X:** Recommended Windows manager for OPL artwork, `.cfg` files, and 3D icons over NBD/iSCSI.
- **[PFS BatchKit Manager](https://github.com/GDX-X/PFS-BatchKit-Manager):** Inspiration for the workflow and combined HDL + NBD management concept.
- **[OPL Games Infos Database Project (`TitlesDB_PS2_English.txt`)](https://github.com/GDX-X/OPL-Games-Infos-Database-Project)** by **GDX-X:** Official PS2 Game ID to Title lookup database.
- **[hdl_dump (`ps2homebrew/hdl-dump`)](https://github.com/ps2homebrew/hdl-dump):** Command-line PS2 HDL partition installer and `cdvd_info2` metadata reader (GPL-2.0).
- **[bchunk (`extramaster/bchunk` Windows build)](https://github.com/extramaster/bchunk)** / **[original (`hessu/bchunk`)](https://github.com/hessu/bchunk):** Converts `.bin`/`.cue` CD images into `.iso` tracks (GPL-2.0).
- **[binmerge](https://github.com/putnam/binmerge)** by **putnam:** Merges multi-track `.bin`/`.cue` sets into a single `.bin`/`.cue` pair prior to conversion (MIT).
- **[Tutorial-PS2-Windows-NBD-WSL2-iSCSI](https://github.com/kevin8082/Tutorial-PS2-Windows-NBD-WSL2-iSCSI):** Companion guide for setting up the WSL2 custom NBD kernel and `~/ps2.sh` bridge on Windows 11.

---

## Português

> **Aviso:** Utilitário pessoal de automação desenvolvido com auxílio de IA e compartilhado **no estado em que se encontra (*as-is*)**, sem garantia ou suporte ativo.

CLI leve em PowerShell para Windows inspirada no **PFS BatchKit Manager** para gerenciamento do HD interno do PlayStation 2 via rede Ethernet. Combina transferências rápidas em lote via **HDL Server** (`hdl_dump`) com acesso direto à **ponte WSL2 NBD para iSCSI** (`~/ps2.sh`) para gerenciar capas (`ART`), `.cfg`, cheats do OPL e ícones 3D do Browser 2.0 pelo **PFS2 HDD Manager**.

### Funcionalidades

- **Transferência HDL em Lote (`[1]`):** Varre a pasta de jogos configurada, converte automaticamente imagens de CD (`.cue` + `.bin` único ou multi-track via `binmerge` + `bchunk`), extrai o Game ID via `hdl_dump cdvd_info2`, busca o título oficial no `TitlesDB_PS2_English.txt` e transfere filas de CD/DVD5/DVD9 a ~5 MB/s com barra de progresso, velocidade e ETA em tempo real.
- **Renomeação Opcional de Arquivos:** Permite escolher entre padronizar os arquivos no disco para `Titulo [ID].iso` ou manter os nomes originais intactos (os títulos internos nas partições APA são sempre sanitizados).
- **Atalho para Ponte NBD via WSL2 (`[2]`):** Executa `~/ps2.sh` no Ubuntu (WSL2) para montar o HD do PS2 via iSCSI (o **[PFS2 HDD Manager](https://github.com/GDX-X/PFS2-HDD-Manager)** é recomendado para gerenciar capas, `.cfg`, cheats e ícones 3D).
- **Configurações Interativas e Interface Bilíngue (`[3]`):** Suporte nativo em **Inglês (`EN`)** e **Português (`pt_BR`)** com arquivo persistente `config.json` e logs detalhados em `.\log\`.

### Estrutura de Pastas e Arquivos de Terceiros Obrigatórios

Este repositório hospeda apenas o inicializador, o script PowerShell e os arquivos de idioma. Antes de executar o `launcher.bat` (ou baixe um pacote já montado na aba **Releases**), coloque os executáveis externos e a base de títulos nas pastas indicadas abaixo:

```text
PS2-Game-Bench/
├── launcher.bat
├── PS2-Game-Bench.ps1
├── data/
│   ├── TitlesDB_PS2_English.txt   <-- Baixar de OPL-Games-Infos-Database-Project
│   └── lang/
│       ├── EN.json
│       └── pt_BR.json
├── tools/
│   ├── hdl_dump.exe               <-- Baixar de ps2homebrew/hdl-dump
│   ├── bchunk.exe                 <-- Baixar de extramaster/bchunk (build Windows)
│   └── binmerge.exe               <-- Baixar de putnam/binmerge
├── Games/                         <-- Criada automaticamente na primeira execução
└── log/                           <-- Criada automaticamente na primeira execução
```

### Como Usar

1. No PS2, inicie o **HDL Server** (`HDLD_SVR.ELF` ou o HDL Server embutido no OPL) para transferir jogos, ou o **NBD Server (OPL / RiptOPL)** para acessar via PFS2 HDD Manager.
2. Dê duplo clique em **`launcher.bat`** (solicita permissão de Administrador automaticamente).
3. Conclua a **Configuração Inicial** (Idioma, IP do PS2, Pasta dos Jogos e preferência de renomeação de ISOs).
4. Escolha **`[1]` Transferencia HDL** para instalar em lote ou **`[2]` NBD (ps2.sh via WSL2)** para montar o HD e abrir o **[PFS2 HDD Manager](https://github.com/GDX-X/PFS2-HDD-Manager)**.

### Créditos e Projetos de Terceiros

- **[PFS2 HDD Manager](https://github.com/GDX-X/PFS2-HDD-Manager)** por **GDX-X:** Gerenciador Windows recomendado para capas do OPL, arquivos `.cfg` e ícones 3D via NBD/iSCSI.
- **[PFS BatchKit Manager](https://github.com/GDX-X/PFS-BatchKit-Manager):** Inspiração para o fluxo de trabalho e conceito unificado de gerenciamento HDL + NBD.
- **[OPL Games Infos Database Project (`TitlesDB_PS2_English.txt`)](https://github.com/GDX-X/OPL-Games-Infos-Database-Project)** por **GDX-X:** Base oficial de consulta de Game ID para título de PS2.
- **[hdl_dump (`ps2homebrew/hdl-dump`)](https://github.com/ps2homebrew/hdl-dump):** Instalador de partições HDL via linha de comando e leitor de metadados `cdvd_info2` (GPL-2.0).
- **[bchunk (`extramaster/bchunk` build Windows)](https://github.com/extramaster/bchunk)** / **[original (`hessu/bchunk`)](https://github.com/hessu/bchunk):** Converte imagens de CD `.bin`/`.cue` em faixas `.iso` (GPL-2.0).
- **[binmerge](https://github.com/putnam/binmerge)** por **putnam:** Unifica conjuntos multi-track `.bin`/`.cue` em um único par `.bin`/`.cue` antes da conversão (MIT).
- **[Tutorial-PS2-Windows-NBD-WSL2-iSCSI](https://github.com/kevin8082/Tutorial-PS2-Windows-NBD-WSL2-iSCSI):** Guia complementar para configurar o kernel WSL2 com NBD e o script `~/ps2.sh` no Windows 11.

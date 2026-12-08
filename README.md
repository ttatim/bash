# Linux Essentials Installer

Script Bash para instalação inicial e essencial de aplicativos em distribuições Linux.

Este projeto detecta automaticamente a distribuição Linux (Debian, Ubuntu, Red Hat, Fedora, openSUSE, Arch e derivadas) e instala um conjunto de ferramentas essenciais para trabalho e desenvolvimento.

## O que é instalado

- **Google Chrome** (em Debian/Ubuntu e Fedora/RHEL)
- **Geany** (editor de texto/IDE leve)
- **Git**, curl, wget
- Ferramentas de desenvolvimento (build-essential / @development-tools)
- Utilitários comuns: htop, vim, nano, unzip, tree, etc.
- LibreOffice, VLC, Firefox (quando disponíveis nos repositórios)

## Distribuições suportadas

- Debian e derivadas (Ubuntu, Linux Mint, Pop!_OS, etc.)
- Red Hat e derivadas (Fedora, RHEL, CentOS, Rocky Linux, AlmaLinux)
- openSUSE
- Arch Linux e derivadas (Manjaro, EndeavourOS)

## Como usar

1. Clone o repositório:
   ```bash
   git clone https://github.com/ttatim/bash.git
   cd bash
   ```

2. Torne o script executável e execute com privilégios de root:
   ```bash
   chmod +x install.sh
   sudo ./install.sh
   ```

## Requisitos

- Sistema Linux com acesso root (sudo)
- Conexão com a internet
- Arquitetura preferencialmente amd64/x86_64 (Chrome tem suporte limitado em outras)

## Notas

- O script atualiza a lista de pacotes antes de instalar.
- Alguns pacotes podem variar de nome conforme a distribuição.
- Para Arch Linux, o Google Chrome precisa ser instalado manualmente (via AUR ou Flatpak).
- Em caso de problemas, verifique os logs e dependências.

## Contribuição

Sinta-se à vontade para abrir issues ou pull requests com melhorias, suporte a novas distribuições ou pacotes adicionais.

## Licença

Apache License 2.0

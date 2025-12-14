# FedDate 📅
FedDate is a robust, portable maintenance tool for Fedora Workstation (and Server). It automates updates, cleaning, security checks, and optimization tasks using `dnf` and `rpm`.

**Language / Idioma**: [English](#english-instructions) | [Português](#instruções-em-português)

---

## English Instructions

### Features
- **Portable**: Run it from anywhere.
- **Configurable**: Choose how you want logs (`file`, `stdout`, `none`) and recommendations.
- **Smart Recommendations**: Analyzes execution and suggests fixes (e.g., enabling firewall).
- **Comprehensive**: Handles System Updates, Cleaning, Security, Optimization, and **Flatpak** management.
- **Modes**: Standard, Zen (Menu), and Pro (Recipe-based).

### Installation
1.  Download or clone the repository.
2.  Run the installer:
    ```bash
    ./install_feddate.sh
    ```
3.  The command `feddate` will be available globally.

### Usage
- **Standard Routine**: Run automatic maintenance.
    ```bash
    feddate
    ```
- **Zen Mode**: Interactive menu.
    ```bash
    feddate zen
    ```
- **Pro Mode**: Use `feddate.pro` recipe file for fine-grained control.
    ```bash
    feddate pro
    ```
- **Uninstall**: Remove FedDate from your system.
    ```bash
    feddate uninstall
    ```

### Configuration
Edit `feddate/feddate.conf` (after installing inside the `feddate` folder) to change logging, colors, and language.

---

## Instruções em Português

### Funcionalidades
- **Portátil**: Executa a partir de qualquer pasta.
- **Configurável**: Controla os logs e recomendações.
- **Manutenção Fedora**: Utiliza `dnf` e `rpm` para gestão de pacotes e limpeza.
- **Suporte Flatpak**: Atualiza e limpa aplicações Flatpak.
- **Modos**: Standard, Zen (Menu) e Pro (Receita).

### Instalação
1.  Descarrega o repositório.
2.  Executa o instalador:
    ```bash
    ./install_feddate.sh
    ```
3.  O comando `feddate` ficará disponível no terminal.

### Utilização
- **Rotina Padrão**: Executa manutenção automática.
    ```bash
    feddate
    ```
- **Modo Zen**: Menu interativo.
    ```bash
    feddate zen
    ```
- **Modo Pro**: Usa o ficheiro `feddate.pro` para controlo avançado.
    ```bash
    feddate pro
    ```
- **Desinstalar**: Remove o FedDate do sistema.
    ```bash
    feddate uninstall
    ```

### Configuração
Edita o ficheiro `feddate/feddate.conf` (na pasta criada) para alterar logs, cores e idioma.

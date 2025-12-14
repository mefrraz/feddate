# Definições de Idioma Português (PT-PT)

# Cabeçalhos
MSG_HEADER_OS="SO"
MSG_HEADER_KERNEL="Kernel"
MSG_HEADER_CPU="CPU"
MSG_HEADER_GPU="GPU"
MSG_HEADER_MEMORY="Memória"

# Secções
MSG_SEC_UPDATE="Atualizar"
MSG_SEC_CLEAN="Limpar"
MSG_SEC_SECURITY="Segurança"
MSG_SEC_OPTIMIZE="Otimizar"

# Tarefas
MSG_TASK_PACMAN="Núcleo do Sistema (Pacman)"
MSG_TASK_AUR="Pacotes de Utilizador (AUR)"
MSG_TASK_DNF_UPDATE="Verificar Atualizações (DNF)"
MSG_TASK_DNF_UPGRADE="Atualização de Sistema (DNF)"
MSG_TASK_AUTOREMOVE="Remover Dependências Inúteis"
MSG_TASK_ANTIGRAVITY="Ferramenta Antigravity"
MSG_TASK_CACHE="Limpeza de Cache de Pacotes"
MSG_TASK_ORPHANS="Remoção de Dependências Órfãs"
MSG_TASK_INTEGRITY="Verificação de Integridade"
MSG_TASK_FIREWALL="Estado da Firewall (UFW)"
MSG_TASK_FONT="Reconstruir Cache de Fontes"
MSG_TASK_JOURNAL="Limpar Logs do Systemd (50M)"
MSG_TASK_GRUB="Reconstruir Configuração do GRUB"

# Mensagens
MSG_SKIP_INACTIVE="SALTAR (Inativo)"
MSG_SKIP_NOT_INSTALLED="SALTAR (UFW Não Instalado)"
MSG_REC_HEADER="Recomendações"
MSG_REC_FIREWALL="[Dica] A Firewall está inativa. Ativa para segurança"
MSG_REC_PACMAN="[Corrigir] Pacman falhou. Verifica a internet ou ficheiros de bloqueio"
MSG_REC_DNF="[Corrigir] DNF falhou. Verifica internet, sudo ou dnf.pid"
MSG_REC_CACHE="[Corrigir] Limpeza de cache falhou. Podes estar sem espaço."
MSG_ERR_GLOSSARY="Algumas tarefas falharam. Vê o"

# Setup Script
MSG_SETUP_INSTALLING="A instalar comando 'archdate'..."
MSG_SETUP_LINKING="A criar link"
MSG_SETUP_SUCCESS="Sucesso! Podes agora executar 'archdate' em qualquer lugar."
MSG_SETUP_ERR_LINK="Erro: Falha ao criar link simbólico."
MSG_SETUP_REMOVING="A remover comando 'archdate'..."
MSG_SETUP_REMOVED="Comando 'archdate' removido."
MSG_SETUP_REMOVED="Comando 'archdate' removido."
MSG_SETUP_NOT_INSTALLED="O comando não está instalado ou não é um link."
# Setup FedDate overrides
MSG_SETUP_INSTALLING="A instalar comando 'feddate'..."
MSG_SETUP_SUCCESS="Sucesso! Podes agora executar 'feddate' em qualquer lugar."
MSG_SETUP_REMOVING="A remover comando 'feddate'..."
MSG_SETUP_REMOVED="Comando 'feddate' removido."

# Novas Secções/Tarefas
MSG_SEC_BACKUP="Cópia de Segurança"
MSG_TASK_PKGLIST="Lista de Pacotes Instalados"
MSG_TASK_FAILED_UNITS="Verificar Serviços Falhados (Systemd)"
MSG_TASK_SYMLINKS="Verificar Hublinks Quebrados (Home)"

# Recomendações
MSG_REC_FAILED_UNITS="[Corrigir] Serviços falharam. Verifica: systemctl --failed"
MSG_REC_SYMLINKS="[Dica] Atalhos quebrados encontrados. Vê o log: "

# Zen Mode
MSG_ZEN_TITLE="Modo Zen - Escolha a Rotina"
MSG_ZEN_1="Rotina Completa"
MSG_ZEN_2="Apenas Atualizar"
MSG_ZEN_3="Apenas Limpar"
MSG_ZEN_4="Verificação de Segurança"
MSG_ZEN_5="Apenas Backup"
MSG_ZEN_0="Sair"
MSG_ZEN_PROMPT="Opção: "
MSG_ZEN_INVALID="Opção inválida."

# Pro Mode
MSG_PRO_TITLE="Modo Pro - Execução por configuração"
MSG_PRO_NOT_FOUND="Ficheiro de receita 'archdate.pro' não encontrado. A criar modelo..."
MSG_PRO_CREATED="Modelo criado. Edita 'archdate.pro' e executa novamente."
MSG_PRO_CONFIRM="Executar esta receita? [s/N] "
MSG_PRO_ABORT="Abortado."

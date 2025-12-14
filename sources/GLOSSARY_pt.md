# Glossário e Resolução de Problemas do ArchDate

## Códigos de Estado
- **[OK]**: A tarefa foi executada com sucesso. Nenhuma ação necessária.
- **[SKIP]**: A tarefa foi ignorada (saltada). Geralmente acontece se um serviço não está instalado, não está ativo ou não é necessário.
- **[FAILED]**: A tarefa encontrou um erro. Verifique os logs para detalhes.

## Funções e Resolução de Problemas

### Atualizar
- **Núcleo do Sistema (Pacman)**: Atualiza pacotes oficiais do Arch Linux.
    - *Se FALHAR*: Verifique a sua conexão à internet ou remova o arquivo de bloqueio (`sudo rm /var/lib/pacman/db.lck`).
- **Pacotes de Utilizador (AUR)**: Atualiza pacotes instalados pelo utilizador via AUR.
    - *Se FALHAR*: Verifique se o `yay` está configurado corretamente.
- **Ferramenta Antigravity**: Atualiza as ferramentas internas usadas por este sistema.
    - *Se SALTAR*: Já está na versão mais recente.

### Limpar
- **Limpeza de Cache de Pacotes**: Remove versões antigas de pacotes para poupar espaço.
    - *Se FALHAR*: Garanta que tem permissões.
- **Remoção de Dependências Órfãs**: Remove pacotes "órfãos".
    - *Se SALTAR*: Nenhum órfão encontrado (o sistema está limpo!).

### Segurança
- **Verificação de Integridade**: Verifica se os arquivos instalados correspondem à base de dados.
    - *Se FALHAR*: Alguns arquivos podem estar corrompidos. Execute `pacman -Qk` manualmente para ver quais.
- **Estado da Firewall (UFW)**: Verifica se a Firewall Descomplicada está ativa. 
    - *Se SALTAR*: A firewall está instalada mas INATIVA ou NÃO INSTALADA.
    - *Recomendação*: Instale (`sudo pacman -S ufw`) e ative (`sudo ufw enable`).

### Otimizar
- **Reconstruir Cache de Fontes**: Atualiza as listas de fontes.
    - *Se FALHAR*: Geralmente inofensivo, tente `fc-cache -fv` manualmente.
- **Limpar Logs do Systemd**: Limpa logs antigos do sistema.
    - *Se FALHAR*: Verifique se há serviços a bloquear o journal.
- **Reconstruir Configuração do GRUB**: Atualiza o menu de arranque.
    - *Se FALHAR*: Perigoso! Não reinicie até corrigir. Execute `sudo grub-mkconfig -o /boot/grub/grub.cfg` e verifique erros.

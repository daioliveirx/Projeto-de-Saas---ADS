# 1. Criar a VM (Ubuntu Server no VMware)

## Configuracao recomendada
O arquivo `Ubuntu 64-bit.ovf` do roteiro descreve esta maquina:

| Item | Valor |
|---|---|
| CPU | 2 |
| Memoria | 4 GB (o OVF usa ~8 GB; 4 GB ja basta) |
| Disco | 20 GB |
| Rede | NAT ou Bridge (Bridge deixa o IP acessivel na sua rede) |

> O OVF aponta para o disco `Ubuntu_64-bit-disk1.vmdk`, que **nao veio nos arquivos enviados**.
> Por isso o caminho abaixo instala o Ubuntu do zero, a partir da ISO.

## Passo a passo
1. Baixe o **Ubuntu Server LTS** (ISO) em https://ubuntu.com/download/server
2. No VMware: *File > New Virtual Machine > Typical > Installer disc image file (iso)*.
3. Escolha *Linux > Ubuntu 64-bit*, disco de 20 GB, 2 CPUs, 4 GB de RAM.
4. Inicie a VM e siga o instalador:
   - Idioma: English; teclado: o seu (ex.: Portuguese Brazil).
   - Tipo: **Ubuntu Server** (nao a versao "minimized").
   - Rede: deixe o DHCP automatico. Proxy: vazio.
   - Disco: *Use an entire disk* (aceite as sugestoes).
   - Perfil: nome do servidor `saas`, usuario `saas`, escolha uma senha.
   - Marque **Install OpenSSH server** (permite acessar pelo terminal do Windows).
   - Nao marque nenhum "featured snap".
5. Ao terminar, reinicie e entre com o usuario `saas`.

## Descobrir o IP e acessar por SSH
Na VM:
```bash
hostname -I
```
No Windows (PowerShell), troque pelo seu IP:
```bash
ssh saas@192.168.220.129
```
Trabalhar por SSH e mais comodo: da para copiar e colar comandos.

## Comandos basicos de Linux que voce vai usar
| Comando | Para que serve |
|---|---|
| `pwd` / `ls` / `cd pasta` | onde estou / listar / entrar na pasta |
| `nano arquivo` | editar arquivo (Ctrl+O salva, Ctrl+X sai) |
| `sudo comando` | executar como administrador |
| `systemctl status tomcat10` | ver se um servico esta rodando |
| `journalctl -u tomcat10 -n 50` | ultimas linhas do log do servico |

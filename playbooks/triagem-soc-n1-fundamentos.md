# Guia de triagem SOC N1: fundamentos

## 1. Tríade CIA

| Princípio | Pergunta | Cenário de impacto | Controle típico |
|---|---|---|---|
| Confidencialidade | Quem não deveria ver, viu? | Planilha com dados de clientes enviada ao destinatário errado | Criptografia, controle de acesso |
| Integridade | O dado foi alterado sem autorização? | Valor de um boleto adulterado | Hashing, assinatura digital |
| Disponibilidade | O serviço está acessível quando preciso? | Ransomware ou DDoS derruba um sistema | Backup, redundância |

## 2. Controles de segurança

### Por função

| Tipo | Objetivo | Exemplo |
|---|---|---|
| Preventivo | Impedir o incidente | Firewall, MFA |
| Detectivo | Identificar o que ocorre ou ocorreu | SIEM, IDS, revisão de logs |
| Corretivo | Restaurar após o incidente | Restauração de backup, aplicação de patch |
| Dissuasivo | Desencorajar a tentativa | Aviso de monitoramento, câmeras visíveis |
| Compensatório | Substituir um controle inviável | Segmentar um sistema que não pode ser atualizado |
| Diretivo | Determinar o comportamento | Política de uso aceitável |

### Por categoria

| Categoria | Exemplo |
|---|---|
| Técnico | Antivírus, criptografia, ACL |
| Gerencial | Análise de risco, políticas |
| Operacional | Treinamento, procedimentos de backup |
| Físico | Fechaduras, catracas, câmeras |

## 3. Criptografia, hashing e PKI

### Simétrica e assimétrica

| | Simétrica | Assimétrica |
|---|---|---|
| Chaves | Uma chave compartilhada | Par pública e privada |
| Velocidade | Rápida | Mais lenta |
| Uso comum | Grandes volumes de dados | Troca de chaves e assinatura |
| Exemplos | AES | RSA, ECC |

### Hashing

- Função de mão única: não há operação para reverter o hash.
- Qualquer alteração no dado muda o resultado, o que permite verificar integridade.
- Senhas: armazenar com **salt** único e algoritmo lento (bcrypt, scrypt, Argon2). O salt dificulta o uso de tabelas pré-computadas.
- MD5 e SHA-1 não são recomendados para segurança.

### PKI e TLS

- Um certificado digital associa uma chave pública a uma identidade.
- A autoridade certificadora (CA) assina o certificado.
- Cadeia de confiança: certificado do servidor, CA intermediária, CA raiz confiável.
- No TLS, o certificado autentica o servidor e a troca de chaves estabelece uma chave simétrica de sessão.
- Verificar: validade, nome do domínio, emissor e revogação.

## 4. Redes e análise de tráfego

TCP é orientado a conexão (SYN, SYN-ACK, ACK). UDP não estabelece conexão.

| Serviço | Porta | O que observar |
|---|---|---|
| SSH | 22/TCP | Muitas falhas de login, origem incomum |
| DNS | 53/UDP e TCP | Nomes longos ou aleatórios, volume anormal |
| HTTP | 80/TCP | Tráfego sem criptografia |
| HTTPS | 443/TCP | Certificados inválidos, destinos desconhecidos |
| SMB | 445/TCP | Acesso lateral entre estações, exposição à internet |

### Nmap (somente em laboratório autorizado)

~~~bash
nmap -sn 192.0.2.0/24            # descobre hosts ativos, sem varrer portas
nmap -sS 192.0.2.10              # varredura TCP SYN (requer privilégios)
nmap -sV -p 22,80,443,445 192.0.2.10   # versões dos serviços nas portas indicadas
nmap -O 192.0.2.10               # tentativa de identificar o sistema operacional
~~~

### Filtros do Wireshark

~~~text
dns                                          consultas e respostas DNS
http.request                                 requisições HTTP
tls.handshake.type == 1                      ClientHello do TLS
tcp.port == 445                              tráfego SMB
tcp.flags.syn == 1 && tcp.flags.ack == 0     tentativas de conexão
ip.addr == 192.0.2.10                        tudo de um host
~~~

## 5. Logs

### Linux

~~~bash
grep 'Failed password' auth.log          # filtra falhas de login
awk '{print $1, $2, $3}' auth.log        # extrai data e hora
sort ips.txt | uniq -c | sort -rn        # conta e ordena repetições
~~~

### Windows

| Event ID | Significado | Atenção quando |
|---|---|---|
| 4624 | Logon bem-sucedido | Horário ou origem incomum, logon tipo 10 (RDP) inesperado |
| 4625 | Falha de logon | Muitas falhas em sequência ou contra várias contas |
| 5140 | Compartilhamento de rede acessado | Acesso a C$ ou ADMIN$ fora do padrão |
| 7045 | Novo serviço instalado (log System) | Nome aleatório ou executável em pasta temporária |

## 6. Fluxo de triagem N1

1. **Receber:** registrar horário, origem, destino, usuário e regra que disparou.
2. **Validar:** os logs confirmam o alerta? Há contexto legítimo, como manutenção ou varredura autorizada?
3. **Classificar:**
   - Verdadeiro positivo: atividade maliciosa ou não autorizada confirmada.
   - Falso positivo: o alerta disparou sem ameaça real. Documentar o motivo.
4. **Priorizar:** criticidade do ativo, privilégio da conta e extensão do impacto.
5. **Conter (conforme o procedimento e a autorização):** isolar o host, bloquear o IP, desativar a conta ou encerrar sessões.
6. **Escalonar:** enviar ao N2 com evidências, linha do tempo e ações já tomadas.
7. **Encerrar:** registrar a conclusão e sugerir ajuste da regra, se for o caso.

### Exemplo

> Alerta: três falhas seguidas de um login aceito, às 03h, vindos de 198.51.100.23.
> Verificação: o usuário não costuma acessar nesse horário nem dessa origem.
> Ação: tratar como possível comprometimento, escalonar ao N2 e, se autorizado, bloquear a conta e preservar os logs.

### Modelo de escalonamento

~~~text
Título:
Severidade:
Data e hora:
Ativo e usuário:
Origem:
Evidências:
Ações realizadas:
Próximo passo sugerido:
~~~

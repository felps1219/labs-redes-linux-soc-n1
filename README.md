# Labs de Redes, Linux e SOC N1

Estudos práticos de Redes, Linux, Windows e triagem de alertas, em preparação para a CompTIA Security+ (SY0-701).

> Material de estudo. Logs, endereços IP, usuários e hosts são fictícios.

## Temas

| Tema | Conteúdo | Onde está |
|---|---|---|
| Fundamentos | Tríade CIA e tipos de controles | [Playbook](playbooks/triagem-soc-n1-fundamentos.md) |
| Criptografia | Simétrica, assimétrica, hashing, salt e PKI/TLS | [Playbook](playbooks/triagem-soc-n1-fundamentos.md) |
| Redes | TCP/IP, portas, Nmap e Wireshark | [Playbook](playbooks/triagem-soc-n1-fundamentos.md) |
| Logs Linux | grep, awk, sort e uniq | [Script](scripts/analise_auth_log.sh) |
| Logs Windows | Event IDs 4624, 4625, 5140 e 7045 | [Playbook](playbooks/triagem-soc-n1-fundamentos.md) |
| Triagem N1 | Classificação, contenção e escalonamento | [Playbook](playbooks/triagem-soc-n1-fundamentos.md) |

## Estrutura

~~~text
labs-redes-linux-soc-n1/
├── README.md
├── logs_exemplo/
│   └── auth_ficticio.log
├── playbooks/
│   └── triagem-soc-n1-fundamentos.md
└── scripts/
    └── analise_auth_log.sh
~~~

## Como executar o laboratório de logs

~~~bash
bash scripts/analise_auth_log.sh
bash scripts/analise_auth_log.sh logs_exemplo/auth_ficticio.log 10
~~~

Saída esperada com o log de exemplo:

- 16 falhas de login e 3 acessos aceitos
- Alerta crítico: 198.51.100.23 conseguiu entrar após 3 falhas
- Alerta alto: 203.0.113.45 com 12 falhas (possível força bruta)

## Aviso de uso

Ferramentas de varredura e captura devem ser usadas somente em ambientes próprios ou com autorização por escrito.

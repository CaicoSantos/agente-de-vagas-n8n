# Agente de Vagas do LinkedIn com IA

Agente de automação que lê os alertas de vagas do LinkedIn recebidos no Gmail, analisa cada vaga com inteligência artificial, atribui um score de compatibilidade com o meu perfil e salva tudo em um banco de dados — sem duplicar vagas.

Projeto de portfólio construído para aprender, na prática, automação com IA, integração de APIs e modelagem de dados.

## O que ele faz

- Lê os alertas de vagas do LinkedIn que chegam por e-mail
- Extrai título, empresa, local, link, descrição e salário de cada vaga
- Dá um score de 0 a 100 para a vaga, de acordo com o perfil definido no prompt
- Explica o score em uma frase, no campo `motivo`
- Salva as vagas analisadas no Supabase
- Evita duplicados usando o ID do e-mail como chave única

> Status: fluxo principal funcionando. Na primeira execução completa, o agente processou 10 e-mails de uma vez e salvou as vagas na tabela.

## Como funciona

1. **Manual Trigger** — inicia a execução do workflow no n8n.
2. **Gmail (Get many messages)** — busca até 10 e-mails de `jobalerts-noreply@linkedin.com`.
3. **Loop Over Items** — processa um e-mail por vez.
4. **Basic LLM Chain + Google Gemini Chat Model** — analisa o assunto e o texto do e-mail e responde somente com JSON.
5. **Supabase (Create a row)** — salva o resultado na tabela `vagas` e volta ao loop para o próximo item.

### Exemplo de saída da IA

```json
{
  "titulo": "",
  "empresa": "",
  "local": "",
  "link": "",
  "descricao": "",
  "salario": "",
  "score": 0,
  "motivo": ""
}
```

### Prompt utilizado

```text
Analise este e-mail de vaga do LinkedIn e responda só com JSON:
Assunto: {{ $json.subject }}
Texto: {{ $json.snippet }}

Extraia titulo, empresa, local, link, descricao e salario.
Dê um score de 0 a 100 para um analista de NOC/redes/telecom
com Zabbix, Grafana e Linux, no Rio de Janeiro ou remoto.
Explique em motivo em uma frase.

Formato:
{"titulo":"","empresa":"","local":"","link":"","descricao":"","salario":"","score":0,"motivo":""}
```

## Stack

| Tecnologia | Uso no projeto |
| --- | --- |
| n8n | Orquestração do workflow e integração entre os serviços |
| Google Gemini | Análise das vagas e geração do score (`gemini-3.5-flash-lite`) |
| Supabase | Banco de dados PostgreSQL onde as vagas são salvas |
| SQL | Criação da tabela, permissões e ajuste de acesso |
| Gmail API | Leitura dos alertas de vagas recebidos por e-mail |
| APIs REST e JSON | Comunicação entre os nós e saída estruturada da IA |

## Estrutura do banco de dados

Projeto no Supabase: `agente-vagas` — tabela `public.vagas`

| Campo | Tipo | Descrição |
| --- | --- | --- |
| `id` | uuid | Identificador gerado pelo banco |
| `email_id` | text (único) | ID do e-mail no Gmail; impede vagas duplicadas |
| `titulo` | text | Título da vaga |
| `empresa` | text | Empresa que anunciou a vaga |
| `local` | text | Cidade, estado ou remoto |
| `link` | text | Link da vaga no LinkedIn |
| `descricao` | text | Descrição resumida da vaga |
| `salario` | text | Salário, quando informado no anúncio |
| `score` | number | Compatibilidade da vaga com o perfil, de 0 a 100 |
| `motivo` | text | Justificativa do score, em uma frase |

## Como rodar

### Pré-requisitos

- Conta no n8n (Cloud ou self-hosted)
- Conta no Supabase, com um projeto criado
- Conta Google, com alertas de vagas do LinkedIn ativos no Gmail
- Chave de API do Google Gemini, criada no Google AI Studio

### Passo a passo

1. Crie a tabela `vagas` no Supabase, com os campos da estrutura acima e a restrição de unicidade em `email_id`.
2. Importe o JSON do workflow no n8n.
3. Crie as credenciais no n8n:
   - **Gmail** — para ler os alertas de vagas
   - **Supabase** — use a chave secreta (Secret key) do projeto
   - **Google Gemini** — para o nó Google Gemini Chat Model
4. No nó do Gmail, mantenha a busca por `from:jobalerts-noreply@linkedin.com` e o limite de mensagens.
5. No nó Google Gemini Chat Model, selecione o modelo `gemini-3.5-flash-lite`.
6. Execute o workflow e confira as linhas criadas no Table Editor do Supabase.

## Desafios encontrados e aprendizados

Construir o projeto envolveu resolver erros reais, que viraram a maior parte do aprendizado:

- **Permissão no Supabase** — a gravação só funcionou com a Secret key e com o ajuste de permissões na tabela, em vez da chave pública.
- **OpenAI sem créditos** — a análise começou na OpenAI e foi migrada para o Google Gemini gratuito.
- **Modelo descontinuado (erro 404)** — o `gemini-2.5-flash` deixou de estar disponível para novos usuários, e o modelo foi trocado para o `gemini-3.5-flash-lite`, indicado na própria mensagem de erro.
- **Limite da API gratuita (erro 429)** — o plano gratuito do Gemini permite 5 requisições por minuto. Com 10 e-mails em loop, o limite é atingido; as soluções são espaçar as chamadas com um nó Wait, aguardar a janela de 1 minuto ou ajustar o modelo.
- **Chave duplicada** — o erro na restrição `vagas_email_id_key` mostrou, na prática, como a unicidade de `email_id` protege a tabela contra duplicados.

## Próximos passos

- [ ] Completar o mapeamento de todos os campos do JSON do Gemini no nó do Supabase
- [ ] Criar um resumo diário com as vagas de maior score
- [ ] Preparar a candidatura de forma semi-automatizada: o agente monta a aplicação e um rascunho no Gmail, e o envio é revisado e feito manualmente
- [ ] Criar uma tabela separada, `vagas_ia`, para acompanhar vagas de IA e automação separadas das vagas de NOC e telecom

## Estrutura sugerida do repositório

```text
agente-vagas-linkedin/
├── README.md
├── workflow/
│   └── agente-vagas-linkedin.json   # workflow do n8n exportado, sem credenciais
└── sql/
    └── create-table-vagas.sql       # criação da tabela vagas no Supabase
```

## Sobre o autor

Sou o **Caico**, Desenvolvedor front-end junior e estudante de automação e IA. Estou em transição de carreira para IA e automação, aprendendo n8n, Supabase, SQL, Python e IA generativa aplicada — e este agente é mais um projeto de portfólio nessa jornada.

Aberto a oportunidades júnior em IA, automação e desenvolvimento, além de conexões e mentorias na área.

# CRM Comercial (modelo padrão)

CRM de vendas em um único arquivo (`index.html`), sem build. Os dados ficam no Supabase.

## O que vem pronto
- **Dashboard comercial**: leads, contato, agendamento, comparecimento e vendas por funil.
- **Funis padrão**: Isca (Low Ticket), Diagnóstico, Aplicação Direta e Social Selling.
- **Pipeline SDR**: Sem Contato → Contato Feito → Follow-up → Diagnóstico Agendado → Remarcar (+ Perdido SDR).
- **Pipeline Closer**: Diagnóstico Agendado → Remarcar → Follow-up → Negociação → Pedido Ganho / Perdido.
- **Agenda dos closers**: horários por closer, evento no Google Agenda.
- **Relatórios**: relatório de execução, taxa por funil, gargalo de decisão, performance por SDR, exportação em PDF.
- **Comissões**, **Time** (logins por função: Admin, Gestor, SDR, Closer), **Tarefas** com lembrete e som.
- **Produtos**: em aberto (cadastre em `PRODUTOS` e `PROD_INFO`).
- Ficha de qualificação e scripts de ligação para o SDR.

## Como replicar para um cliente
1. Crie um projeto no Supabase e rode `supabase/schema.sql` no SQL Editor.
2. Em `index.html`, troque:
   - `SUPA_URL` e `SUPA_KEY` (Settings → API do Supabase; use a publishable key);
   - `PRODUTOS` / `PROD_INFO` / `PROD_DO_TIPO`: nome e preço dos produtos;
   - `AGENDA_PADRAO` e `CLOSER_EMAIL`: closers, horários e e-mails;
   - `<title>`, a marca no topo e `[Empresa]` no script do SDR.
3. Publique (Vercel, Netlify ou qualquer hospedagem estática) e entre com o login criado no SQL. Troque a senha e cadastre o time em **Time**.

Teste local: `python -m http.server 8787` e abra `http://127.0.0.1:8787/?demo=1` (carrega leads de exemplo).

## Integrações opcionais
O app chama rotas que ficam no servidor do site de cada cliente e não vêm neste repositório:
- `/api/agenda`: cria o evento do diagnóstico no Google Agenda (sem ela, o CRM abre o evento pré-preenchido para salvar manualmente);
- `/api/aplicacao-empresa` e webhooks de checkout: gravam leads e vendas em `crm_inbox` pela função `crm_inbox_add`;
- `/api/investimento`: gasto de anúncios para o dashboard.

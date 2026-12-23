# Ativar login e dados na nuvem (Supabase)

Sem esta configuração o app funciona normalmente, mas guarda os dados só no aparelho.
Depois dela, o botão **Entrar** aparece no topo, e cada pessoa tem sua conta com os dados salvos na nuvem, disponíveis em qualquer aparelho.

Tempo estimado: 10 minutos. Plano gratuito do Supabase.

## 1. Criar o projeto
1. Entre em https://supabase.com e crie uma conta.
2. **New project**. Escolha um nome (ex.: `caixa-mensal`), uma senha forte para o banco (guarde) e a região mais próxima (São Paulo, se disponível).
3. Espere o projeto terminar de criar.

## 2. Criar as tabelas
1. No menu lateral, abra **SQL Editor** > **New query**.
2. Copie todo o conteúdo do arquivo `supabase/setup.sql`, cole e clique em **Run**.
3. Deve aparecer "Success". Pode rodar de novo sem problema.

Depois, rode também `supabase/metas_conjuntas.sql` (metas em conjunto).

Se o app já estava configurado antes da opção **Excluir conta**, rode o arquivo de novo: ele cria a função `delete_account` sem apagar dados.

Isso cria as tabelas `tx` (lançamentos) e `settings` (metas, investimentos, limites) com segurança por linha: cada pessoa só enxerga os próprios dados.

## 3. Configurar o login
Em **Authentication** > **URL Configuration**:
- **Site URL**: o endereço do app, por exemplo `https://fuziw.github.io/app_Caixa_Mensal/`
- **Redirect URLs**: adicione o mesmo endereço.

Em **Authentication** > **Providers** > **Email**: deixe habilitado. Com **Confirm email** ligado (recomendado), a pessoa confirma o e-mail antes de entrar.

O envio de e-mails do Supabase sem configuração própria tem limite baixo por hora. Para uso real, configure seu próprio SMTP em **Authentication** > **SMTP Settings**.

## 4. Conectar o app
1. Em **Project Settings** > **API**, copie o **Project URL** e a chave **anon public**.
2. Abra `config.js` e preencha:

```js
window.CAIXA_CONFIG = {
  supabaseUrl: 'https://SEU-PROJETO.supabase.co',
  supabaseAnonKey: 'SUA-CHAVE-ANON'
};
```

3. Salve e publique de novo no GitHub (o Pages atualiza em 1 a 2 minutos).

**Nunca** coloque a chave `service_role` aqui. A chave `anon` é pública por projeto e é segura por causa das regras de segurança por linha criadas no passo 2.

## 5. Testar
1. Abra o app, toque em **Entrar** > **Criar conta** e confirme o e-mail.
2. Os dados que já estavam no aparelho são enviados para a conta automaticamente.
3. Abra o app em outro aparelho, entre com o mesmo e-mail e veja os dados.
4. Adicione um lançamento em um aparelho e confira no outro.

## Observações
- Sem internet, o app mostra a última cópia salva e avisa que está sem conexão. Alterações ficam bloqueadas até voltar a conexão, para não criar conflitos.
- Projetos gratuitos do Supabase podem ser pausados após um período sem uso. Confira as regras atuais no site deles.
- Hoje a sincronização vale para todas as contas. A função `can_sync()` no SQL permite restringir ao plano Pro quando a cobrança estiver pronta.

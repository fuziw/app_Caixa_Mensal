# Caixa mensal (PWA)

Pasta pronta para publicar. Ela só tem arquivos estáticos (HTML, manifesto, service worker e ícones), então qualquer hospedagem estática serve.

## Publicar (escolha uma)

O endereço precisa ser HTTPS, senão o celular não oferece a instalação.

- **Cloudflare Pages**: crie um projeto, escolha "Upload direto" e envie esta pasta.
- **Netlify**: arraste esta pasta em app.netlify.com/drop. Pode ser preciso criar uma conta grátis para o site continuar no ar.
- **GitHub Pages**: suba os arquivos em um repositório e ative o Pages nas configurações.

Os arquivos precisam ficar na raiz do site: `index.html`, `manifest.webmanifest`, `sw.js` e a pasta `icons`.

## Instalar no celular

- **Android (Chrome)**: abra o endereço, toque em "Instalar app" (ou no menu ⋮ e "Adicionar à tela inicial").
- **iPhone (Safari)**: abra o endereço, toque em Compartilhar e em "Adicionar à Tela de Início".

## Seus dados

Os dados ficam salvos só no aparelho onde você usa o app. Se trocar de celular ou limpar os dados do navegador, eles se perdem. Use **Exportar backup** no fim da página de vez em quando e **Restaurar backup** para trazê-los de volta (também serve para passar os dados de um aparelho para outro).
No iPhone, o app instalado na tela inicial guarda os dados separados dos do Safari, então comece a usar já pelo app instalado.

## Atualizar o app

Depois de trocar os arquivos no site, mude o número em `VERSION` no início de `sw.js` (por exemplo, `caixa-v2`). Os aparelhos pegam a versão nova na próxima vez que o app for aberto.

## Planos (gratuito e Pro)

O app já vem com a divisão entre plano gratuito e Pro:

| Recurso | Grátis | Pro |
|---|---|---|
| Metas | até 2 | ilimitadas |
| Metas em conjunto (criar e convidar) | não | sim |
| Investimentos | até 3 | ilimitados |
| Histórico de meses | 6 meses | completo |
| Categorias personalizadas | até 3 | ilimitadas |
| Exportar para Excel (CSV) | não | sim |

Os limites ficam no começo do bloco "plano gratuito e Pro" do `index.html` (constante `FREE`).

A cobrança **ainda não existe**. O Pro é liberado manualmente, por e-mail, no Supabase:

1. **Table Editor** > `pro_liberados` > **Insert row**.
2. Em `email`, coloque o e-mail da conta. Em `ate`, a data em que o acesso termina (ou deixe vazio).
3. Para tirar o acesso, apague a linha.

A pessoa precisa entrar na conta; a mudança vale quando ela reabrir o app. Deixe **Confirm email** ligado no Supabase, senão alguém pode criar conta com um e-mail liberado que não é seu.

As metas em conjunto são conferidas no servidor. Os outros limites (quantidade de metas, investimentos, histórico, categorias, Excel) são conferidos só no aparelho e podem ser contornados por quem souber mexer no navegador.

## Login e nuvem
Para ativar contas e sincronização entre aparelhos, siga o `SETUP.md`.

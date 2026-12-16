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

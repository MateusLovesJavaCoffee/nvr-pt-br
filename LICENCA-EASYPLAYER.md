# Licença do EasyPlayer.js — situação e como obter autorização

Player de vídeo do sistema. Este documento registra o que foi verificado e o pedido de
autorização a enviar ao fabricante.

---

## 1. O que está no projeto

`ruoyi-qs-nvr-ui/public/EasyPlayer/`, carregado como script global em
`ruoyi-qs-nvr-ui/index.html:13`. Não é dependência npm.

| Arquivo | Bytes |
|---|---|
| `EasyPlayer-pro.js` | 3.684.771 |
| `EasyPlayer-snap.wasm` | 3.034.592 |
| `EasyPlayer-pro.wasm` | 2.603.116 |
| `EasyPlayer-lib.js` | 434.948 |
| `EasyPlayer-decode.js` | 434.959 |

**Versão declarada no bundle: 5.6.2** (`version:"5.6.2"`).

## 2. Verificado: é a distribuição pública do fabricante

Comparado com `https://github.com/tsingsee/EasyPlayer.js/tree/master/js`:

- Os dois `.wasm` são **byte-idênticos**.
- Os três `.js` diferem em **1 byte**. `cmp` localiza a divergência no último byte:
  o GitHub termina em `\n`, a cópia local em `\r\n` — conversão de fim de linha do
  checkout no Windows. O conteúdo anterior é idêntico.
- Mesma versão 5.6.2 nos dois.

**Conclusão:** o `-pro` no nome é variante de build do player H5 gratuito, **não** a versão
Pro paga dos SDKs nativos (RTSP/RTMP/Pro para Windows/Android/iOS). Não há componente
comercial vazado no projeto.

## 3. Verificado: não há trava em tempo de execução

Busca no bundle (`EasyPlayer-pro.js`):

```
trial 0    unauthorized 0    activat* 0    authoriz* 0    allowedDomain 0    licenseKey 0
```

Os identificadores `getLicenseServerUrl`, `licenseChallenge`, `licenseXhrSetup` pertencem ao
caminho **EME/DRM** (`FAIRPLAY`, `WIDEVINE`, `PLAYREADY`, `CLEARKEY`,
`requestMediaKeySystemAccess`) do hls.js embutido — não são ativação de licença.

As 220+ ocorrências de `watermark` são **funcionalidade** documentada no README do
fabricante (`支持 水印(动态水印、幽灵水印)` — marca d'água dinâmica e fantasma), não marca de
versão não licenciada.

**Não há risco de o player parar ou degradar em produção por falta de licença.**

## 4. A pendência real

O repositório `tsingsee/EasyPlayer.js` **não tem arquivo LICENSE**. Conteúdo da raiz:
`demo/`, `html-demo/`, `react-demo/`, `talk-demo/`, `vue-demo/`, `js/`, `.gitignore`,
`README.md`.

Sem licença declarada, vale o padrão de direito autoral (Lei 9.610/98 e Convenção de Berna):
todos os direitos reservados. Repositório público não concede, por si, direito de
redistribuição embutida em produto comercial.

Não foi encontrada manifestação pública dos mantenedores sobre uso comercial — nem nas
issues, nem no site, nem no material de divulgação. Também **não há tabela de preços
publicada** para o EasyPlayer.js. `[LACUNA]` — só o fabricante resolve.

Indícios favoráveis: o fabricante publica no GitHub oficial dele, descreve o produto como
免费 (gratuito) em todo o material, e não embutiu trava técnica.

## 5. Fabricante

- **Razão social:** 安徽旭帆信息科技有限公司 (Anhui Xufan Information Technology Co., Ltd.)
- **Marca:** TSINGSEE / 青犀视频
- **E-mail:** support@tsingsee.com
- **Site:** https://www.tsingsee.com/ · plataforma aberta: http://open.tsingsee.com/
- **Endereço:** 安徽省合肥市高新区中安创谷科技园一期A2栋610 (Hefei, Anhui)
- **Telefone/WeChat:** 188-5511-2020
- **GitHub:** https://github.com/tsingsee

## 6. Pedido a enviar

Enviar para **support@tsingsee.com**. Bilíngue de propósito: o chinês garante compreensão,
o inglês serve de registro para auditoria.

> **Assunto / 主题:** Commercial use authorization for EasyPlayer.js 5.6.2 / EasyPlayer.js 5.6.2 商业使用授权
>
> Dear TSINGSEE team,
>
> We are a Brazilian company developing a video surveillance (VMS/CFTV) product. We use
> EasyPlayer.js version 5.6.2, obtained from your official repository at
> https://github.com/tsingsee/EasyPlayer.js
>
> We noticed the repository does not include a LICENSE file. To comply with our customers'
> procurement and audit requirements, we need written confirmation on three points:
>
> 1. May we use EasyPlayer.js 5.6.2 in a **commercial product sold to third parties**,
>    with the player files redistributed as part of our web application?
> 2. Is there **any fee** for this use? If so, what is the price and licensing model
>    (per server, per channel, per customer, perpetual, annual)?
> 3. Can you issue a **written commercial use authorization** (商业使用授权书) naming our
>    company, that we can present to our customers?
>
> Our deployment: on-premise installations in Brazil, browser-based operator interface,
> H.264 and H.265 streams over ws-flv.
>
> Thank you,
> [nome] — [empresa] — [CNPJ] — [e-mail]
>
> ---
>
> 您好，
>
> 我们是巴西的一家公司，正在开发视频监控（VMS/CFTV）产品。我们使用的是从你们官方仓库
> https://github.com/tsingsee/EasyPlayer.js 获取的 EasyPlayer.js 5.6.2 版本。
>
> 我们注意到该仓库没有 LICENSE 文件。为满足客户的采购和审计要求，我们需要以下三点的书面确认：
>
> 1. 我们能否将 EasyPlayer.js 5.6.2 用于**对外销售的商业产品**，并将播放器文件作为我们
>    Web 应用的一部分进行分发？
> 2. 此用途是否**收费**？如收费，价格和授权模式是怎样的（按服务器、按通道、按客户、永久、年度）？
> 3. 你们能否出具一份写明我方公司名称的**商业使用授权书**，供我们向客户出示？
>
> 我们的部署方式：在巴西的本地化部署，浏览器端操作界面，通过 ws-flv 播放 H.264 和 H.265 流。
>
> 谢谢！
> [姓名] — [公司] — [CNPJ] — [邮箱]

Alternativa/reforço: abrir issue pública em
https://github.com/tsingsee/EasyPlayer.js/issues com o mesmo texto. Vantagem — a resposta
fica pública e datada, o que serve melhor como prova documental.

**Expectativa realista:** fornecedores chineses desse porte costumam responder por e-mail
confirmando uso gratuito e, quando solicitado, emitem 授权书 (carta de autorização). É
provável que aproveitem para oferecer EasyCVR/EasyDSS — produtos pagos deles. Isso não muda
a resposta sobre o player.

## 7. Se a resposta for negativa ou não vier

Substituir por player de licença inequívoca:

| Opção | Licença | Custo funcional |
|---|---|---|
| `mpegts.js` | Apache-2.0 | perde H.265 via WebCodecs |
| `hls.js` | Apache-2.0 | idem, e exige HLS em vez de ws-flv (mais latência) |

O custo é concreto, não teórico: parte dos canais do parque instalado é H.265, e em MSE puro
o H.265 não decodifica no Chrome. Ver `RELATORIO-MOSAICO-25.md`.

## 8. Situação

**Não é bloqueio técnico** — o sistema funciona e continuará funcionando. É pendência
contratual, a fechar antes de assinatura com cliente que faça auditoria de propriedade
intelectual.

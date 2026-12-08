# AP Sites — portfólio

Abra http://localhost/AP-Sites/ . Site preparado para IIS com ASP clássico.

## Como editar

- `config.js`: e-mail, número de WhatsApp, resumo da empresa e os 10 projetos. Cada projeto tem título, categoria, descrição, imagem, link publicado e etiqueta. Use número internacional no WhatsApp: 55 + DDD + número.
- `index.html`: textos da apresentação, serviços e estrutura da página.
- `style.css`: cores, fontes, espaçamentos e layout responsivo.
- `assets/`: logotipo fornecido, imagens dos trabalhos e capas demonstrativas. Troque as imagens e atualize o caminho em `config.js`.

Os seis primeiros cards abrem `/CartoesDiamante/Site1/` a `/CartoesDiamante/Site6/` neste mesmo servidor. Ao hospedar em outro domínio, publique também esses sites ou substitua os links pelos endereços completos. As primeiras três capas são composições ilustrativas; as outras três são capturas dos modelos. Os quatro últimos cards são exemplos, não trabalhos de clientes reais. Para ativar o acesso a um site, preencha a propriedade `link`; enquanto estiver vazia, o card abre uma explicação.

O resumo da empresa é fictício, conforme solicitado, e pode ser substituído em `config.js`.

## Formulário de e-mail

Destinatário inicial: wilher.renato@gmail.com. WhatsApp: (31) 99773-7486.

O botão “Enviar mensagem” usa `enviar.asp`. Para habilitar o envio direto, preencha **no servidor** `email-config.asp`: host, porta, SSL, usuário, senha e remetente autorizado pelo provedor SMTP. O destinatário de envio direto é `MailRecipient` nesse arquivo; ao trocar o contato, atualize também `email` em `config.js`. Nunca coloque senha SMTP em JavaScript.

Sem SMTP, o formulário informa que nada foi enviado e oferece um link com a mensagem preenchida para o aplicativo de e-mail do visitante. Ele precisa confirmar o envio nesse aplicativo. O botão “Preparar e-mail” disponibiliza essa opção sem tentar o envio direto. WhatsApp abre a conversa; o visitante confirma o envio da mensagem por lá.

Nenhuma credencial SMTP foi fornecida, portanto o envio real direto não foi ativado nem testado. Não há gravação dos contatos em banco de dados. O endpoint valida tamanho, campos, origem e campo antispam, com intervalo de 60 segundos por sessão para tentativas SMTP. Para exposição pública com grande volume, avalie proteção antispam no servidor e política de privacidade adequada ao uso real.

Site sem dependências de build ou fontes externas. Os filtros e a apresentação dos projetos usam JavaScript.

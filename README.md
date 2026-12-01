# AcolheMed

App Flutter para o paciente internado solicitar atendimento e notificar a enfermagem.

## Como rodar

Esta pasta contém apenas o código Dart (`lib/`), `pubspec.yaml` e assets. Para gerar as pastas de plataforma (android/ios), rode dentro da pasta do projeto:

```bash
flutter create . --project-name acolhemed --org br.com.acolhemed --platforms=android,ios
flutter pub get
flutter run
```

> O `flutter create .` não sobrescreve `lib/` nem `pubspec.yaml` já existentes. Se ele alterar o `pubspec.yaml`, confira se o bloco `assets:` continua lá.

## Login (modo teste)

O app abre na tela de login. Números de atendimento fictícios válidos (em `data/repositories/auth_repository.dart`):

| Número | Paciente | Leito |
|--------|----------|-------|
| 123456 | Kaio     | 204-A |
| 654321 | Maria    | 101-B |
| 111111 | João     | 305-C |

Remova o aviso "Modo teste" de `login_screen.dart` quando houver backend real.

## Abertura animada + login

Ao abrir, o app toca a animação do protótipo (toque na tela para pular; ela só toca uma vez por execução): ícone do coração → texto "AcolheMed" revelado → gradiente azul/verde com ondas desce → sobe e vira o cabeçalho claro do login → formulário aparece. Tempos em `login_screen.dart` (`_seg(...)`).

## Logo

Exporte o **logo completo** (ícone + texto + slogan, fundo transparente) do Figma como PNG e salve em `assets/images/logo.png`. Enquanto não existir, o app mostra um logo provisório desenhado em código.

A animação mostra primeiro só o ícone, cortando a parte esquerda da imagem. Se o coração aparecer cortado ou sobrando texto, ajuste `AppAssets.logoIconFraction` (padrão 0.215).

As ondas são desenhadas em código (`wave_header_painter.dart`); se quiser a arte exata do Figma, dá para trocar por um PNG de fundo.

## Estrutura

```
lib/
├── main.dart                     # ponto de entrada
├── app.dart                      # MaterialApp, tema e rotas
├── core/
│   ├── constants/                # textos e caminhos de assets
│   ├── routes/                   # rotas nomeadas
│   ├── theme/                    # cores, estilos de texto, ThemeData
│   └── utils/                    # formatação de data/hora
├── data/
│   ├── models/                   # Patient, PatientRequest, RequestCategory
│   ├── repositories/             # contrato + implementação mock (requests e auth)
│   └── services/                 # Session (paciente logado)
└── presentation/
    ├── controllers/              # estado das telas (ChangeNotifier)
    ├── screens/
    │   ├── login/                # abertura animada + login por número de atendimento
    │   ├── home/                 # tela inicial (a do protótipo)
    │   ├── category_request/     # escolher opção da categoria e enviar
    │   └── requests/             # lista "Ver Todas"
    └── widgets/                  # componentes reutilizáveis
```

## Próximos passos sugeridos

- Trocar `MockRequestRepository` por API/Firebase (Firestore + FCM para notificar a enfermagem em tempo real).
- Compartilhar um único repositório/estado entre Home e "Ver Todas" (Provider ou Riverpod).
- Tela de login do paciente e painel/app da enfermagem.
- Tela de notificações (sino).

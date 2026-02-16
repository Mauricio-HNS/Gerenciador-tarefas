# Gerenciador de Tarefas (PT/IT)

Aplicativo Flutter de produtividade com foco em uso rápido diário, interface elegante em tons de azul + ouro e controles visuais por discos para seleção de data e hora.

## Funcionalidades

- Interface bilíngue: Português e Italiano.
- Cadastro de tarefas com limite de 30 itens.
- Campo rápido para adicionar tarefa (`ADD`).
- Seleção de data por discos horizontais (clique).
- Seleção de hora por discos horizontais (clique).
- Prioridade da tarefa: Alta, Média, Baixa.
- Destaque automático das `3 Principais` tarefas.
- Alarme opcional por tarefa.
- Alarme automático para prioridade alta quando data/hora estão definidos.
- Marcar tarefa como concluída e remover tarefa.

## Design

- Estilo neuromórfico translúcido.
- Paleta principal: azul profundo, ouro e branco brilhante.
- Retroiluminação verde suave em itens selecionados (data, hora e prioridade).

## Estrutura principal

- App Flutter: `lib/main.dart`
- Teste widget: `test/widget_test.dart`
- APK release gerado: `dist/gerenciador-tarefas-v1.0.0-release.apk`
- ZIP para compartilhamento: `dist/gerenciador-tarefas-v1.0.0-release.zip`

## Como rodar localmente

### Pré-requisitos

- Flutter SDK instalado
- Xcode (iOS Simulator) ou Android SDK

### Comandos

```bash
flutter pub get
flutter run
```

## Build de release (Android)

```bash
flutter build apk --release
```

Saída padrão:

- `build/app/outputs/flutter-apk/app-release.apk`

## Build iOS para TestFlight

### Status atual do projeto

- Bundle ID configurado: `com.mauriciohns.gerenciadortarefas`
- Archive iOS gerado localmente: `build/ios/archive/Runner.xcarchive`
- Observação: ainda falta assinatura Apple (certificados/perfis) para exportar IPA e enviar ao TestFlight.

### 1. Conectar conta Apple no Xcode

1. Abra `ios/Runner.xcworkspace` no Xcode.
2. Vá em `Xcode > Settings > Accounts` e faça login com seu Apple ID.
3. No target `Runner`, em `Signing & Capabilities`, selecione seu `Team`.
4. Mantenha `Automatically manage signing` habilitado.

### 2. Gerar archive assinado

No terminal:

```bash
flutter build ipa --release
```

Saída esperada:

- `build/ios/ipa/Runner.ipa`

### 3. Enviar para TestFlight

Opção A (Xcode Organizer):
1. Xcode > Window > Organizer
2. Selecione o archive
3. `Distribute App` > `App Store Connect` > `Upload`

Opção B (Transporter):
1. Abrir app Transporter (Mac App Store)
2. Arrastar `build/ios/ipa/Runner.ipa`
3. Fazer upload para App Store Connect

### 4. Liberar no App Store Connect

1. Entre em App Store Connect > My Apps > seu app.
2. TestFlight > aguarde processamento do build.
3. Adicione testadores internos (ou externos) e publique para teste.

## Envio por WhatsApp

Para enviar o instalável:

1. Use o arquivo `dist/gerenciador-tarefas-v1.0.0-release.apk` diretamente como documento.
2. Se preferir, envie `dist/gerenciador-tarefas-v1.0.0-release.zip`.

## Observações

- Em Android, pode ser necessário permitir instalação de fontes desconhecidas no dispositivo.
- Para publicação oficial na Play Store, o ideal é gerar também `.aab` assinado com keystore de produção.
- Para iOS/TestFlight, substitua também ícone e launch image padrão antes de publicar.

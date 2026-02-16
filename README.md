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

## Envio por WhatsApp

Para enviar o instalável:

1. Use o arquivo `dist/gerenciador-tarefas-v1.0.0-release.apk` diretamente como documento.
2. Se preferir, envie `dist/gerenciador-tarefas-v1.0.0-release.zip`.

## Observações

- Em Android, pode ser necessário permitir instalação de fontes desconhecidas no dispositivo.
- Para publicação oficial na Play Store, o ideal é gerar também `.aab` assinado com keystore de produção.

# Ponto CriadorWEB

App Flutter mínimo para marcar ponto (4 usuários) e exportar registros para PDF.

Funcionalidades:
- Login com CPF e senha
- Cadastro com nome completo, CPF e senha
- Admin pré-criado: `rogeriosfelicio@gmail.com` / `7285Rog@`
- Marcação de horário: Início (08:00), Saída Almoço (11:30), Retorno Almoço (13:00), Fim (18:00)
- Exportação do dia em PDF

Como rodar:

1. Instale Flutter: https://flutter.dev/docs/get-started/install
3. No diretório do projeto execute:

```bash
flutter pub get
flutter run
```

Testes:

```bash
flutter test
```

Gerar APK (Android):

```bash
flutter build apk --release
# o APK gerado ficará em build/app/outputs/flutter-apk/app-release.apk
```


Observações:
- Esse repositório contém os arquivos principais em `lib/` e `pubspec.yaml`.
- O app usa `sqflite` para armazenamento local e `pdf`/`printing` para gerar/exportar PDFs.

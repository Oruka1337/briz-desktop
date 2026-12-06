# Бриз для Windows и macOS

Версия для Windows — `v2rayN/v2rayN` (WPF), для macOS — `v2rayN/v2rayN.Desktop` (Avalonia; `.dmg` собирает
GitHub Actions «Briz macOS», `scripts/briz-macos-package.sh`). Общий код Бриза — `v2rayN/ServiceLib/Common/BrizApp.cs`.

Клиент VPN-сервиса **Бриз**: минималистичный главный экран — сервер, большая круглая кнопка с облачком
(серое и грустное, когда выключено; загорается при подключении; светится и улыбается, когда защита включена),
таймер, быстрый выбор серверов флажками; в настройках — подписка, режим «Прокси» или «Туннель» (весь компьютер).
Полный интерфейс v2rayN остаётся в «Расширенных настройках».

## Основа и лицензия

Программа основана на [v2rayN](https://github.com/2dust/v2rayN) 7.25.6 (автор 2dust) и, как и он,
распространяется по лицензии **GNU GPL v3** (см. `LICENSE`). Ядра Xray и sing-box — из официального релиза v2rayN.

## Что изменено

- `v2rayN/v2rayN/Views/BrizHomeView.xaml(.cs)` — главный экран Бриза поверх окна v2rayN: облачко-кнопка,
  неоновое кольцо и мягкие искорки, пока защита включена; выбор сервера с задержкой; настройки
- `v2rayN/v2rayN.Desktop/Views/BrizHomeView.axaml(.cs)` — тот же экран для macOS
- `v2rayN/v2rayN/Common/BrizFlags.cs` — круглые флаги стран (Windows не рисует флаги-эмодзи)
- обновление самого v2rayN с GitHub отключено — Бриз обновляется со своего сайта
- `v2rayN/ServiceLib/Common/BrizApp.cs` — адреса сервиса, сведения о подписке (`subscription-userinfo`),
  обновления (`/download/windows/latest.json`), ссылки `briz://install-sub?url=…`
- `MainWindow`, `App` — простой/расширенный режим, приём ссылок `briz://`
- имя `Briz.exe`, значки, по умолчанию русский язык и тёмная тема; `AmazTool` перезапускает `Briz.exe`

## Адреса сервиса

Все адреса — в `BrizApp.cs` (`Site`, `Bot`) и в установщике `scripts/briz-setup.iss`. Пока там заглушка
`briz.invalid`: сайт и бот ещё не выбраны. До первого выпуска вписать настоящие адреса.

## Сборка

Нужен .NET SDK 10. Ядра (`bin/`) берутся из официального архива `v2rayN-windows-64.zip` того же выпуска
(пути в начале скрипта).

```powershell
powershell -ExecutionPolicy Bypass -File scripts\briz-build.ps1
```

Результат — `Briz-windows-64.zip` (папка `Briz/` внутри: так его распаковывает программа обновления) и
установщик `Briz-<версия>-setup.exe` (Inno Setup 6, `scripts/briz-setup.iss`).

# Last FM Scrobbler for Windows

Скробблер для Windows, который отправляет прослушивание из
**Яндекс Музыки** (standalone-приложение) в Last.fm — после того как Яндекс
отключил встроенную интеграцию в конце 2024 года. Работает и с другими
плеерами, поддерживающими Windows GSMTC.

Основан на оригинальном приложении
[HelpMeImInHell/lastfm-scrobbler](https://github.com/HelpMeImInHell/lastfm-scrobbler)
(MIT, автор Victor K.). В отличие от официальной self-contained сборки,
здесь отключён режим `InvariantGlobalization`, из-за которого приложение
падало при смене раскладки клавиатуры.

**Скачать:** [Releases](https://github.com/HappyGoodlover/yandex-music-lastfm-scrobbler/releases/latest)

![Last FM Scrobbler](docs/screenshot.png)

## Проблема

В официальной self-contained сборке v1.0.1 при переключении языка ввода
(например, ru-RU ↔ en-US) появлялось окно:

```
Unhandled exception has occurred in your application...

System.Globalization.CultureNotFoundException: Only the invariant culture is
supported in globalization-invariant mode. See
https://aka.ms/GlobalizationInvariantMode for more information.
(Parameter 'culture') 1033 (0x0409) is an invalid culture identifier.
```

Причина: self-contained сборка собрана с `InvariantGlobalization=true`.
WinForms при смене языка ввода запрашивает культуру `en-US` (1033), а в
invariant-режиме доступна только инвариантная культура.

## Отличие от официальной сборки

Во встроенном runtimeconfig приложения изменено значение:

```diff
- "System.Globalization.Invariant": true
+ "System.Globalization.Invariant":false
```

Размер exe не изменился (77 808 777 байт), single-file bundle остался
валидным. Логика скробблинга, авторизация и настройки не затрагивались.

## Установка

1. Скачайте `lastfm-scrobbler-windows-x64.zip` из раздела Releases.
2. Распакуйте архив в любую папку.
3. Запустите `lastfm-scrobbler.exe`.
4. Откройте `File → Log in` и авторизуйте Last.fm в браузере.
5. После подтверждения нажмите `OK` в окне приложения.

Если приложение уже установлено, можно заменить только exe:

1. Закройте Last FM Scrobbler (включая иконку в трее).
2. Скопируйте `lastfm-scrobbler.exe` из архива в
   `%LOCALAPPDATA%\Programs\LastfmScrobbler\` с заменой.
3. Запустите приложение.

## Проверка файла

- Размер: `77 808 777` байт
- SHA256 exe: `45b180f02dc64fb8e2a557a94dd7d8096cc6ff3829bd370f8a861c7cdaebb5ab`

SHA256 архива указан в описании релиза и в файле `SHA256SUMS.txt`.

## Если не доверяете готовому exe

Можно взять официальную сборку и применить тот же патч самостоятельно.

**PowerShell (без зависимостей):**

```powershell
# Скачайте официальный win-x64-self-contained.zip и распакуйте
.\tools\patch-invariant.ps1 -ExePath "C:\path\to\lastfm-scrobbler.exe"
```

**Python:**

```bash
python tools/patch-invariant.py "C:\path\to\lastfm-scrobbler.exe"
```

Скрипты:

- проверяют, что приложение закрыто;
- делают резервную копию;
- меняют только строку `System.Globalization.Invariant`;
- проверяют, что размер файла не изменился.

## Совместимость

- Windows 10 1809+ (10.0.17763) и Windows 11
- x64
- Яндекс Музыка (standalone) и другие плееры с поддержкой Windows
  Global System Media Transport Controls (GSMTC)
- .NET 8 не требуется: сборка self-contained

## Last.fm в России

Last.fm может быть недоступен из России. Приложение не содержит средств
обхода блокировок — используйте VPN или прокси на уровне роутера/системы,
если сервис не открывается.

## Для сборки из исходников

Если собираете приложение самостоятельно, уберите
`-p:InvariantGlobalization=true` из self-contained сборки в
`.github/workflows/release.yml` (или замените на `false`). В csproj можно
добавить явное:

```xml
<InvariantGlobalization>false</InvariantGlobalization>
```

Подробности сборки и требования к `secrets.json` — в
[README оригинального проекта](https://github.com/HelpMeImInHell/lastfm-scrobbler#самостоятельная-сборка).

## Благодарности и лицензия

- Оригинальное приложение и идея: **Victor K.**
  ([HelpMeImInHell/lastfm-scrobbler](https://github.com/HelpMeImInHell/lastfm-scrobbler)).
- Лицензия: [MIT](LICENSE). Оригинальный copyright сохранён.
- Это неофициальная сборка; автор оригинала не отвечает за изменения.

## English summary

Unofficial Windows build of
[lastfm-scrobbler](https://github.com/HelpMeImInHell/lastfm-scrobbler) v1.0.1
for scrobbling Yandex Music playback to Last.fm. The official self-contained
build crashes with
`CultureNotFoundException` (1033) when the keyboard input language changes,
because it is published with `InvariantGlobalization=true`. This build flips
the embedded runtimeconfig value to `false`; the file size is unchanged and
the scrobbling logic is untouched. Download the zip from Releases, unpack it,
run `lastfm-scrobbler.exe`, and log in via `File → Log in`. MIT licensed;
original author: Victor K.

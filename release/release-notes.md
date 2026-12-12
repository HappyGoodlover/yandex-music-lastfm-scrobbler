# v1.0.1 — сборка для Windows

Сборка оригинального приложения
[HelpMeImInHell/lastfm-scrobbler](https://github.com/HelpMeImInHell/lastfm-scrobbler)
v1.0.1 для Windows. Отправляет прослушивание из **Яндекс Музыки** в Last.fm
(Яндекс отключил встроенную интеграцию в конце 2024 года). В отличие от
официальной self-contained сборки, здесь отключён `InvariantGlobalization`,
из-за которого приложение падало при смене раскладки клавиатуры.

## Проблема

```
System.Globalization.CultureNotFoundException: Only the invariant culture is
supported in globalization-invariant mode. See
https://aka.ms/GlobalizationInvariantMode for more information.
(Parameter 'culture') 1033 (0x0409) is an invalid culture identifier.
```

Причина: self-contained сборка v1.0.1 собрана с `InvariantGlobalization=true`.
WinForms при смене языка ввода запрашивает культуру `en-US` (1033), которой
в invariant-режиме нет.

## Что изменено

Во встроенном runtimeconfig приложения:

```diff
- "System.Globalization.Invariant": true
+ "System.Globalization.Invariant":false
```

Размер файла не изменился, single-file bundle остался валидным. Логика
скробблинга, авторизация и настройки не затрагивались.

## Установка

1. Скачайте `lastfm-scrobbler-windows-x64.zip`.
2. Распакуйте в любую папку.
3. Запустите `lastfm-scrobbler.exe`.
4. `File → Log in` → авторизуйте Last.fm в браузере → `OK`.

Если приложение уже установлено, замените только exe:
`%LOCALAPPDATA%\Programs\LastfmScrobbler\lastfm-scrobbler.exe`
(предварительно закройте приложение, включая иконку в трее).

## Проверка

- exe: 77 808 777 байт
- SHA256 exe: `45b180f02dc64fb8e2a557a94dd7d8096cc6ff3829bd370f8a861c7cdaebb5ab`
- SHA256 архива: см. `SHA256SUMS.txt`

Если не доверяете готовому exe, возьмите официальную сборку и примените
`tools/patch-invariant.ps1` из репозитория — скрипт делает то же самое
и проверяет результат.

## Совместимость

Windows 10 1809+ / Windows 11, x64. .NET 8 не требуется.

## Благодарности

Оригинал: **Victor K.** —
[HelpMeImInHell/lastfm-scrobbler](https://github.com/HelpMeImInHell/lastfm-scrobbler).
Лицензия MIT. Это неофициальная сборка; автор оригинала не отвечает за
изменения.

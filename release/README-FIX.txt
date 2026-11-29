Last FM Scrobbler for Windows — исправленная сборка
=====================================================

Версия: v1.0.1-invariant-fix
Оригинал: https://github.com/HelpMeImInHell/lastfm-scrobbler

ПРОБЛЕМА
--------
Официальная self-contained сборка v1.0.1 падает при смене раскладки
клавиатуры:

  System.Globalization.CultureNotFoundException: Only the invariant culture
  is supported in globalization-invariant mode. ...
  1033 (0x0409) is an invalid culture identifier.

ПРИЧИНА
-------
Сборка сделана с InvariantGlobalization=true. WinForms при смене языка
ввода запрашивает культуру en-US (1033), которой в этом режиме нет.

ИСПРАВЛЕНИЕ
-----------
Во встроенном runtimeconfig изменено значение:

  "System.Globalization.Invariant": true  ->  false

Размер файла не изменился, single-file bundle остался валидным.
Логика скробблинга не затрагивалась.

УСТАНОВКА
---------
1. Распакуйте архив в любую папку.
2. Запустите lastfm-scrobbler.exe.
3. File -> Log in, авторизуйте Last.fm в браузере, затем нажмите OK.

Если приложение уже установлено, закройте его (включая иконку в трее)
и замените только exe:

  %LOCALAPPDATA%\Programs\LastfmScrobbler\lastfm-scrobbler.exe

ПРОВЕРКА
--------
Размер exe: 77 808 777 байт
SHA256 exe:
  45b180f02dc64fb8e2a557a94dd7d8096cc6ff3829bd370f8a861c7cdaebb5ab

ЛИЦЕНЗИЯ
--------
MIT. Оригинальный автор: Victor K.
Это неофициальная сборка; автор оригинала не отвечает за изменения.

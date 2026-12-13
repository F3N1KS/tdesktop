# Сборка CustomGram под Windows x64

За основу взят [тег v7.5.3](https://github.com/telegramdesktop/tdesktop/tree/v7.5.3), коммит `2ace1e894515be4cf8c9e9c69347346404effe42`. Используйте ветку `feat/stage-1-foundation` с изменениями CustomGram. Команды для неизменённого тега соберут оригинальный клиент. См. [инструкцию выбранной версии](docs/building-win.md).

## Окружение

Рабочий каталог `D:\CustomGram\tdesktop`. Не размещайте файлы официального клиента в дереве сборки. Не запускайте сборку от администратора. Установщику Microsoft может потребоваться UAC.

| Назначение | Путь относительно `D:\CustomGram` |
|---|---|
| Python 3.10.11 x64 | `tools\Python310` |
| Visual Studio Build Tools 2026 | `tools\VS2026` |
| MSYS2, JOM, NuGet, venv Python, Rust | `ThirdParty` |
| Библиотеки x64, Qt 6.12.1 | `Libraries\win64` |
| Временные файлы и кэши | `tmp` и `cache` |
| Генерация CMake и сборка | `tdesktop\out` |
| Личные реквизиты | `private\customgram_api.h` |

На чистой машине установите Git for Windows и [Python 3.10.11](https://www.python.org/downloads/release/python-31011/) в указанный каталог. Git должен быть в PATH или доступен в локальном окружении Codex. Загрузите [Microsoft Build Tools](https://aka.ms/vs/stable/vs_buildtools.exe). Для повторения этой конфигурации используйте версию 18 с действительной подписью Microsoft. Команда для первой установки из `D:\CustomGram` в cmd.exe

```bat
downloads\vs_buildtools.exe --wait --passive --norestart --nocache ^
  --addProductLang en-US ^
  --installPath D:\CustomGram\tools\VS2026 --path cache=D:\CustomGram\cache\vs ^
  --add Microsoft.VisualStudio.Workload.VCTools ^
  --add Microsoft.VisualStudio.Component.VC.Tools.x86.x64 ^
  --add Microsoft.VisualStudio.Component.VC.14.44.17.14.x86.x64 ^
  --add Microsoft.VisualStudio.Component.Windows11SDK.26100 ^
  --add Microsoft.VisualStudio.Component.VC.CMake.Project
```

Английские ресурсы MSVC обязательны для распознавания компилятора в configure FFmpeg. Если есть только русские ресурсы, добавьте English в Visual Studio Installer → Modify → Language packs. Проверьте, что при VSLANG=1033 первая строка вывода cl начинается с Microsoft.

SDK Windows и системные компоненты установщика могут занимать место на C. Скрипт `customgram\env.cmd` устанавливает переменные только для текущего процесса. Для x64 он вызывает `vcvars64.bat 10.0.26100.0 -vcvars_ver=14.44`. Применяется актуальное требование из документации тега, хотя корневой AGENTS.md ещё упоминает VS 2022.

## Подготовка и тест

В PowerShell из каталога исходников

```powershell
Set-Location D:\CustomGram\tdesktop
git submodule update --init --recursive --jobs 4
.\customgram\prepare.cmd
.\customgram\build.cmd test
.\customgram\run.cmd test
```

Проверяйте `$LASTEXITCODE` после каждой команды. Подготовка вызывает `Telegram\build\prepare\win.bat silent`. Штатная переменная `SKIP_DUMPSYMS=1` пропускает отдельную утилиту Breakpad dump_syms, требующую ATL. Telegram её не использует. Сценарий собирает библиотеки и повторно создаёт отсутствующие или устаревшие каталоги по собственному кэшу. Не храните там свои изменения. Если загрузка прервалась, устраните причину и повторите подготовку. Одновременно запускать две подготовки нельзя. Для повторной компиляции при неизменных зависимостях достаточно `build.cmd`.

Режим `test` задаёт `TDESKTOP_API_TEST=ON` и использует общедоступные тестовые параметры из исходников Telegram. Тестовый EXE может подключаться к серверам Telegram. Не выполняйте авторизацию и не распространяйте сборку. Работа с тестовым приложением не требует регистрации на my.telegram.org.

## Личная сборка

1. Создайте приложение для Desktop в [API development tools](https://my.telegram.org/apps) по [официальной инструкции](https://core.telegram.org/api/obtaining_api_id). Если сработал лимит, прекратите повторные запросы и вернитесь позже. Сначала проверьте, не создано ли приложение.
2. Запустите `.\customgram\credentials.cmd` и введите API ID и API Hash локально. Хеш вводится скрыто. Заголовок хранится открытым текстом вне репозитория с NTFS ACL текущего пользователя. Скрипт не принимает секреты в аргументах и не перезаписывает существующий файл.
3. Выполните `.\customgram\build.cmd personal`, затем `.\customgram\run.cmd personal`. Этот режим явно выключает тестовый флаг. Авторизацию проводите самостоятельно в приложении.
4. Перед сменой режима закройте CustomGram. Обе конфигурации используют один каталог CMake, меняют определения компилятора и могут требовать повторной компиляции. Не очищайте `out\Debug`, там находятся профили.

| Вариант | EXE после успешной сборки | Папка профиля рядом с EXE |
|---|---|---|
| test | `out\Debug\CustomGramTest.exe` | `CustomGramTestData` |
| personal | `out\Debug\CustomGram.exe` | `CustomGramData` |

Оба варианта собираются как цель `Telegram` в Debug. Личные реквизиты могут быть извлечены из бинарных файлов. Сохраняйте в тайне всё дерево `out`. Не передавайте ключи через параметры CMake, Git, логи и сообщения. См. [чеклист](SECURITY.md).

## Обновление исходников

`origin` указывает на форк, `upstream` на `https://github.com/telegramdesktop/tdesktop.git`. Для проверки новых версий выполните `git fetch upstream --tags --no-recurse-submodules`. Перед переносом исправлений проверьте изменения конфигурации, модулей, автообновления и путей профиля. После осознанного обновления тега повторите обновление подмодулей и подготовку библиотек. Зависимости берутся из источников upstream, некоторые инструменты устанавливаются по текущей версии. Побайтовая воспроизводимость не гарантируется.

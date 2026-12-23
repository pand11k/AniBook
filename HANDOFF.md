# Handoff: AniAnglia → интерфейс как у Anixart

## Задача
Переделать UI iOS-приложения **AniAnglia** (неофициальный клиент Anixart, ObjC/UIKit) под интерфейс **Anixart** (Android, `com.swiftsoft.anixartd`).

## Где что лежит
- Исходники: `/home/pand11k/Проекты/AniAnglia` (ветка `anixart-ui`, remote `fork` = `git@github.com:slava3435hih/AniAnglia.git`)
- Форк: https://github.com/slava3435hih/AniAnglia (изменения в `master`, коммит `34c1dd90`)
- Собранный IPA: `/home/pand11k/Загрузки/AniAnglia-new.ipa`
- Оригинальные файлы: `/home/pand11k/Загрузки/AniAnglia.ipa`, `/home/pand11k/Загрузки/anixart.apk`
- Распакованный Anixart: `/tmp/opencode/ani/anixart_dec` (apktool в `/tmp/opencode/tools/apktool.jar`)
- SSH-ключ для пуша в форк уже добавлен в GitHub: `~/.ssh/id_ed25519`

## Что уже сделано (палитра/стиль Anixart)
Anixart палитра: фон `#121212` (dark) / `#ffffff` (light), поверхности `#252525` / `#f5f5f5`, акцент `#f04e5c`, текст `#e0e0e0`/`#9e9e9e`/`#757575` (dark) и `#212121`/`#757575`/`#9e9e9e` (light).

Изменённые файлы (`AniAnglia/...`):
- `Misc/AppColor.mm` — новая палитра dark/light
- `Core/AppDelegate.mm` — навбар: opaque фон, без тени, bold 18, tint `#f04e5c`
- `Main/MainTabBarController.mm` — UITabBarAppearance: фон `foregroundColor1`, активный таб `primaryColor`
- `Main/Search/SearchViewController.m` — скруглённая поисковая строка (`searchTextField`, `foregroundColor1`, radius 14)
- `Common/SegmentedPageViewController.mm` — вкладки-пилюли с красным выделением
- `Common/Releases/ReleaseTableViewCell.mm` — переписан под `item_release` Anixart: постер 104×156 radius 16, заголовок 16 semibold, мета «эпизоды • рейтинг ★», описание 12.5 в 4 строки
- `Common/Releases/ReleasesTableViewController.mm` — высота 178, без сепараторов, фон темы
- `Common/Releases/ReleasesCollectionViewController.mm` — карточки radius 16, шрифты, бейдж 30×30
- `Releases/ReleaseViewController.mm` — постер radius 16, заголовок 24, кнопки radius 12/14, белый текст на кнопке «Смотреть»
- `Main/DiscoverViewController.mm` — плитки разделов на `foregroundColor1` с красными иконками
- `.github/workflows/build.yml` — `runs-on: macos-15-intel`

Патч: `/home/pand11k/Загрузки/anianglia-anixart-ui.patch`

## Сборка (важно!)
На Linux iOS собрать нельзя (нет Xcode). Сборка через GitHub Actions форка:
1. https://github.com/slava3435hih/AniAnglia/actions/workflows/build.yml
2. **Run workflow** → branch `master` → Run.
3. Ждать ~5–6 минут. Артефакт `AniAnglia.ipa` внизу страницы запуска (скачается zip).
- `runs-on: macos-latest` и `macos-14` НЕ работают: это arm64-раннеры (очередь/неподдерживаемая конфигурация). Рабочий вариант — **`macos-15-intel`**.
- Последний успешный запуск: https://github.com/slava3435hih/AniAnglia/actions/runs/51460153165

Чтобы залить новые правки:
```bash
cd ~/Проекты/AniAnglia
git add -A && git commit -m "..."
GIT_SSH_COMMAND="ssh -o BatchMode=yes" git push fork anixart-ui:master
```
Потом снова Run workflow.

## Установка на iPhone
IPA не подписан. Варианты:
- TrollStore (у пользователя есть `~/TrollRestore_Linux`, TrollStore): перекинуть IPA на iPhone (Telegram/iCloud/Files) → открыть → Share → TrollStore → Install.
- Sideloadly (Windows/Mac).
- По USB с Linux не получилось: нет `usbmuxd`/`ifuse`, телефон не определялся.

## Ограничения окружения
- Websearch недоступен (платный провайдер). GitHub API иногда упирается в rate limit (60/час на IP) — можно парсить HTML страницы GitHub.
- `gh` CLI не установлен.
- Xcode/iOS SDK на Linux отсутствуют.

## Что можно доделать дальше
- Плавающий капсульный нижний таббар как в Anixart (сейчас обычный).
- Детальный экран релиза: hero-секция, чипы статуса/жанров, блок эпизодов, рейтинг-виджет.
- Профиль и настройки: карточки-секции, красные иконки.
- Шрифты Anixart (Proxima Nova / Roboto) из APK (`res/font`).
- Вкладки: у Anixart внизу Главная / Обзор / Закладки / Лента + поиск, профиль в шапке.

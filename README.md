<div align="center">
  <img src="https://github.com" alt="AniBook Logo" width="120" height="120" style="border-radius: 24px;" />
  <h1>AniBook</h1>
  <p><b>Неофициальный iOS-клиент Anixart с переработанным интерфейсом</b></p>

  <p>
    <a href="https://github.com">
      <img src="https://shields.io" alt="Latest Release" />
    </a>
    <a href="https://github.com">
      <img src="https://shields.io" alt="Build Status" />
    </a>
    <a href="https://github.com">
      <img src="https://shields.io" alt="Stars" />
    </a>
    <a href="https://github.com">
      <img src="https://shields.io" alt="License" />
    </a>
  </p>

  <p>
    <a href="#-возможности">Возможности</a> •
    <a href="#-скриншоты">Скриншоты</a> •
    <a href="#-скачать-и-установить">Установка</a> •
    <a href="#-сборка-из-исходников">Сборка</a>
  </p>
</div>

---

## 📱 О проекте

**AniBook** — это лёгкий и современный iOS-клиент для платформы **Anixart**, выполненный в фирменной тёмной стилистике. Проект является форком приложения *AniAnglia* с полностью переработанным дизайном и улучшенным пользовательским опытом.

> [!NOTE]
> Исходный код полностью открыт, а `.ipa`-сборки компилируются автоматически через **GitHub Actions**.

---

## ✨ Возможности

- **Каталог в стиле Anixart** — удобная сетка карточек тайтлов с быстрой навигацией.
- **Умный поиск** — поиск по базе аниме-релизов и профилям других пользователей.
- **Синхронизация списков** — управление закладками («Смотрю», «В планах», «Просмотрено» и др.) и выставление оценок.
- **Личный профиль** — просмотр подробной статистики и активности аккаунта.
- **Темы оформления** — полноценная поддержка тёмной и светлой тем iOS.

---

## 📸 Скриншоты

<div align="center">
  <!-- Замени ссылки ниже на свои скриншоты из папки repo/ -->
  <img src="repo/screenshot1.png" width="24%" alt="Главная" />
  <img src="repo/screenshot2.png" width="24%" alt="Страница тайтла" />
  <img src="repo/screenshot3.png" width="24%" alt="Поиск" />
  <img src="repo/screenshot4.png" width="24%" alt="Профиль" />
</div>

---

## 📥 Скачать и установить

Готовые `.ipa`-файлы доступны в разделе **[Releases](https://github.com)** или в артефактах последней успешной сборки во вкладке **[Actions](https://github.com)**.

### Способы установки на iPhone / iPad:
1. **[TrollStore](https://github.com)** *(рекомендуется, если поддерживает ваша версия iOS)* — постоянная установка без переподписи каждые 7 дней.
2. **[Sideloadly](https://sideloadly.io)** или **AltStore / SideStore** — установка через ПК с помощью вашего Apple ID.

---

## 🛠 Сборка из исходников

### Автоматическая (GitHub Actions)
Сборка запускается автоматически при каждом пуше в ветку `master`. Также вы можете запустить её вручную:
1. Перейдите во вкладку **Actions** → **Build iOS App**.
2. Нажмите **Run workflow**.
3. Скачайте готовый `.ipa` из блока **Artifacts** после завершения.

### Локальная (через Xcode)
Требуется macOS и установленный Xcode:

```bash
git clone https://github.com
cd AniBook
open anibook.xcodeproj
```
Выберите целевое устройство или симулятор и запустите сборку схемы **`anibook`** (`Cmd + R`).

---

## 🤝 Обратная связь и вклад

Нашли баг или хотите предложить новую фичу? Создайте **[Issue](https://github.com)** с подробным описанием проблемы и приложите скриншоты, если это возможно.

---

## 🙏 Благодарности

- **[Toilettrauma](https://github.com)** — за оригинальный проект [AniAnglia](https://github.com), послуживший основой (лицензия MIT).
- Сообществу **Anixart**.

---

<div align="center">
  Разработано <a href="https://github.com"><b>pand11k</b></a>
</div>

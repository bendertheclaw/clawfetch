# ClawFetch 🎬

**Минималистичный CLI для поиска и скачивания фильмов с rutor.info**

Быстро. Без авторизации. Просто работает.

## Features

- 🔍 Поиск по rutor.info без капчи и логина
- 📥 Прямое добавление в Transmission
- 🎯 Фильтрация по качеству (1080p, 720p, 4K)
- 📊 Проверка размера и сидов

## Usage

```bash
clawfetch "The Matrix" -q 1080p -m 15
clawfetch "Матрица" -m 10
clawfetch search "Interstellar"
```

## Tech Stack

- bash + curl
- Transmission RPC API
- rutor.info (magnet links)

## License

MIT © 2026

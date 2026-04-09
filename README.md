# astra-wsl-builder

Сборка WSL-дистрибутивов на базе Astra Linux.

## Поддерживаемые версии

| Образ      | Дистрибутив       | Артефакт                   |
|------------|-------------------|----------------------------|
| `astra18/` | Astra Linux 1.8.5 | `dist/AstraSE18-1.8.5.wsl` |
| `astra17/` | Astra Linux 1.7.5 | `dist/AstraSE17-1.7.5.wsl` |

## Структура проекта

```
.
├── Makefile
├── common/
│   ├── rootfs/          # Общие файлы для всех образов
│   │   └── etc/
│   │       ├── oobe.sh
│   │       └── wsl.conf
│   ├── astra18.ico
│   └── astra17.ico
├── astra18/
│   ├── Dockerfile
│   └── rootfs/etc/wsl-distribution.conf
├── astra17/
│   ├── Dockerfile
│   └── rootfs/etc/wsl-distribution.conf
└── dist/                # Собранные .wsl файлы
```

## Требования

- Docker Desktop (Windows)
- GNU Make
- WSL 2 - обязателен для GUI-приложений (WSLg) и полноценного доступа к файловой системе хоста

## Сборка

```bash
# Оба образа
make all

# Отдельно
make build18
make build17

# Очистить артефакты и образы
make clean
```

Готовые `.wsl` файлы появятся в папке `dist/`.

## Установка в WSL

```powershell
wsl --install --from-file dist\AstraSE18-1.8.5.wsl --version 2
# или
wsl --install --from-file dist\AstraSE17-1.7.5.wsl --version 2
```
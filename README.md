# syscheck

[![ShellCheck Linter](https://github.com/mrchips526/syscheck/actions/workflows/shellcheck.yml/badge.svg)](https://github.com/mrchips526/syscheck/actions/workflows/shellcheck.yml)

**syscheck** — компактная консольная утилита (CLI) на Bash для быстрой диагностики состояния Linux-систем и серверов.

Позволяет системным администраторам и пользователям за пару секунд оценить нагрузку на ресурсы, проверить доступность сети, DNS и статус ключевых служб.

## Возможности
- **System Info:** отображение имени хоста, версии ОС, ядра Linux, архитектуры и времени работы (uptime).
- **CPU & RAM:** расчёт текущей нагрузки процессора относительно количества ядер и процента занятой оперативной памяти.
- **Disk:** контроль заполненности корневого раздела (`/`).
- **Network & DNS:** разделение проверки базовой доступности сети (`8.8.8.8`) и разрешения доменных имён (`google.com`).
- **Services:** проверка состояния выбранных служб `systemd` через конфиг или флаг `--services`.
- **JSON Output:** структурированный вывод результатов (`--json`) для интеграции с веб-панелями и системами мониторинга.
- **Exit Codes:** стандартные коды возврата Linux (`0` — OK, `1` — WARNING, `2` — FAILED).

## Демонстрация работы

<p align="center">
  <img src="demo.png" alt="SysCheck Terminal Output" width="650">
</p>

## Установка и использование

```bash
git clone https://github.com/mrchips526/syscheck.git
cd syscheck
./syscheck.sh
```

### Примеры запуска с параметрами

```bash
# Показать справку
./syscheck.sh --help

# Переопределить список проверяемых служб (вместо списка из конфига)
./syscheck.sh --services cron,ssh

# Получить результат в формате JSON
./syscheck.sh --json
```

## Настройка порогов
Пороги срабатывания для CPU, RAM, диска и список служб по умолчанию настраиваются в файле `config/default.conf`.

## План развития (Roadmap)
- [x] Базовая диагностика ресурсов, сети и служб
- [x] Конфигурационный файл, CLI-флаги (`--services`, `--json`, `--help`), коды возврата и CI ShellCheck
- [ ] Web Dashboard для визуального мониторинга
FROM python:3.12-slim

# Безопасность: запускаем от non-root пользователя
RUN useradd -m -u 1000 botuser

WORKDIR /app

# Ставим зависимости отдельным слоем (кэшируется Docker'ом)
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

# Передаём права пользователю
RUN chown -R botuser:botuser /app
USER botuser

# Для нормальных логов в реальном времени
ENV PYTHONUNBUFFERED=1
ENV PYTHONDONTWRITEBYTECODE=1

# Healthcheck: проверяем что HTTP-сервер жив (только если задан PORT)
HEALTHCHECK --interval=30s --timeout=10s --start-period=15s --retries=3 \
    CMD python -c "import os, urllib.request; urllib.request.urlopen('http://localhost:' + os.environ.get('PORT','10000') + '/health')" || exit 1

CMD ["python", "bot.py"]

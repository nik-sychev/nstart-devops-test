# Dockerfile для двуэтапной сборки контейнера
# В основу используемых команд положены рекомендации по best practies по docker
# https://docs.docker.com/build/building/best-practices/

# Выбираем лекговесный образ для сборки
FROM debian:12-slim AS builder

# Устанавливаем только те зависимости, которые нужны для билда, это ускорит сборку, рекомендованные зависимости скипаем
RUN apt-get update && \
    apt-get install -y --no-install-recommends g++ cmake make && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /build
COPY CMakeLists.txt ./
COPY src/ ./src/
RUN cmake -S . -B build && cmake --build build

# Выбираем легковесный образ для деплоя
FROM debian:12-slim

LABEL \
nstart.name="HTTP square service C++" \
nstart.description="Service for calculating the square of a number" \
nstart.version="1.0"

# Собираем минимальное число команд для билда, чтобы уменшить количество слоев
RUN groupadd -r cxx && useradd --no-log-init -r -g cxx cxx
COPY --from=builder /build/build/test-service /usr/local/bin/test-service

USER cxx

# Декларируем используемый порт
EXPOSE 8080
ENTRYPOINT ["test-service"]
CMD ["8080"]
# Stage 1: instalar dependencias
FROM python:3.12-slim AS build
WORKDIR /app
COPY requirements.txt ./
RUN pip install --no-cache-dir --prefix=/install -r requirements.txt

# Stage 2: ejecutar
FROM python:3.12-slim
WORKDIR /app
ENV PORT=8080
RUN apt-get update && apt-get upgrade -y --no-install-recommends && rm -rf /var/lib/apt/lists/* && groupadd -r app && useradd -r -g app app
COPY --from=build /install /usr/local
COPY app ./app
USER app
EXPOSE 8080
CMD ["sh", "-c", "uvicorn app.main:app --host 0.0.0.0 --port $PORT"]

# --- Etapa 1: El Constructor ---
# Usamos una imagen completa de Node para instalar dependencias y construir el cliente
FROM node:22-alpine AS builder

WORKDIR /app

# Copiamos los package.json y instalamos dependencias del servidor
COPY package*.json ./
RUN npm install

# Copiamos los package.json del cliente y los instalamos
COPY client/package*.json ./client/
RUN npm install --prefix client

# Copiamos el resto del código
COPY . .

# Construimos la versión de producción de React
RUN npm run build


# --- Etapa 2: La Imagen Final de Producción ---
# Usamos una imagen ligera de Node porque ya no necesitamos las herramientas de construcción
FROM node:22-alpine

WORKDIR /app

# Copiamos solo lo necesario desde la etapa del constructor
COPY --from=builder /app/package*.json ./
COPY --from=builder /app/node_modules ./node_modules
COPY --from=builder /app/client/build ./client/build
COPY --from=builder /app/models ./models
COPY --from=builder /app/server.js ./

# Le decimos a Docker que nuestra app se ejecuta en este puerto
EXPOSE 5001

# El comando para iniciar la aplicación
CMD ["node", "server.js"]
FROM node:20

WORKDIR /app

# Instalar dependencias
COPY package*.json ./
RUN npm install

# Copiar código
COPY . .

# Build de producción
RUN npm run build

# Exponer puerto
EXPOSE 3000

# Arranque en producción
CMD ["node", ".next/standalone/server.js"]
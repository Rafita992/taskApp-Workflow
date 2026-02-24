# ──────────────────────────────────────────────
# Stage 1 — base: instala dependencias
# ──────────────────────────────────────────────
FROM node:20-alpine AS base
WORKDIR /app
COPY package*.json ./
RUN npm ci

# ──────────────────────────────────────────────
# Stage 2 — test: ejecuta los tests unitarios
# Si fallan, el build se detiene aquí.
# ──────────────────────────────────────────────
FROM base AS test
COPY . .
RUN npm test

# ──────────────────────────────────────────────
# Stage 3 — dev: servidor de desarrollo con hot-reload
# Uso: docker build --target dev -t taskapp:dev .
#       docker run -p 3000:3000 -v $(pwd)/src:/app/src taskapp:dev
# ──────────────────────────────────────────────
FROM base AS dev
COPY . .
EXPOSE 3000
CMD ["npm", "run", "dev"]

# ──────────────────────────────────────────────
# Stage 4 — build: genera los ficheros estáticos
# ──────────────────────────────────────────────
FROM test AS build
RUN npm run build

# ──────────────────────────────────────────────
# Stage 5 — production: sirve con Nginx
# ──────────────────────────────────────────────
FROM nginx:1.27-alpine AS production
COPY --from=build /app/dist /usr/share/nginx/html
COPY nginx.conf /etc/nginx/conf.d/default.conf
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]

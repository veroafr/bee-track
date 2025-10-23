# Etapa 1 — Compilación del proyecto Flutter
FROM ghcr.io/cirruslabs/flutter:stable AS build

# Directorio de trabajo
WORKDIR /app

# Copiar el proyecto completo
COPY . .

# Activar Flutter web y compilar en modo release
RUN flutter config --enable-web
RUN flutter build web --release

# Etapa 2 — Servidor web Nginx
FROM nginx:1.27-alpine

# Borrar configuración por defecto y copiar la nuestra (opcional)
RUN rm -rf /usr/share/nginx/html/*

# Copiar el build de Flutter desde la etapa anterior
COPY --from=build /app/build/web /usr/share/nginx/html

# Exponer el puerto 80
EXPOSE 80

# Iniciar Nginx
CMD ["nginx", "-g", "daemon off;"]

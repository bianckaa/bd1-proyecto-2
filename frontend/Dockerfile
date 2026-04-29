FROM nginx:alpine

# Copiar configuracion de nginx
COPY nginx.conf /etc/nginx/conf.d/default.conf

# Copiar archivos estaticos
COPY . /usr/share/nginx/html/

EXPOSE 80

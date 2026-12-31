# NON TESTÉ dans l'environnement de développement (pas de Docker disponible) : à vérifier chez vous.
FROM node:22-alpine
WORKDIR /app
COPY . .
ENV PORT=3000 DATA_DIR=/data
VOLUME /data
EXPOSE 3000
USER node
CMD ["node", "server/index.js"]

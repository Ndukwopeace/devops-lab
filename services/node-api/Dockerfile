FROM node:22-slim

WORKDIR /app

COPY package.json package-lock.json ./

RUN npm ci --omit=dev

COPY app.js server.js database.js ./

USER node

EXPOSE 4000

CMD ["node", "server.js"]
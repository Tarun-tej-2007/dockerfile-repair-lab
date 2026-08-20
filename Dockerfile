FROM node:20-alpine

WORKDIR /app

COPY package*.json ./

RUN npm ci --omit=dev

COPY app.js ./
COPY src ./src
COPY public ./public

EXPOSE 8080

CMD ["npm", "start"]

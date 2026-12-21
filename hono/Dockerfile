FROM node:24-bookworm-slim
WORKDIR /app
COPY package*.json ./
RUN npm ci
COPY app.ts app.ts
ENV NODE_ENV=production
CMD ["node", "app.ts"]

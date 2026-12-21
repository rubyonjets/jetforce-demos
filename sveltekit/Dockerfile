FROM node:24-bookworm-slim AS build
WORKDIR /app
COPY package*.json ./
RUN npm ci
COPY vite.config.js vite.config.js
COPY src/ src/
RUN npm run build

FROM node:24-bookworm-slim
WORKDIR /app
COPY --from=build /app/package.json .
COPY --from=build /app/build ./build
ENV NODE_ENV=production HOST=0.0.0.0 PORT=8080
CMD ["node", "build"]

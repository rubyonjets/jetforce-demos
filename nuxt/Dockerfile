FROM node:24-bookworm-slim AS build
WORKDIR /app
COPY package*.json ./
RUN npm ci
COPY app/app.vue app/app.vue
COPY nuxt.config.ts nuxt.config.ts
RUN npm run build

FROM node:24-bookworm-slim
WORKDIR /app
COPY --from=build /app/.output ./.output
ENV NODE_ENV=production HOST=0.0.0.0 PORT=8080
CMD ["node", ".output/server/index.mjs"]

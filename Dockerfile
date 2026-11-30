# 親親小鎮正式環境：一個容器同時跑 Colyseus 伺服器和建置好的前端。
# 資料庫放在 /data（部署時要掛一塊會保留的磁碟，ADR-0009）。
# 建置：docker build --build-arg VITE_DISCORD_CLIENT_ID=<Client ID> -t kisskiss-town .

FROM node:24-slim AS build
WORKDIR /app
COPY package.json package-lock.json ./
COPY apps/server/package.json apps/server/
COPY apps/client/package.json apps/client/
RUN npm ci
COPY apps apps
# 前端建置時就寫進去，不是秘密（Discord 的 Client ID 本來就公開）
ARG VITE_DISCORD_CLIENT_ID
ENV VITE_DISCORD_CLIENT_ID=$VITE_DISCORD_CLIENT_ID
RUN npm run build -w client && npm run build -w server

FROM node:24-slim
WORKDIR /app
ENV NODE_ENV=production KISSKISS_DB=/data/kisskiss.db PORT=2567
COPY package.json package-lock.json ./
COPY apps/server/package.json apps/server/
COPY apps/client/package.json apps/client/
RUN npm ci --omit=dev -w server
COPY --from=build /app/apps/server/build apps/server/build
COPY --from=build /app/apps/client/dist apps/client/dist
EXPOSE 2567
CMD ["node", "apps/server/build/index.js"]

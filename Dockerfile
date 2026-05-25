FROM node:22-slim AS deps
WORKDIR /app
RUN apt-get update && apt-get install -y python3 make gcc g++ && rm -rf /var/lib/apt/lists/*
COPY package*.json ./
COPY server/package*.json ./server/
COPY shared/package*.json ./shared/
COPY client/package*.json ./client/
RUN npm install --cache /tmp/npm-cache

FROM deps AS builder
COPY . .
RUN npm run build:server

FROM node:22-slim AS runtime
WORKDIR /app
RUN apt-get update && apt-get install -y python3 make gcc g++ && rm -rf /var/lib/apt/lists/*
COPY package*.json ./
COPY server/package*.json ./server/
COPY shared/package*.json ./shared/
COPY client/package*.json ./client/
RUN npm install --omit=dev --cache /tmp/npm-cache

COPY --from=builder /app/server/dist ./server/dist
COPY --from=builder /app/shared ./shared
COPY client/dist ./client/dist

EXPOSE 3001
ENV NODE_ENV=production
CMD ["npm", "run", "start", "-w", "server"]

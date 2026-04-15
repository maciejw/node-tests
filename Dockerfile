# syntax=docker/dockerfile:1

ARG NODE_VERSION=24.13.1
ARG NPM_CACHE_ID=node-tests-npm-cache
ARG NODE_MODULES_CACHE_ID=node-tests-node-modules-local

FROM node:${NODE_VERSION}-alpine AS base

WORKDIR /usr/src/app

FROM base AS restore

ARG NPM_CACHE_ID
ARG NODE_MODULES_CACHE_ID

RUN --mount=type=bind,source=package.json,target=package.json,readonly \
    --mount=type=bind,source=package-lock.json,target=package-lock.json,readonly \
    --mount=type=cache,id=${NPM_CACHE_ID},target=/root/.npm \
    --mount=type=cache,id=${NODE_MODULES_CACHE_ID},target=/usr/src/app/node_modules \
    npm ci

FROM node:${NODE_VERSION}-alpine AS dev

WORKDIR /usr/src/app

COPY package*.json ./
RUN npm ci

EXPOSE 8080

CMD ["npm", "run", "dev"]

FROM restore AS test

ARG NODE_MODULES_CACHE_ID

COPY package*.json ./
COPY tsconfig.json webpack.config.js ./
COPY public ./public
COPY src ./src

RUN --mount=type=cache,id=${NODE_MODULES_CACHE_ID},target=/usr/src/app/node_modules \
    npm run test --if-present

FROM restore AS build

ARG NODE_MODULES_CACHE_ID

COPY package*.json ./
COPY tsconfig.json webpack.config.js ./
COPY public ./public
COPY src ./src

RUN --mount=type=cache,id=${NODE_MODULES_CACHE_ID},target=/usr/src/app/node_modules \
    npm run build

FROM node:${NODE_VERSION}-alpine AS runtime

ENV NODE_ENV=production
WORKDIR /usr/src/app

RUN npm install -g serve

COPY --from=build /usr/src/app/dist ./dist

EXPOSE 8080

CMD ["serve", "dist", "-l", "8080"]

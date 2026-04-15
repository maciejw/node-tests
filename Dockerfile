# syntax=docker/dockerfile:1

ARG NODE_VERSION=24.13.1
ARG BUILDKIT_YARN_CACHE_ID=node-tests-yarn-cache

FROM node:${NODE_VERSION}-alpine AS base

WORKDIR /usr/src/app

RUN corepack enable

FROM base AS restore

ARG BUILDKIT_YARN_CACHE_ID

COPY package.json yarn.lock .yarnrc.yml ./

RUN --mount=type=cache,id=${BUILDKIT_YARN_CACHE_ID},target=/var/cache/yarn \
    YARN_CACHE_FOLDER=/var/cache/yarn yarn install --immutable

FROM base AS dev

ARG BUILDKIT_YARN_CACHE_ID

COPY package.json yarn.lock .yarnrc.yml ./

RUN --mount=type=cache,id=${BUILDKIT_YARN_CACHE_ID},target=/var/cache/yarn \
    YARN_CACHE_FOLDER=/var/cache/yarn yarn install --immutable

EXPOSE 8080

CMD ["sh", "-c", "yarn install && yarn dev"]

FROM restore AS test

ARG BUILDKIT_YARN_CACHE_ID

COPY package.json yarn.lock .yarnrc.yml ./
COPY tsconfig.json webpack.config.js ./
COPY public ./public
COPY src ./src

RUN --mount=type=cache,id=${BUILDKIT_YARN_CACHE_ID},target=/var/cache/yarn \
    YARN_CACHE_FOLDER=/var/cache/yarn yarn test

FROM restore AS build

ARG BUILDKIT_YARN_CACHE_ID

COPY package.json yarn.lock .yarnrc.yml ./
COPY tsconfig.json webpack.config.js ./
COPY public ./public
COPY src ./src

RUN --mount=type=cache,id=${BUILDKIT_YARN_CACHE_ID},target=/var/cache/yarn \
    YARN_CACHE_FOLDER=/var/cache/yarn yarn build

FROM node:${NODE_VERSION}-alpine AS runtime

ENV NODE_ENV=production
WORKDIR /usr/src/app

RUN npm install -g serve

COPY --from=build /usr/src/app/dist ./dist

EXPOSE 8080

CMD ["serve", "dist", "-l", "8080"]

# syntax = docker/dockerfile:1

FROM node:26-alpine AS build_image
WORKDIR /app

COPY ["package.json", "package-lock.json*", "./"]
COPY domutils-compat ./domutils-compat

RUN npm install --no-fund --no-audit
COPY . .

RUN npm run build

ARG USE_SENTRY
RUN --mount=type=secret,id=SENTRY_AUTH_TOKEN,env=SENTRY_AUTH_TOKEN if [ -n "$USE_SENTRY" ]; then npm run sentry-docker; fi

RUN npm install --no-audit --no-fund --omit=dev && wget https://gobinaries.com/tj/node-prune --output-document - | /bin/sh && node-prune

FROM node:26-alpine
WORKDIR /app
COPY --from=build_image /app/package.json ./package.json
COPY --from=build_image /app/dist ./dist
COPY --from=build_image /app/node_modules ./node_modules
COPY --from=build_image /app/domutils-compat ./domutils-compat

RUN chown -R 1000:1000 /app
USER 1000

EXPOSE 8080
CMD ["npm", "run", "start"]
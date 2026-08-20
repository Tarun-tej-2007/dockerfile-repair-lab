# Dockerfile Repair Notes

## Build failure reproduced

Command:

```bash
docker build -t app:fixed .
```

First failure:

- Step: internal metadata resolution for `FROM node:notfound`
- Error: `failed to resolve source metadata for docker.io/library/node:notfound`

## Break families and causes

- Base image: `node:notfound` does not exist.
- Dependencies: `RUN npm install package-lock.json` passes a filename as a package argument instead of installing dependencies.
- WORKDIR / paths: `WORKDIR /wrong` is set after `COPY`, so later file paths do not match the app layout.
- Build context: `.dockerignore` excluded `src`, but `app.js` requires `./src/routes` and `./src/utils`.
- Startup command: `CMD ["npm", "run", "production"]` points to a missing script.

## Fixes applied

- Switched to `node:20-alpine` for a lightweight supported base image.
- Set `WORKDIR` before copying files.
- Copied `package*.json` first and installed with `npm ci --omit=dev` for cache-friendly deterministic installs.
- Copied `app.js`, `src`, and `public` into the image.
- Changed startup to `npm start`.
- Removed `src` from `.dockerignore` so the build context includes the application code.

## Validation plan

1. `docker build -t app:fixed .`
2. `docker run -p 8080:8080 app:fixed`

## Optimization notes

- Dependency install now happens before source copy to preserve layer cache reuse.
- The Alpine base image keeps the image lightweight.
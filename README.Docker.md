### Building and running your application

Install dependencies and build the frontend locally with:
`corepack yarn install`
`yarn build`

Serve the built app locally with:
`yarn start`

Start the watcher-based development container with:
`docker compose up dev --build`

Start the containerized version with:
`docker compose up --build`

Your application will be available at http://localhost:8080.

The `dev` service bind-mounts the repo into the container and regenerates PnP metadata
inside the mounted repo on startup, so it does not rely on `node_modules`. The workspace
cache lives under `.yarn/cache`, which keeps host and container PnP paths consistent.
If `package.json` or `yarn.lock` changes, rebuild the dev service:
`docker compose up dev --build`

### Build cache behavior

The Dockerfile uses separate stages for dependency restore, test, build, and runtime:
- `restore` shares a stable Yarn cache mount during Docker builds
- `test` and `build` reuse the same Yarn cache mount while resolving dependencies via PnP
- `runtime` copies only `dist/`

Local `docker compose` builds use defaults:
- `BUILDKIT_YARN_CACHE_ID=node-tests-yarn-cache`

To share the Yarn build cache on one builder across CI jobs, pass a stable cache ID, for example:
`docker build --build-arg BUILDKIT_YARN_CACHE_ID=node-tests-yarn-cache -t myapp .`

To run the placeholder test stage explicitly:
`docker build --target test --build-arg BUILDKIT_YARN_CACHE_ID=node-tests-yarn-cache .`

### Deploying your application to the cloud

First, build your image, e.g.: `docker build -t myapp .`.
If your cloud uses a different CPU architecture than your development
machine (e.g., you are on a Mac M1 and your cloud provider is amd64),
you'll want to build the image for that platform, e.g.:
`docker build --platform=linux/amd64 -t myapp .`.

Then, push it to your registry, e.g. `docker push myregistry.com/myapp`.

Consult Docker's [getting started](https://docs.docker.com/go/get-started-sharing/)
docs for more detail on building and pushing.

### References
* [Docker's Node.js guide](https://docs.docker.com/language/nodejs/)

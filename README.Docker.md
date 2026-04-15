### Building and running your application

Install dependencies and build the frontend locally with:
`npm install`
`npm run build`

Serve the built app locally with:
`npm run start`

Start the watcher-based development container with:
`docker compose up dev --build`

Start the containerized version with:
`docker compose up --build`

Your application will be available at http://localhost:8080.

The `dev` service bind-mounts the repo into the container, keeps `node_modules`
in a named Docker volume, and keeps the npm cache in a separate named Docker volume
for faster repeated installs. If `package.json` or `package-lock.json` changes, rebuild
the dev service:
`docker compose up dev --build`

### Build cache behavior

The Dockerfile uses separate stages for dependency restore, test, build, and runtime:
- `restore` shares a stable npm download cache on one builder machine
- `test` and `build` reuse a `node_modules` cache keyed by `NODE_MODULES_CACHE_ID`
- `runtime` copies only `dist/`

Local `docker compose` builds use defaults:
- `NPM_CACHE_ID=node-tests-npm-cache`
- `NODE_MODULES_CACHE_ID=node-tests-node-modules-local`

To isolate `node_modules` per CI job while still sharing the npm cache on the same builder, pass a unique `NODE_MODULES_CACHE_ID`, for example:
`docker build --build-arg NODE_MODULES_CACHE_ID=node-modules-$CI_JOB_ID -t myapp .`

To run the placeholder test stage explicitly:
`docker build --target test --build-arg NODE_MODULES_CACHE_ID=node-modules-local .`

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

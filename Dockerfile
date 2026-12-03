# The tryVidimus MCP server as a container (stdio). Run it with:
#   docker run -i --rm -e TRYVIDIMUS_API_KEY=sk_test_... <image>
# The key is never baked into the image: it is passed at run time.
FROM node:25-alpine@sha256:bdf2cca6fe3dabd014ea60163eca3f0f7015fbd5c7ee1b0e9ccb4ced6eb02ef4 AS build
WORKDIR /app
RUN corepack enable
COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./
RUN pnpm install --frozen-lockfile --ignore-scripts
COPY . .
RUN pnpm build:npm

FROM node:25-alpine@sha256:bdf2cca6fe3dabd014ea60163eca3f0f7015fbd5c7ee1b0e9ccb4ced6eb02ef4
WORKDIR /app
# Same layout as the npm package: the server reads ../package.json next to dist/.
COPY --from=build /app/dist-npm ./
USER node
ENTRYPOINT ["node", "/app/dist/tryvidimus-mcp.mjs"]

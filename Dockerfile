FROM node:22-slim AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --no-audit --no-fund
COPY . .
RUN npm run build:web \
  && mkdir -p output/server \
  && node -e "import('esbuild').then(async ({build})=>{const {readFile}=await import('node:fs/promises');const license=await readFile('node_modules/aws4fetch/LICENSE','utf8');await build({entryPoints:['deploy/web.mjs'],outfile:'output/server/web.mjs',platform:'node',target:'node22.12',format:'esm',bundle:true,banner:{js:'/*! aws4fetch\n'+license+' */'}})})"

FROM node:22-slim
WORKDIR /app
COPY --from=build /app/output/server/web.mjs ./deploy/web.mjs
COPY --from=build /app/output/web/ ./output/web/
ENV HUMANOIT_WEB_HOST=0.0.0.0 PORT=8080
EXPOSE 8080
CMD ["node", "deploy/web.mjs"]

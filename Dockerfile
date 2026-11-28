# Multi-stage production container for Modern Learning Skills (M.L.S)
FROM node:22-alpine AS builder
WORKDIR /app

ARG SUPABASE_URL=""
ARG SUPABASE_ANON_KEY=""
ARG APP_ENV="production"
ARG ENABLE_DEMO_FALLBACK="false"

ENV SUPABASE_URL=${SUPABASE_URL}
ENV SUPABASE_ANON_KEY=${SUPABASE_ANON_KEY}
ENV APP_ENV=${APP_ENV}
ENV ENABLE_DEMO_FALLBACK=${ENABLE_DEMO_FALLBACK}

COPY package.json ./
COPY scripts ./scripts
COPY assets ./assets
COPY css ./css
COPY images ./images
COPY js ./js
COPY *.html ./

RUN node scripts/build.mjs

FROM nginx:1.27-alpine AS runner
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=builder /app/dist /usr/share/nginx/html
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]

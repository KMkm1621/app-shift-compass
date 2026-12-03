FROM node:20-alpine AS build
WORKDIR /app

# Install deps first so a source-only change reuses the cached layer.
COPY package*.json ./
RUN npm install

COPY . .

# NEXT_PUBLIC_* values are inlined at build time, so they have to be present
# here — not only at runtime. The Supabase URL and publishable key are the
# app's; the API base URL is only for an optional backend.
ARG NEXT_PUBLIC_SUPABASE_URL=""
ARG NEXT_PUBLIC_SUPABASE_ANON_KEY=""
ARG NEXT_PUBLIC_API_BASE_URL=""
ENV NEXT_PUBLIC_SUPABASE_URL=$NEXT_PUBLIC_SUPABASE_URL
ENV NEXT_PUBLIC_SUPABASE_ANON_KEY=$NEXT_PUBLIC_SUPABASE_ANON_KEY
ENV NEXT_PUBLIC_API_BASE_URL=$NEXT_PUBLIC_API_BASE_URL
RUN npm run build

FROM node:20-alpine
WORKDIR /app
ENV NODE_ENV=production

COPY --from=build /app/package.json /app/package-lock.json* ./
RUN npm install --omit=dev
COPY --from=build /app/.next ./.next
COPY --from=build /app/public ./public

EXPOSE 3001
CMD ["npm", "start"]

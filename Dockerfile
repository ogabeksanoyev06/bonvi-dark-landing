# Build stage with Bun
FROM oven/bun:1 AS builder

WORKDIR /app

# Copy package files
COPY package.json bun.lock ./

# Install dependencies using bun
RUN bun install --frozen-lockfile

# Copy application files
COPY . .

# Build the application
RUN bun run build

# Production stage
FROM node:20-alpine AS runner

WORKDIR /app

# Create non-root user for security
RUN addgroup --system --gid 1001 nodejs && \
    adduser --system --uid 1001 nuxtjs

# Copy built application from builder
COPY --from=builder --chown=nuxtjs:nodejs /app/.output ./.output
COPY --from=builder --chown=nuxtjs:nodejs /app/package.json ./
# Copy .env file if exists (for runtime environment variables)
COPY --from=builder --chown=nuxtjs:nodejs /app/.env* ./

# Switch to non-root user
USER nuxtjs

# Expose port (Nuxt default is 3000)
EXPOSE 3000

# Set environment to production
ENV NODE_ENV=production
ENV NITRO_PORT=3000


# Start the application
CMD ["node", ".output/server/index.mjs"]

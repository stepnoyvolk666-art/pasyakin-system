# PASYAKIN SYSTEM - Multi-stage Docker Build
# ===========================================

# Stage 1: Dependencies
FROM ruby:3.3.5-alpine AS dependencies

LABEL maintainer="Sergey Pasyakin <contact@pasyakinsystem.com>"

# Install system dependencies
RUN apk add --no-cache \
    build-base \
    postgresql-dev \
    git \
    nodejs \
    npm \
    yarn \
    tzdata \
    vim

# Set working directory
WORKDIR /app

# Copy Gemfile and Gemfile.lock
COPY Gemfile Gemfile.lock ./

# Install gems
RUN bundle config set --local without 'development test' && \
    bundle install -j4 --retry 3

# Stage 2: Build assets
FROM dependencies AS build

# Install additional build dependencies
RUN apk add --no-cache \
    postgresql-client \
    npm

# Copy application code
COPY . .

# Install npm dependencies
RUN npm install

# Precompile assets
ENV RAILS_ENV=production
ENV SECRET_KEY_BASE=dummy_key_for_build

RUN bundle exec rails assets:precompile

# Stage 3: Production runtime
FROM ruby:3.3.5-alpine AS production

LABEL maintainer="Sergey Pasyakin <contact@pasyakinsystem.com>"

# Install runtime dependencies
RUN apk add --no-cache \
    postgresql-client \
    nodejs \
    tzdata \
    imagemagick \
    libwebp \
    vips

# Create non-root user for security
RUN addgroup -g 1000 -S appgroup && \
    adduser -u 1000 -S appuser -G appgroup

# Set working directory
WORKDIR /app

# Copy gems from dependencies stage
COPY --from=dependencies /usr/local/bundle /usr/local/bundle

# Copy application code and precompiled assets from build stage
COPY --from=build /app .

# Change ownership to non-root user
RUN chown -R appuser:appgroup /app

# Switch to non-root user
USER appuser

# Expose port
EXPOSE 3000

# Set environment variables
ENV RAILS_ENV=production \
    RAILS_SERVE_STATIC_FILES=true \
    RAILS_LOG_TO_STDOUT=true \
    RAILS_MAX_THREADS=5

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD wget --no-verbose --tries=1 --spider http://localhost:3000/up || exit 1

# Start Puma server
CMD ["bin/rails", "server", "-b", "0.0.0.0", "-p", "3000"]

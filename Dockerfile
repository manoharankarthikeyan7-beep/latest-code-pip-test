# --- STAGE 1: Build Frontend ---
FROM node:20-alpine AS frontend-builder
WORKDIR /app/frontend
COPY frontend/package*.json ./
# Use clean install for production reliability
RUN npm ci --ignore-scripts
COPY frontend/ ./
RUN npm run build

# --- STAGE 2: Build Backend ---
FROM node:20-alpine AS backend-builder
WORKDIR /app/backend
COPY backend/package*.json ./
RUN npm ci --omit=dev --ignore-scripts
COPY backend/ ./

# --- STAGE 3: Final Production Image ---
FROM node:20-alpine
WORKDIR /app

# SECURITY: Create a non-root user for the pod
RUN addgroup -S appgroup && adduser -S appuser -G appgroup

# Copy the backend files from the builder
COPY --from=backend-builder --chown=appuser:appgroup /app/backend ./backend

# Copy the frontend build artifacts into the backend's 'public' folder
# This matches: app.use(express.static(path.join(__dirname, 'public'))) in index.js
COPY --from=frontend-builder --chown=appuser:appgroup /app/frontend/build ./backend/public

# SECURITY: Set permissions and switch to non-root user
# Note: We no longer copy key.pem/cert.pem as Ingress handles HTTPS
RUN chown -R appuser:appgroup /app/backend
USER appuser

# Standard corporate port for internal traffic
EXPOSE 8080
WORKDIR /app/backend

# Ensure environment variables are passed at runtime by K8s
CMD ["node", "index.js"]
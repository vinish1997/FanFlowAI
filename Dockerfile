# Stage 1: Build the React frontend
FROM node:22-alpine AS frontend-builder
WORKDIR /app/frontend
COPY frontend/package*.json ./
RUN npm install
COPY frontend/ ./
RUN npm run build

# Stage 2: Build the Spring Boot backend
FROM maven:3.9-eclipse-temurin-21 AS backend-builder
WORKDIR /app
COPY backend/pom.xml ./backend/
# Download dependencies for cache optimization
RUN mvn -f backend/pom.xml dependency:go-offline -B

COPY backend/src ./backend/src
# Copy built React assets directly into Spring Boot static resources directory
COPY --from=frontend-builder /app/frontend/dist /app/backend/src/main/resources/static/

# Build Spring Boot JAR
RUN mvn -f backend/pom.xml clean package -DskipTests -B

# Stage 3: Minimal runtime execution
FROM eclipse-temurin:21-jre-alpine
WORKDIR /app
COPY --from=backend-builder /app/backend/target/*.jar app.jar
EXPOSE 8080
ENV PORT=8080
ENTRYPOINT ["java", "-jar", "app.jar"]

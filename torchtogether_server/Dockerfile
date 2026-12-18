# Build from the project root with:
# docker build -f torchtogether_server/Dockerfile .

# Build stage
FROM dart:3.14.3 AS build

# Create a minimal workspace that preserves locked server dependency versions.
WORKDIR /app
COPY pubspec.yaml pubspec.lock ./
COPY torchtogether_client/pubspec.yaml torchtogether_client/
COPY torchtogether_server/pubspec.yaml torchtogether_server/
RUN dart pub get --enforce-lockfile
COPY torchtogether_server/lib torchtogether_server/lib
COPY torchtogether_server/bin torchtogether_server/bin
COPY torchtogether_server/config/production.yaml torchtogether_server/config/staging.yaml torchtogether_server/config/generator.yaml torchtogether_server/config/
COPY torchtogether_server/web torchtogether_server/web
COPY torchtogether_server/migrations torchtogether_server/migrations
# Compile the server executable.
WORKDIR /app/torchtogether_server
RUN dart build cli --target bin/main.dart --output build

# Add a fallback for the copy of possibly missing directories.
RUN mkdir -p config web migrations

# Final stage
FROM alpine:3.22
WORKDIR /app

# Environment variables
ENV runmode=production
ENV serverid=default
ENV logging=normal
ENV role=monolith

# Copy runtime dependencies
COPY --from=build /runtime/ /

# Copy compiled server executable and native libraries
COPY --from=build /app/torchtogether_server/build/bundle/ ./

# Copy configuration files and resources
COPY --from=build /app/torchtogether_server/config/ config/
COPY --from=build /app/torchtogether_server/web/ web/
COPY --from=build /app/torchtogether_server/migrations/ migrations/

# This file is required to enable the endpoint log filter in Insights.
COPY --from=build /app/torchtogether_server/lib/src/generated/protocol.yaml lib/src/generated/protocol.yaml

# Expose ports
EXPOSE 8080
EXPOSE 8082

USER 65532:65532

# Define the entrypoint command
ENTRYPOINT ["sh", "-c", "exec ./bin/main --mode=\"$runmode\" --server-id=\"$serverid\" --logging=\"$logging\" --role=\"$role\""]

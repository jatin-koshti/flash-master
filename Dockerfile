# Stage 1: Build the Flutter web application
FROM ubuntu:22.04 AS build-env

# Install necessary dependencies
RUN apt-get update && apt-get install -y curl git unzip xz-utils zip libglu1-mesa

# Clone the Flutter SDK
RUN git clone https://github.com/flutter/flutter.git /usr/local/flutter
ENV PATH="/usr/local/flutter/bin:/usr/local/flutter/bin/cache/dart-sdk/bin:${PATH}"

# Switch to the stable channel and upgrade
RUN flutter channel stable
RUN flutter upgrade
RUN flutter config --enable-web

# Set the working directory and copy the project files
WORKDIR /app
COPY . .

# Fetch dependencies and build the web version
RUN flutter pub get
RUN flutter build web

# Stage 2: Serve the web application using Nginx
FROM nginx:alpine
COPY --from=build-env /app/build/web /usr/share/nginx/html

# Expose port 80
EXPOSE 80

# Start Nginx
CMD ["nginx", "-g", "daemon off;"]

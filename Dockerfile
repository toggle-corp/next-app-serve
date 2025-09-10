FROM node:18-bookworm

# Install git
RUN apk add --no-cache git bash curl unzip

# Set working directory
WORKDIR /app

# Copy run script
COPY run.sh /run.sh
RUN chmod +x /run.sh

CMD ["/run.sh"]

FROM mcr.microsoft.com/dotnet/sdk:10.0 AS builder
WORKDIR /app

# Copy solution and project files first (for better layer caching)
COPY *.slnx .
COPY PlaywrightDotnet.BrowserInstaller/PlaywrightDotnet.BrowserInstaller.csproj PlaywrightDotnet.BrowserInstaller/
COPY PlaywrightDotnet/PlaywrightDotnet.csproj PlaywrightDotnet/

# Restore dependencies
RUN dotnet restore

# Copy the rest of the source code
COPY PlaywrightDotnet.BrowserInstaller/ PlaywrightDotnet.BrowserInstaller/
COPY PlaywrightDotnet/ PlaywrightDotnet/

# Build the entire solution
RUN dotnet build -c Release

FROM mcr.microsoft.com/dotnet/runtime:10.0 AS runner
ENV DISPLAY=:99

RUN apt update && \
    apt install -y xvfb && \
    groupadd -r pwuser && \
    useradd -r -g pwuser -m pwuser

WORKDIR /app

# Copy both built projects from the builder stage
COPY --from=builder /app/PlaywrightDotnet.BrowserInstaller/bin/Release/net10.0 .
COPY --from=builder /app/PlaywrightDotnet/bin/Release/net10.0 .

RUN mkdir -p user_data videos /tmp/.X11-unix && \
    chown -R pwuser:pwuser /app /tmp/.X11-unix && \
    chmod -R 755 /app && \
    chmod 1777 /tmp/.X11-unix

# Install Playwright browsers as root (needed for system dependencies)
RUN dotnet PlaywrightDotnet.BrowserInstaller.dll

# Copy installed browsers from root's cache to non-root user's cache
RUN mkdir -p /home/pwuser/.cache/ms-playwright && \
    if [ -d /root/.cache/ms-playwright ]; then \
        cp -r /root/.cache/ms-playwright/* /home/pwuser/.cache/ms-playwright/ || true; \
    fi && \
    chown -R pwuser:pwuser /home/pwuser/.cache

# Create startup script that starts Xvfb and runs the application
RUN echo '#!/bin/bash\n\
set -e\n\
# Start Xvfb (can run as non-root)\n\
Xvfb :99 -screen 0 1920x1080x24 -ac +extension GLX +render -noreset &\n\
sleep 1\n\
# Run the application\n\
exec dotnet PlaywrightDotnet.dll' > start.sh && \
    chmod +x start.sh && \
    chown pwuser:pwuser start.sh

# Switch to non-root user before running
USER pwuser

CMD ["./start.sh"]

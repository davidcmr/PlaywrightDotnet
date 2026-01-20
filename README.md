# PlaywrightDotnet

An example repository demonstrating how to build and use Playwright with .NET and Docker, including proper Chromium sandboxing configuration.

## Features

- **Playwright with .NET**: Uses Microsoft.Playwright for browser automation
- **Docker Support**: Multi-stage Docker build with optimized layers
- **Chromium Sandboxing**: Configured to run with sandboxing enabled (non-root user)
- **Xvfb Integration**: Virtual framebuffer for headless browser display
- **Video Recording**: Configured to record browser sessions

## Prerequisites

- .NET 10.0 SDK
- Docker (for containerized builds)

## Local Development

### Build and Run

```bash
# Build the project
make build

# Run locally
make run
```

Or use dotnet directly:

```bash
dotnet build
dotnet run --project PlaywrightDotnet/PlaywrightDotnet.csproj
```

## Docker Usage

### Build the Docker Image

```bash
docker build -t pwdotnet .
```

### Run the Container

```bash
docker run pwdotnet
```

## Project Structure

- `PlaywrightDotnet/` - Main application project
  - `Program.cs` - Example Playwright automation code
- `PlaywrightDotnet.BrowserInstaller/` - Helper project to install Playwright browsers during Docker build
- `Dockerfile` - Multi-stage Docker build configuration

## Key Configuration Details

### Chromium Sandboxing

The Dockerfile is configured to support Chromium sandboxing by:

1. Creating a non-root user (`pwuser`)
2. Installing browsers as root (for system dependencies)
3. Copying browsers to the non-root user's cache directory
4. Running the application as the non-root user

This allows Chromium to run with sandboxing enabled (`ChromiumSandbox = true`), providing better security.

### Xvfb Setup

The container uses Xvfb (X Virtual Framebuffer) to provide a virtual display for the browser, allowing it to run in headless environments while still supporting visual rendering.

## Customization

Edit `PlaywrightDotnet/Program.cs` to customize the browser automation behavior. The example currently:

- Launches Chrome browser
- Navigates to a webpage
- Prints the page title to the console

## License

This is an example repository for demonstration purposes.
run: build
	@dotnet run --project PlaywrightDotnet/PlaywrightDotnet.csproj

build:
	@dotnet build

release: build
	@dotnet publish -c Release -r linux-x64 -o release

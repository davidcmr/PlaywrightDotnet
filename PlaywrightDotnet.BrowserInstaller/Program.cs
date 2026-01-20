var exitCode = Microsoft.Playwright.Program.Main(new[] { "install", "--with-deps", "chrome" });
if (exitCode != 0)
{
    throw new Exception($"Playwright exited with code {exitCode}");
}

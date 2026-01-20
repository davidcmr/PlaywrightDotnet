using Microsoft.Playwright;

using var pw = await Playwright.CreateAsync();
var browserOptions = new BrowserTypeLaunchPersistentContextOptions
{
    Headless = false,
    Channel = "chrome",
    IgnoreDefaultArgs = ["--enable-automation", "--mute-audio"],
    Args = ["--disable-dev-shm-usage"],
    RecordVideoDir = "videos",
    ChromiumSandbox = true,
    AcceptDownloads = false,
    SlowMo = 200
};
await using var browser = await pw.Chromium.LaunchPersistentContextAsync("user_data", browserOptions);
var tasks = new List<Task>();
foreach (var page in browser.Pages)
{
    tasks.Add(page.GotoAsync($"https://www.example.com").ContinueWith(async _ =>
    {
        var title = await page.TitleAsync();
        Console.WriteLine($"Page title: {title}");
    }));
}
await Task.WhenAll(tasks);

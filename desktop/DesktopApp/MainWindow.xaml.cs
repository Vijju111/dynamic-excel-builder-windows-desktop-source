using Microsoft.Web.WebView2.Core;
using System.Diagnostics;
using System.IO;
using System.Net.Http;
using System.Windows;

namespace DynamicExcelBuilder.Desktop;

public partial class MainWindow : Window
{
    private const int BackendPort = 8765;
    private const string BackendUrl = "http://127.0.0.1:8765";
    private Process? _backendProcess;
    private readonly HttpClient _http = new() { Timeout = TimeSpan.FromSeconds(2) };

    public MainWindow()
    {
        InitializeComponent();
        Loaded += async (_, _) => await StartApplicationAsync();
        Closing += (_, _) => StopBackend();
    }

    private async Task StartApplicationAsync()
    {
        try
        {
            Status("Checking local backend...");
            if (!await IsBackendHealthyAsync())
            {
                StartBackend();
                Status("Backend started. Waiting for readiness...");
                await WaitForBackendAsync();
            }

            Status("Loading desktop user interface...");
            await InitializeWebViewAsync();

            LoadingPanel.Visibility = Visibility.Collapsed;
            WebView.Visibility = Visibility.Visible;
        }
        catch (Exception ex)
        {
            Status("Startup failed: " + ex.Message);
            MessageBox.Show(
                "Dynamic Excel Builder could not start.\n\n" + ex,
                "Startup Error",
                MessageBoxButton.OK,
                MessageBoxImage.Error
            );
        }
    }

    private void StartBackend()
    {
        string baseDir = AppContext.BaseDirectory;
        string backendExe = Path.Combine(baseDir, "app", "backend", "dynamic-excel-backend.exe");

        if (!File.Exists(backendExe))
        {
            throw new FileNotFoundException("Backend executable not found", backendExe);
        }

        var psi = new ProcessStartInfo
        {
            FileName = backendExe,
            WorkingDirectory = Path.GetDirectoryName(backendExe)!,
            UseShellExecute = false,
            CreateNoWindow = true,
            RedirectStandardOutput = true,
            RedirectStandardError = true,
        };
        psi.Environment["PORT"] = BackendPort.ToString();
        psi.Environment["PYTHONUTF8"] = "1";

        _backendProcess = Process.Start(psi);
        if (_backendProcess == null)
        {
            throw new InvalidOperationException("Could not start backend process.");
        }
    }

    private async Task InitializeWebViewAsync()
    {
        string userData = Path.Combine(
            Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),
            "DynamicExcelBuilder",
            "WebView2"
        );
        Directory.CreateDirectory(userData);

        var environment = await CoreWebView2Environment.CreateAsync(userDataFolder: userData);
        await WebView.EnsureCoreWebView2Async(environment);

        string frontendPath = Path.Combine(AppContext.BaseDirectory, "app", "frontend");
        if (!Directory.Exists(frontendPath))
        {
            throw new DirectoryNotFoundException("Frontend files not found: " + frontendPath);
        }

        WebView.CoreWebView2.SetVirtualHostNameToFolderMapping(
            "dynamic-excel-builder.local",
            frontendPath,
            CoreWebView2HostResourceAccessKind.Allow
        );

        WebView.CoreWebView2.Settings.AreDevToolsEnabled = false;
        WebView.CoreWebView2.Settings.IsStatusBarEnabled = false;
        WebView.CoreWebView2.Settings.AreDefaultContextMenusEnabled = true;
        WebView.CoreWebView2.Navigate("https://dynamic-excel-builder.local/index.html");
    }

    private async Task WaitForBackendAsync()
    {
        Exception? lastError = null;
        for (int i = 0; i < 60; i++)
        {
            if (_backendProcess?.HasExited == true)
            {
                throw new InvalidOperationException("Backend process exited during startup.");
            }

            try
            {
                if (await IsBackendHealthyAsync()) return;
            }
            catch (Exception ex)
            {
                lastError = ex;
            }

            await Task.Delay(500);
        }

        throw new TimeoutException("Backend did not become ready. " + lastError?.Message);
    }

    private async Task<bool> IsBackendHealthyAsync()
    {
        try
        {
            var response = await _http.GetAsync(BackendUrl + "/health");
            return response.IsSuccessStatusCode;
        }
        catch
        {
            return false;
        }
    }

    private void StopBackend()
    {
        try
        {
            if (_backendProcess != null && !_backendProcess.HasExited)
            {
                _backendProcess.Kill(entireProcessTree: true);
                _backendProcess.Dispose();
            }
        }
        catch
        {
            // Ignore shutdown errors.
        }
    }

    private void Status(string text)
    {
        Dispatcher.Invoke(() => StatusText.Text = text);
    }
}

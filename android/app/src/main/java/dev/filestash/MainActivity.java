package dev.filestash;

import android.app.Activity;
import android.os.Bundle;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import java.io.File;
import java.io.FileOutputStream;
import java.io.InputStream;
import java.io.OutputStream;

public class MainActivity extends Activity {
    private WebView webView;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        webView = new WebView(this);
        WebSettings s = webView.getSettings();
        s.setJavaScriptEnabled(true);
        s.setDomStorageEnabled(true);
        webView.setWebViewClient(new WebViewClient());
        setContentView(webView);

        // Extract native executable and run it
        try {
            // exec directly from nativeLibraryDir (Android 10+ allows exec only there)
            File soFile = new File(getApplicationInfo().nativeLibraryDir, "libfilestash-server.so");
            if (!soFile.exists()) {
                throw new RuntimeException("missing .so: " + soFile.getAbsolutePath());
            }
            soFile.setExecutable(true);
            Process p = Runtime.getRuntime().exec(soFile.getAbsolutePath());
            new Thread(() -> {
                try {
                    Thread.sleep(2000);
                } catch (Exception ignored) {}
                runOnUiThread(() -> webView.loadUrl("http://127.0.0.1:8334/admin"));
            }).start();
        } catch (Exception e) {
            webView.loadData("<h1>Failed to start server</h1><pre>" + e.toString() + "</pre>", "text/html", "utf-8");
        }
    }
}

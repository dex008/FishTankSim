package com.dex008.fishtanksim;

import android.annotation.SuppressLint;
import android.app.Activity;
import android.content.Intent;
import android.graphics.Color;
import android.graphics.drawable.ColorDrawable;
import android.net.Uri;
import android.os.Bundle;
import android.view.WindowManager;
import android.webkit.JavascriptInterface;
import android.webkit.WebResourceRequest;
import android.webkit.WebResourceResponse;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;

import androidx.core.view.WindowCompat;
import androidx.core.view.WindowInsetsCompat;
import androidx.core.view.WindowInsetsControllerCompat;
import androidx.webkit.WebViewAssetLoader;

import org.json.JSONObject;

import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.nio.charset.StandardCharsets;

/**
 * Full-screen WebView shell for TankSim.
 * All web files (index.html, src/, vendor/ Three.js, skins, galleries) live in
 * app/src/main/assets/www and are served through WebViewAssetLoader on a local
 * https origin, which lets ES modules, import maps, canvas and texture fetches
 * work without a web server or internet connection.
 */
public class MainActivity extends Activity {
    private static final String START_URL = "https://appassets.androidplatform.net/assets/www/index.html?models=0";
    private static final int REQ_EXPORT_BACKUP = 4101;
    private static final int REQ_IMPORT_BACKUP = 4102;
    private static final int MAX_BACKUP_BYTES = 5 * 1024 * 1024;
    private static final String EXPORT_CACHE_FILE = "tanksim-export.json";
    private WebView webView;
    private WebViewAssetLoader assetLoader;
    private String pendingBackupResult = null;

    /** Bridges the web UI's Backup/Restore buttons to Android's Storage Access Framework. */
    private class BackupBridge {
        @JavascriptInterface
        public void exportBackup(final String filename, final String payload) {
            final String safeName = (filename == null || filename.trim().isEmpty())
                    ? "fishtanksim-backup.json" : filename;
            final String text = payload == null ? "" : payload;
            runOnUiThread(() -> {
                try {
                    File tmp = new File(getCacheDir(), EXPORT_CACHE_FILE);
                    try (FileOutputStream out = new FileOutputStream(tmp)) {
                        out.write(text.getBytes(StandardCharsets.UTF_8));
                    }
                    Intent intent = new Intent(Intent.ACTION_CREATE_DOCUMENT);
                    intent.addCategory(Intent.CATEGORY_OPENABLE);
                    intent.setType("application/json");
                    intent.putExtra(Intent.EXTRA_TITLE, safeName);
                    startActivityForResult(intent, REQ_EXPORT_BACKUP);
                } catch (Exception e) {
                    notifyBackup("export", "error", e.getMessage());
                }
            });
        }

        @JavascriptInterface
        public void importBackup() {
            runOnUiThread(() -> {
                try {
                    Intent intent = new Intent(Intent.ACTION_OPEN_DOCUMENT);
                    intent.addCategory(Intent.CATEGORY_OPENABLE);
                    intent.setType("*/*");
                    startActivityForResult(intent, REQ_IMPORT_BACKUP);
                } catch (Exception e) {
                    notifyBackup("import", "error", e.getMessage());
                }
            });
        }

        /** JS acknowledges a delivered result so it won't be replayed on the next page load. */
        @JavascriptInterface
        public void ackBackupResult() {
            pendingBackupResult = null;
        }

        /** Returns a queued result as JSON (action/status/payload), or null. */
        @JavascriptInterface
        public String pullPendingBackupResult() {
            return pendingBackupResult;
        }
    }

    @SuppressLint("SetJavaScriptEnabled")
    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        getWindow().addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
        getWindow().setBackgroundDrawable(new ColorDrawable(Color.BLACK));
        hideSystemBars();

        assetLoader = new WebViewAssetLoader.Builder()
                .addPathHandler("/assets/", new WebViewAssetLoader.AssetsPathHandler(this))
                .build();

        webView = new WebView(this);
        webView.setBackgroundColor(Color.BLACK);
        WebSettings s = webView.getSettings();
        s.setJavaScriptEnabled(true);
        s.setDomStorageEnabled(true);
        s.setMediaPlaybackRequiresUserGesture(false);
        s.setAllowFileAccess(false);
        s.setAllowContentAccess(false);
        s.setUseWideViewPort(true);
        s.setLoadWithOverviewMode(true);
        s.setSupportZoom(false);
        s.setBuiltInZoomControls(false);
        s.setTextZoom(100);
        s.setMixedContentMode(WebSettings.MIXED_CONTENT_NEVER_ALLOW);
        webView.addJavascriptInterface(new BackupBridge(), "TankBackup");

        webView.setWebViewClient(new WebViewClient() {
            @Override
            public WebResourceResponse shouldInterceptRequest(WebView view, WebResourceRequest request) {
                WebResourceResponse res = assetLoader.shouldInterceptRequest(request.getUrl());
                return res != null ? res : super.shouldInterceptRequest(view, request);
            }

            @Override
            public void onPageFinished(WebView view, String url) {
                super.onPageFinished(view, url);
                // The galleries are linked with target="_blank" in the web build.
                // In the embedded WebView, open them in the same view instead.
                view.evaluateJavascript(
                        "document.querySelectorAll('a[target=_blank]').forEach(function(a){a.removeAttribute('target');})",
                        null);
            }
        });

        setContentView(webView);
        webView.loadUrl(START_URL);
    }

    private void hideSystemBars() {
        WindowCompat.setDecorFitsSystemWindows(getWindow(), false);
        WindowInsetsControllerCompat controller =
                WindowCompat.getInsetsController(getWindow(), getWindow().getDecorView());
        controller.hide(WindowInsetsCompat.Type.systemBars());
        controller.setSystemBarsBehavior(
                WindowInsetsControllerCompat.BEHAVIOR_SHOW_TRANSIENT_BARS_BY_SWIPE);
    }

    @Override
    public void onWindowFocusChanged(boolean hasFocus) {
        super.onWindowFocusChanged(hasFocus);
        if (hasFocus) hideSystemBars();
    }

    @Override
    protected void onPause() {
        super.onPause();
        if (webView != null) webView.onPause();
    }

    @Override
    protected void onResume() {
        super.onResume();
        if (webView != null) webView.onResume();
    }

    @SuppressWarnings("deprecation")
    @Override
    public void onBackPressed() {
        if (webView != null && webView.canGoBack()) {
            webView.goBack();
        } else {
            super.onBackPressed();
        }
    }

    private static byte[] readAllBytes(InputStream in) throws IOException {
        ByteArrayOutputStream out = new ByteArrayOutputStream();
        byte[] buf = new byte[8192];
        int n;
        while ((n = in.read(buf)) > 0) out.write(buf, 0, n);
        return out.toByteArray();
    }

    private void notifyBackup(String action, String status, String payload) {
        if (webView == null) return;
        String p = payload == null ? "" : payload;
        // Line/paragraph separators are legal inside JSON strings but not in JS string literals.
        p = p.replace("\u2028", "\\u2028").replace("\u2029", "\\u2029");
        // Keep a copy until the page acknowledges it; the WebView may be recreated
        // while the system picker is in front, in which case an immediate
        // evaluateJavascript call can land on a page that has no handlers yet.
        try {
            JSONObject env = new JSONObject();
            env.put("action", action);
            env.put("status", status);
            env.put("payload", p);
            pendingBackupResult = env.toString();
        } catch (Exception ignored) { pendingBackupResult = null; }
        final String js = "window.__tankBackupResult && window.__tankBackupResult("
                + JSONObject.quote(action) + "," + JSONObject.quote(status) + "," + JSONObject.quote(p) + ");";
        runOnUiThread(() -> {
            if (webView != null) webView.evaluateJavascript(js, null);
        });
    }

    @Override
    protected void onActivityResult(int requestCode, int resultCode, Intent data) {
        super.onActivityResult(requestCode, resultCode, data);
        if (requestCode == REQ_EXPORT_BACKUP) {
            if (resultCode != RESULT_OK || data == null || data.getData() == null) {
                notifyBackup("export", "cancel", "");
                return;
            }
            try {
                File tmp = new File(getCacheDir(), EXPORT_CACHE_FILE);
                byte[] bytes;
                try (FileInputStream in = new FileInputStream(tmp)) {
                    bytes = readAllBytes(in);
                }
                try (OutputStream out = getContentResolver().openOutputStream(data.getData(), "wt")) {
                    if (out == null) throw new IOException("Cannot open the selected file for writing");
                    out.write(bytes);
                }
                //noinspection ResultOfMethodCallIgnored
                tmp.delete();
                notifyBackup("export", "ok", "");
            } catch (Exception e) {
                notifyBackup("export", "error", e.getMessage());
            }
        } else if (requestCode == REQ_IMPORT_BACKUP) {
            if (resultCode != RESULT_OK || data == null || data.getData() == null) {
                notifyBackup("import", "cancel", "");
                return;
            }
            try (InputStream in = getContentResolver().openInputStream(data.getData())) {
                if (in == null) throw new IOException("Cannot open the selected file");
                ByteArrayOutputStream out = new ByteArrayOutputStream();
                byte[] buf = new byte[8192];
                int n, total = 0;
                while ((n = in.read(buf)) > 0) {
                    total += n;
                    if (total > MAX_BACKUP_BYTES) throw new IOException("Backup file is too large (max 5 MB)");
                    out.write(buf, 0, n);
                }
                Uri uri = data.getData();
                if (uri == null) throw new IOException("No file selected");
                notifyBackup("import", "ok", new String(out.toByteArray(), StandardCharsets.UTF_8));
            } catch (Exception e) {
                notifyBackup("import", "error", e.getMessage());
            }
        }
    }

    @Override
    protected void onDestroy() {
        if (webView != null) {
            webView.loadUrl("about:blank");
            webView.stopLoading();
            webView.destroy();
            webView = null;
        }
        super.onDestroy();
    }
}

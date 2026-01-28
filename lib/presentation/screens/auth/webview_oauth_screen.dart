import 'dart:async';
import 'package:app/core/services/deep_link_service.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Screen that shows a WebView for OAuth authentication
class WebViewOAuthScreen extends StatefulWidget {
  /// The OAuth URL to open (e.g., backend's /auth/google/redirect)
  final String oauthUrl;

  /// Callback when OAuth succeeds with token
  final void Function(String token) onSuccess;

  /// Callback when OAuth fails
  final void Function(String error) onError;

  /// Callback when user cancels
  final VoidCallback onCancel;

  const WebViewOAuthScreen({
    super.key,
    required this.oauthUrl,
    required this.onSuccess,
    required this.onError,
    required this.onCancel,
  });

  @override
  State<WebViewOAuthScreen> createState() => _WebViewOAuthScreenState();
}

class _WebViewOAuthScreenState extends State<WebViewOAuthScreen> {
  late final WebViewController _controller;
  bool _isLoading = true;
  String? _errorMessage;
  StreamSubscription<OAuthCallbackResult>? _oauthSubscription;

  @override
  void initState() {
    super.initState();
    _initWebView();
    _listenForOAuthCallback();
  }

  void _initWebView() {
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (url) {
            setState(() {
              _isLoading = true;
              _errorMessage = null;
            });
          },
          onPageFinished: (url) {
            setState(() {
              _isLoading = false;
            });
          },
          onWebResourceError: (error) {
            setState(() {
              _isLoading = false;
              _errorMessage = 'فشل تحميل الصفحة: ${error.description}';
            });
          },
          onNavigationRequest: (request) {
            final uri = Uri.parse(request.url);

            // Intercept deep link redirects
            if (uri.scheme == 'suniorfit') {
              // Trigger the deep link handler manually
              DeepLinkService().triggerOAuthCallback(uri);
              return NavigationDecision.prevent;
            }

            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.oauthUrl));
  }

  void _listenForOAuthCallback() {
    _oauthSubscription = DeepLinkService().oauthCallbackStream.listen((result) {
      if (!mounted) return;

      if (result.isSuccess) {
        widget.onSuccess(result.token!);
      } else {
        widget.onError(result.message ?? result.error ?? 'فشل تسجيل الدخول');
      }
    });
  }

  @override
  void dispose() {
    _oauthSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تسجيل الدخول'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: widget.onCancel,
        ),
      ),
      body: Stack(
        children: [
          // WebView
          if (_errorMessage == null)
            WebViewWidget(controller: _controller)
          else
            _buildErrorWidget(),

          // Loading indicator
          if (_isLoading)
            Container(
              color: Colors.black26,
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.redAccent),
            const SizedBox(height: 16),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _errorMessage = null;
                  _isLoading = true;
                });
                _controller.loadRequest(Uri.parse(widget.oauthUrl));
              },
              child: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      ),
    );
  }
}

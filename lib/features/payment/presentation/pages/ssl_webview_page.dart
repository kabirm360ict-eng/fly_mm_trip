import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'dart:developer' as dev;
import '../../../../app/routes/app_routes.dart';

class SslWebviewPage extends StatefulWidget {
  final String url;

  const SslWebviewPage({super.key, required this.url});

  @override
  State<SslWebviewPage> createState() => _SslWebviewPageState();
}

class _SslWebviewPageState extends State<SslWebviewPage> {
  late final WebViewController _controller;
  final ValueNotifier<bool> _isLoading = ValueNotifier<bool>(true);
  final ValueNotifier<double> _progress = ValueNotifier<double>(0.0);
  bool _redirected = false;

  @override
  void dispose() {
    _isLoading.dispose();
    _progress.dispose();
    super.dispose();
  }

  bool _isSuccessUrl(String path) {
    return path.contains('/payment/b2c/ssl/success');
  }

  bool _isCancelUrl(String path) {
    return path.contains('/payment/b2c/ssl/canceled') || path.contains('/payment/b2c/ssl/cancel');
  }

  bool _isFailUrl(String path) {
    return path.contains('/payment/b2c/ssl/failed');
  }

  void _checkRedirection(String url) {
    if (_redirected) return;

    try {
      final uri = Uri.parse(url);
      final path = uri.path.toLowerCase();

      if (_isCancelUrl(path)) {
        _redirected = true;
        Navigator.of(context).pushReplacementNamed(AppRoutes.paymentCancelPage);
      } else if (_isFailUrl(path)) {
        _redirected = true;
        Navigator.of(context).pushReplacementNamed(AppRoutes.paymentFailedPage);
      } else if (_isSuccessUrl(path)) {
        _redirected = true;
        if (mounted) {
          _isLoading.value = true;
        }
        Future.delayed(const Duration(seconds: 10), () {
          if (!mounted) return;
          Navigator.of(context).pushReplacementNamed(AppRoutes.paymentSuccessPage);
        });
      }
    } catch (e) {
      dev.log('Error parsing URL: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..setNavigationDelegate(
        NavigationDelegate(
          onUrlChange: (UrlChange change) {
            if (change.url != null) {
              dev.log('URL changed: ${change.url}');
              _checkRedirection(change.url!);
            }
          },
          onProgress: (int progress) {
            if (mounted) {
              _progress.value = progress / 100.0;
            }
          },
          onPageStarted: (String url) {
            dev.log('Page started loading: $url');
            _checkRedirection(url);
            if (mounted && !_redirected) {
              _isLoading.value = true;
            }
          },
          onPageFinished: (String url) {
            dev.log('Page finished loading: $url');
            if (mounted && !_redirected) {
              _isLoading.value = false;
            }
            _checkRedirection(url);
          },
          onWebResourceError: (WebResourceError error) {
            dev.log('Web resource error: ${error.description}');
          },
          onNavigationRequest: (NavigationRequest request) {
            dev.log('Navigation request: ${request.url}');
            _checkRedirection(request.url);
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Secure Payment', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18)),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4.0),
          child: ValueListenableBuilder<bool>(
            valueListenable: _isLoading,
            builder: (context, isLoading, _) {
              if (!isLoading) {
                return const SizedBox(height: 4.0);
              }
              return ValueListenableBuilder<double>(
                valueListenable: _progress,
                builder: (context, progress, _) {
                  return LinearProgressIndicator(
                    value: progress > 0 ? progress : null,
                    backgroundColor: cs.primary.withValues(alpha: 0.1),
                    valueColor: AlwaysStoppedAnimation<Color>(cs.primary),
                  );
                },
              );
            },
          ),
        ),
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          ValueListenableBuilder<bool>(
            valueListenable: _isLoading,
            builder: (context, isLoading, _) {
              if (!isLoading) return const SizedBox.shrink();
              return Container(
                color: Colors.white,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(color: cs.primary),
                      const SizedBox(height: 24),
                      Text(
                        'Connecting to Secure Gateway...',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.grey.shade800),
                      ),
                      const SizedBox(height: 8),
                      Text('Please do not close this page.', style: TextStyle(fontSize: 13, color: Colors.grey.shade500)),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

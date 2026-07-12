import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/dark_scaffold.dart';
import 'package:warsha_app/core/widgets/loading_indicator.dart';

/// Result of a checkout/setup WebView flow, returned to the caller via
/// `context.pop`/`context.push<PaymentWebViewResult>`.
enum PaymentWebViewResult { success, cancelled }

/// Arguments for [PaymentWebViewScreen], passed as the route `extra`.
class PaymentWebViewArgs {
  final String url;
  final String successUrlPrefix;
  final String cancelUrlPrefix;

  const PaymentWebViewArgs({
    required this.url,
    required this.successUrlPrefix,
    required this.cancelUrlPrefix,
  });
}

/// Generic hosted-checkout WebView, shared by the subscribe-checkout flow and
/// the add-payment-method setup flow — both just need to load a gateway URL
/// and detect when it redirects to a known success/cancel URL.
class PaymentWebViewScreen extends StatefulWidget {
  final PaymentWebViewArgs args;

  const PaymentWebViewScreen({super.key, required this.args});

  @override
  State<PaymentWebViewScreen> createState() => _PaymentWebViewScreenState();
}

class _PaymentWebViewScreenState extends State<PaymentWebViewScreen> {
  late final WebViewController _controller;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(AppColors.darkBg)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) => setState(() => _loading = true),
          onPageFinished: (_) => setState(() => _loading = false),
          onNavigationRequest: _handleNavigationRequest,
        ),
      )
      ..loadRequest(Uri.parse(widget.args.url));
  }

  NavigationDecision _handleNavigationRequest(NavigationRequest request) {
    if (request.url.startsWith(widget.args.successUrlPrefix)) {
      Navigator.of(context).pop(PaymentWebViewResult.success);
      return NavigationDecision.prevent;
    }
    if (request.url.startsWith(widget.args.cancelUrlPrefix)) {
      Navigator.of(context).pop(PaymentWebViewResult.cancelled);
      return NavigationDecision.prevent;
    }
    return NavigationDecision.navigate;
  }

  @override
  Widget build(BuildContext context) {
    return DarkScaffold(
      title: 'Secure Checkout',
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_loading) const LoadingIndicator(),
        ],
      ),
    );
  }
}

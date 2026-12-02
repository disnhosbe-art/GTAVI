import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class LeonidaMapScreen extends StatefulWidget {
  const LeonidaMapScreen({super.key});

  @override
  State<LeonidaMapScreen> createState() => _LeonidaMapScreenState();
}

class _LeonidaMapScreenState extends State<LeonidaMapScreen> {
  late final WebViewController controller;

  @override
  void initState() {
    super.initState();

    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadRequest(
        Uri.parse('https://map.stateofleonida.net/'),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101014),
      body: SafeArea(
        child: WebViewWidget(controller: controller),
      ),
    );
  }
}
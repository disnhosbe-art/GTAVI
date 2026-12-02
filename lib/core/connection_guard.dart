import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

import 'l10n.dart';
import 'theme.dart';

/// true if the phone can really reach the internet.
Future<bool> hasInternet() async {
  try {
    final result = await Connectivity().checkConnectivity();
    if (result.contains(ConnectivityResult.none)) return false;
    final lookup = await InternetAddress.lookup('google.com')
        .timeout(const Duration(seconds: 4));
    return lookup.isNotEmpty && lookup.first.rawAddress.isNotEmpty;
  } catch (_) {
    return false;
  }
}

/// Shows a dialog until the internet is back. Returns when connected.
Future<void> requireInternet(BuildContext context) async {
  while (context.mounted && !await hasInternet()) {
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        final p = Pal.of(ctx);
        return PopScope(
          canPop: false,
          child: Dialog(
            backgroundColor: p.card,
            insetPadding: const EdgeInsets.symmetric(horizontal: 32),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: AppColors.gradient,
                    ),
                    child: const Icon(Icons.wifi_off_rounded,
                        color: Colors.white, size: 36),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    ctx.tr('No internet connection'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: p.text,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    ctx.tr('You need to be connected to the internet to use the app.'),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: p.textDim, height: 1.5),
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => Navigator.pop(ctx),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.pink,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      icon: const Icon(Icons.refresh_rounded),
                      label: Text(ctx.tr('Try again')),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  late final WebViewController controller;

  bool isLoading = true;
  bool hasError = false;

  static const String mapUrl =
      'https://vice-map.com/embed/map';

  @override
  void initState() {
    super.initState();

    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFF080B10))
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            if (mounted) {
              setState(() {
                isLoading = true;
                hasError = false;
              });
            }
          },
          onPageFinished: (_) async {
            await cleanMap();

            if (mounted) {
              setState(() => isLoading = false);
            }
          },
          onWebResourceError: (error) {
            if (error.isForMainFrame == true && mounted) {
              setState(() {
                hasError = true;
                isLoading = false;
              });
            }
          },
        ),
      )
      ..loadRequest(Uri.parse(mapUrl));
  }

  // Hide the top-left filter badge and native zoom buttons.

  Future<void> cleanMap() async {
    const js = r'''
  (function() {

    // 1) CSS: kay-khbbi l-zoom l-asli dyal l-site
    if (!document.getElementById('calicore-style')) {
      const style = document.createElement('style');
      style.id = 'calicore-style';
      style.textContent = `
        .leaflet-control-zoom,
        .leaflet-control-attribution,
        .mapboxgl-ctrl-group,
        .mapboxgl-ctrl-attrib {
          display: none !important;
        }
      `;
      document.head.appendChild(style);
    }

    function textOf(el) {
      return (el.innerText || '').replace(/\s+/g, ' ').trim().toLowerCase();
    }

    function hideSmall(el) {
      // kay-7ayyed l-element o l-parents dyalo ila sghar (l-badge kamel)
      let target = el;
      while (target.parentElement &&
             target.parentElement !== document.body) {
        const r = target.parentElement.getBoundingClientRect();
        if (r.width < 320 && r.height < 100) {
          target = target.parentElement;
        } else {
          break;
        }
      }
      target.style.setProperty('display', 'none', 'important');
    }

    function hideBadges() {
      const all = Array.from(document.querySelectorAll('body *'));

      // 2) Badge dyal Vice Map (tahta lisar)
      const badge = all
        .filter(el => {
          const t = textOf(el);
          const r = el.getBoundingClientRect();
          return (t.includes('open full map') ||
                  t.includes('vicemap') ||
                  t.includes('vice map')) &&
                 r.left < 260 &&
                 r.bottom > window.innerHeight - 120 &&
                 r.width < 320 && r.height < 100;
        })
        .sort((a, b) => {
          const ra = a.getBoundingClientRect();
          const rb = b.getBoundingClientRect();
          return ra.width * ra.height - rb.width * rb.height;
        });
      if (badge.length > 0) hideSmall(badge[0]);

      // links dyal vice-map.com f l-blasa dyal l-badge
      document.querySelectorAll('a[href*="vice-map.com"]').forEach(a => {
        const r = a.getBoundingClientRect();
        if (r.left < 260 && r.bottom > window.innerHeight - 120) {
          hideSmall(a);
        }
      });

      // 3) Filters badge (fo9 lisar)
      const filters = all
        .filter(el => {
          const t = textOf(el);
          const r = el.getBoundingClientRect();
          return t.includes('filters') && t.includes('places') &&
                 r.top >= 0 && r.top < 120 && r.left < 220 &&
                 r.width > 70 && r.width < 260 &&
                 r.height > 15 && r.height < 100;
        })
        .sort((a, b) => {
          const ra = a.getBoundingClientRect();
          const rb = b.getBoundingClientRect();
          return ra.width * ra.height - rb.width * rb.height;
        });
      if (filters.length > 0) {
        filters[0].style.setProperty('display', 'none', 'important');
      }
    }

    hideBadges();

    if (!window.calicoreObserver) {
      window.calicoreObserver = new MutationObserver(hideBadges);
      window.calicoreObserver.observe(document.body, {
        childList: true,
        subtree: true,
      });
    }
  })();
  ''';

    try {
      await controller.runJavaScript(js);
    } catch (e) {
      debugPrint('Map cleanup: $e');
    }
  }


  // Zoom In: click the real map zoom control.
  Future<void> zoomIn() async {
    await controller.runJavaScript(r'''
      (function() {
        const selectors = [
          '.leaflet-control-zoom-in',
          '.mapboxgl-ctrl-zoom-in',
          'button[aria-label="Zoom in"]',
          'button[title="Zoom in"]'
        ];

        for (const selector of selectors) {
          const button = document.querySelector(selector);
          if (button) {
            button.click();
            return;
          }
        }
      })();
    ''');
  }

  // Zoom Out: click the real map zoom control.
  Future<void> zoomOut() async {
    await controller.runJavaScript(r'''
      (function() {
        const selectors = [
          '.leaflet-control-zoom-out',
          '.mapboxgl-ctrl-zoom-out',
          'button[aria-label="Zoom out"]',
          'button[title="Zoom out"]'
        ];

        for (const selector of selectors) {
          const button = document.querySelector(selector);
          if (button) {
            button.click();
            return;
          }
        }
      })();
    ''');
  }

  // Reload map
  Future<void> reloadMap() async {
    if (mounted) {
      setState(() {
        isLoading = true;
        hasError = false;
      });
    }

    await controller.reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF080B10),
      body: Stack(
        children: [
          Positioned.fill(
            child: WebViewWidget(
              controller: controller,
            ),
          ),

          if (isLoading)
            const Center(
              child: CircularProgressIndicator(
                color: Color(0xFFFF3D81),
                strokeWidth: 3,
              ),
            ),

          // GTA Companion pink controls
          Positioned(
            right: 12,
            top: 65,
            child: Column(
              children: [
                _mapButton(Icons.add, zoomIn),
                const SizedBox(height: 10),
                _mapButton(Icons.remove, zoomOut),
                const SizedBox(height: 10),

              ],
            ),
          ),

          if (hasError)
            Positioned.fill(
              child: Container(
                color: const Color(0xFF080B10),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.wifi_off,
                        color: Color(0xFFFF3D81),
                        size: 45,
                      ),
                      const SizedBox(height: 15),
                      const Text(
                        'Unable to load map',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                        ),
                      ),
                      const SizedBox(height: 15),
                      ElevatedButton(
                        onPressed: reloadMap,
                        child: const Text('TRY AGAIN'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _mapButton(
      IconData icon,
      VoidCallback onTap,
      ) {
    return Material(
      color: const Color(0xFF171725),
      borderRadius: BorderRadius.circular(14),
      elevation: 8,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: SizedBox(
          width: 46,
          height: 46,
          child: Icon(
            icon,
            color: const Color(0xFFFF3D81),
            size: 25,
          ),
        ),
      ),
    );
  }
}

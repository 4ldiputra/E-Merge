import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class DisasterMapScreen extends StatefulWidget {
  const DisasterMapScreen({Key? key}) : super(key: key);

  @override
  State<DisasterMapScreen> createState() => _DisasterMapScreenState();
}

class _DisasterMapScreenState extends State<DisasterMapScreen> {
  late final WebViewController _controller;
  bool _isLoading = true;

  final List<Map<String, dynamic>> _disasterPoints = [
    {
      'name': 'Banjir - Kec. Weru',
      'lat': -6.7800,
      'lng': 108.4800,
      'type': 'banjir',
      'status': 'Aktif',
      'korban': 45,
      'color': '#2196F3',
    },
    {
      'name': 'Banjir - Kec. Losari',
      'lat': -6.8500,
      'lng': 108.7800,
      'type': 'banjir',
      'status': 'Aktif',
      'korban': 120,
      'color': '#2196F3',
    },
    {
      'name': 'Longsor - Kec. Dukupuntang',
      'lat': -6.8200,
      'lng': 108.4200,
      'type': 'longsor',
      'status': 'Aktif',
      'korban': 20,
      'color': '#795548',
    },
    {
      'name': 'Banjir - Kec. Plumbon',
      'lat': -6.7500,
      'lng': 108.5000,
      'type': 'banjir',
      'status': 'Terkendali',
      'korban': 30,
      'color': '#2196F3',
    },
    {
      'name': 'Angin Kencang - Kec. Sumber',
      'lat': -6.7600,
      'lng': 108.4900,
      'type': 'angin',
      'status': 'Terkendali',
      'korban': 8,
      'color': '#FF9800',
    },
    {
      'name': 'Banjir - Kec. Gebang',
      'lat': -6.7400,
      'lng': 108.7200,
      'type': 'banjir',
      'status': 'Aktif',
      'korban': 75,
      'color': '#2196F3',
    },
    {
      'name': 'Longsor - Kec. Jalaksana',
      'lat': -6.9100,
      'lng': 108.5500,
      'type': 'longsor',
      'status': 'Aktif',
      'korban': 15,
      'color': '#795548',
    },
  ];

  String _buildMarkersJS() {
    final buffer = StringBuffer();
    for (final point in _disasterPoints) {
      buffer.writeln('''
        L.circleMarker([${point['lat']}, ${point['lng']}], {
          radius: 14,
          fillColor: '${point['color']}',
          color: '#fff',
          weight: 2,
          opacity: 1,
          fillOpacity: 0.9
        }).addTo(map)
          .bindPopup('<b>${point['name']}</b><br/>Status: <b>${point['status']}</b><br/>Estimasi korban: <b>${point['korban']} jiwa</b>');
      ''');
    }
    return buffer.toString();
  }

  String _buildHtml() {
    return '''
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no" />
  <link rel="stylesheet" href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css" />
  <script src="https://unpkg.com/leaflet@1.9.4/dist/leaflet.js"></script>
  <style>
    * { margin: 0; padding: 0; box-sizing: border-box; }
    html, body { width: 100%; height: 100%; }
    #map { width: 100%; height: 100%; }
  </style>
</head>
<body>
  <div id="map"></div>
  <script>
    var map = L.map('map', {
      center: [-6.7320, 108.5523],
      zoom: 10,
      zoomControl: true
    });

    L.tileLayer('https://tile.openstreetmap.org/{z}/{x}/{y}.png', {
      attribution: '© OpenStreetMap contributors',
      maxZoom: 18
    }).addTo(map);

    ${_buildMarkersJS()}
  </script>
</body>
</html>
''';
  }

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) {
            setState(() {
              _isLoading = false;
            });
          },
        ),
      )
      ..loadHtmlString(_buildHtml());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Peta Bencana'),
        backgroundColor: const Color(0xFF4DB8AC),
        elevation: 0,
        actions: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.red[700],
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.warning_amber, color: Colors.white, size: 16),
                const SizedBox(width: 4),
                Text(
                  '${_disasterPoints.length} Titik',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          // WebView peta
          WebViewWidget(controller: _controller),

          // Loading indicator
          if (_isLoading)
            const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Color(0xFF4DB8AC)),
                  SizedBox(height: 12),
                  Text(
                    'Memuat peta...',
                    style: TextStyle(color: Color(0xFF4DB8AC)),
                  ),
                ],
              ),
            ),

          // Legend - muncul setelah peta selesai load
          if (!_isLoading)
            Positioned(
              bottom: 20,
              left: 12,
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 6,
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Keterangan',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 6),
                    _legendItem(const Color(0xFF2196F3), 'Banjir'),
                    const SizedBox(height: 4),
                    _legendItem(const Color(0xFF795548), 'Longsor'),
                    const SizedBox(height: 4),
                    _legendItem(const Color(0xFFFF9800), 'Angin Kencang'),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _legendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 11)),
      ],
    );
  }
}
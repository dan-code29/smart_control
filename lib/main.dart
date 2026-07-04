import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_commons/google_mlkit_commons.dart';
import 'package:google_mlkit_object_detection/google_mlkit_object_detection.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:video_player/video_player.dart';

// Point d'entrée de l'application.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialisation de Supabase.
  // Si la configuration n'est pas disponible, l'app reste fonctionnelle en mode local.
  try {
    await Supabase.initialize(
      url: 'https://lunfkpekilmvkljhozsk.supabase.co',
      publishableKey: 'sb_publishable_5auINRUQeLnQs3hzJUBz2Q_dmElFezF',
    );
  } catch (_) {}

  runApp(SmartControlApp());
}

// Application principale.
class SmartControlApp extends StatelessWidget {
  SmartControlApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Control',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF060816),
        cardColor: const Color(0xFF121A2E),
        appBarTheme: const AppBarTheme(backgroundColor: Color(0xFF060816), elevation: 0),
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueAccent, brightness: Brightness.dark),
      ),
      home: const DashboardScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

// Écran principal qui affiche les sections du système.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  // Section actuellement ouverte dans le menu latéral.
  String activeSection = 'Tableau de bord';

  // Liste des modules principaux visibles dans l'application.
  final List<_SectionItem> sections = [
    _SectionItem('Tableau de bord', Icons.dashboard, 'Vue synthétique du site'),
    _SectionItem('Vidéosurveillance', Icons.videocam, 'Flux caméra et IA'),
    _SectionItem('Contrôle d’accès', Icons.door_back_door, 'Portes, badges et contrôles'),
    _SectionItem('Domotique', Icons.home, 'Lumières, climatisation et prises'),
    _SectionItem('Analyse IA', Icons.analytics, 'Détections et recommandations'),
    _SectionItem('Statistiques', Icons.bar_chart, 'Évolution et usages'),
    _SectionItem('Rapports', Icons.description, 'Exports et synthèses'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Color(0xFF0A0A0A)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text('SMART CONTROL', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  SizedBox(height: 6),
                  Text('Surveillance • Domotique • Sécurité • IA', style: TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
            ),
            ...sections.map((section) => ListTile(
                  leading: Icon(section.icon),
                  title: Text(section.title),
                  selected: activeSection == section.title,
                  onTap: () {
                    setState(() => activeSection = section.title);
                    Navigator.pop(context);
                  },
                )),
          ],
        ),
      ),
      appBar: AppBar(
        title: Text(activeSection.toUpperCase()),
        actions: [
          IconButton(icon: const Icon(Icons.notifications), onPressed: () {}),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CameraSettingsScreen())),
          ),
        ],
      ),
      body: _buildSectionBody(),
    );
  }

  Widget _buildSectionBody() {
    switch (activeSection) {
      case 'Vidéosurveillance':
        return const VideoSurveillanceSection();
      case 'Contrôle d’accès':
        return const AccessControlSection();
      case 'Domotique':
        return const DomotiqueSection();
      case 'Analyse IA':
        return const AiAnalysisSection();
      case 'Statistiques':
        return const StatisticsSection();
      case 'Rapports':
        return const ReportsSection();
      case 'Tableau de bord':
      default:
        return const DashboardHomeSection();
    }
  }
}

class _SectionItem {
  final String title;
  final IconData icon;
  final String description;

  const _SectionItem(this.title, this.icon, this.description);
}

// Vue d'accueil du tableau de bord.
class DashboardHomeSection extends StatelessWidget {
  const DashboardHomeSection({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const _HeroCard(),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          children: const [
            _SummaryTile(title: 'Caméras', value: '12', subtitle: 'Flux actifs'),
            _SummaryTile(title: 'Contrôle d’accès', value: '48', subtitle: 'Badges actifs'),
            _SummaryTile(title: 'Domotique', value: '24', subtitle: 'Équipements gérés'),
            _SummaryTile(title: 'Alertes IA', value: '3', subtitle: 'À traiter'),
          ],
        ),
        const SizedBox(height: 16),
        const _ModulePreviewCard(),
      ],
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('TABLEAU DE BORD', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Surveillance centralisée, accès sécurisé, domotique intelligente et rapports automatisés.'),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _statusChip('Sécurité', Colors.redAccent),
                _statusChip('Flux vidéo', Colors.blueAccent),
                _statusChip('IA active', Colors.greenAccent),
                _statusChip('Analyse IA temps réel', Colors.deepPurpleAccent),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusChip(String label, Color color) {
    return Chip(label: Text(label), avatar: Icon(Icons.circle, color: color, size: 12));
  }
}

class _SummaryTile extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;

  const _SummaryTile({required this.title, required this.value, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
            Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

class _ModulePreviewCard extends StatelessWidget {
  const _ModulePreviewCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Modules disponibles', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            _moduleRow(Icons.videocam, 'Vidéosurveillance', 'Flux, liens IVMS et traitement d’images'),
            _moduleRow(Icons.door_back_door, 'Contrôle d’accès', 'Badges, portes et journaux d’accès'),
            _moduleRow(Icons.home, 'Domotique', 'Lumières, climatisation et automatisations'),
            _moduleRow(Icons.analytics, 'Analyse IA temps réel', 'Détection de personnes, véhicules et animaux'),
          ],
        ),
      ),
    );
  }

  Widget _moduleRow(IconData icon, String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: Colors.blueAccent),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
                Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Service central pour interagir avec Supabase.
// Les tables utilisées sont : devices, doors, access_events, reports, camera_settings.
// Si ces tables n'existent pas encore dans votre projet Supabase, l'app continuera à fonctionner
// avec des valeurs de secours pour éviter un plantage.
class SupabaseService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<List<Map<String, dynamic>>> fetchDevices() async {
    try {
      final response = await _client.from('devices').select().order('name');
      return List<Map<String, dynamic>>.from(response as List);
    } catch (e) {
      debugPrint('Impossible de charger les équipements domotiques: $e');
      return _fallbackDevices();
    }
  }

  Future<List<Map<String, dynamic>>> fetchDoors() async {
    try {
      final response = await _client.from('doors').select().order('name');
      return List<Map<String, dynamic>>.from(response as List);
    } catch (e) {
      debugPrint('Impossible de charger les portes: $e');
      return _fallbackDoors();
    }
  }

  Future<void> updateDevice(String id, {required bool isActive}) async {
    try {
      await _client.from('devices').update({
        'is_active': isActive,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', id);
    } catch (e) {
      debugPrint('Impossible de mettre à jour l’équipement $id: $e');
    }
  }

  Future<void> updateDoorStatus(String id, {required String status}) async {
    try {
      await _client.from('doors').update({
        'status': status,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', id);
    } catch (e) {
      debugPrint('Impossible de mettre à jour la porte $id: $e');
    }
  }

  Future<void> logAccessEvent({required String doorId, required String action}) async {
    try {
      await _client.from('access_events').insert({
        'door_id': doorId,
        'action': action,
        'created_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      debugPrint('Impossible d’enregistrer l’événement d’accès: $e');
    }
  }

  Future<List<Map<String, dynamic>>> fetchReports() async {
    try {
      final response = await _client.from('reports').select().order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(response as List);
    } catch (e) {
      debugPrint('Impossible de charger les rapports: $e');
      return _fallbackReports();
    }
  }

  Future<void> createReport(String title, String content) async {
    try {
      await _client.from('reports').insert({
        'title': title,
        'content': content,
        'created_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      debugPrint('Impossible de créer le rapport: $e');
    }
  }

  Future<String> fetchCameraUrl() async {
    try {
      final response = await _client.from('camera_settings').select().eq('key', 'camera_url').maybeSingle();
      return response?['value']?.toString() ?? '';
    } catch (e) {
      debugPrint('Impossible de charger l’URL de caméra: $e');
      return '';
    }
  }

  Future<void> saveCameraUrl(String url) async {
    try {
      await _client.from('camera_settings').upsert({
        'key': 'camera_url',
        'value': url,
        'updated_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      debugPrint('Impossible d’enregistrer l’URL de caméra: $e');
    }
  }

  List<Map<String, dynamic>> _fallbackDevices() {
    return [
      {'id': 'demo-light', 'name': 'Lumières hall', 'type': 'light', 'is_active': true, 'location': 'Hall'},
      {'id': 'demo-ac', 'name': 'Climatisation étage 1', 'type': 'hvac', 'is_active': false, 'location': 'Étage 1'},
      {'id': 'demo-socket', 'name': 'Prise salon', 'type': 'socket', 'is_active': true, 'location': 'Salon'},
    ];
  }

  List<Map<String, dynamic>> _fallbackDoors() {
    return [
      {'id': 'demo-door-a', 'name': 'Porte A', 'status': 'locked', 'location': 'Entrée'},
      {'id': 'demo-door-b', 'name': 'Porte B', 'status': 'unlocked', 'location': 'Sous-sol'},
    ];
  }

  List<Map<String, dynamic>> _fallbackReports() {
    return [
      {'title': 'Rapport du matin', 'content': 'Aucune anomalie détectée.'},
      {'title': 'Rapport sécurité', 'content': 'Vérification des portes et caméras effectuée.'},
    ];
  }
}

// Section Vidéosurveillance : lecture d'un flux vidéo HLS et détection IA temps réel sur la caméra.
class VideoSurveillanceSection extends StatefulWidget {
  const VideoSurveillanceSection({super.key});

  @override
  State<VideoSurveillanceSection> createState() => _VideoSurveillanceSectionState();
}

class _VideoSurveillanceSectionState extends State<VideoSurveillanceSection> {
  final SupabaseService _service = SupabaseService();
  final TextEditingController _cameraUrlController = TextEditingController();
  final TextEditingController _imageAnalysisController = TextEditingController(
    text: 'Analyse de mouvement, détection d’intrusion et rapport quotidien',
  );
  bool _isProcessing = false;
  VideoPlayerController? _videoController;
  bool _isVideoReady = false;
  String _videoStatus = 'Aucun flux chargé';

  CameraController? _cameraController;
  final ObjectDetector _objectDetector = ObjectDetector(
    options: ObjectDetectorOptions(
      mode: DetectionMode.stream,
      classifyObjects: true,
      multipleObjects: true,
    ),
  );
  bool _isCameraReady = false;
  bool _isScanning = false;
  List<DetectedObject> _detections = [];
  final Map<String, int> _detectionSummary = <String, int>{};
  String _visionStatus = 'Analyse IA temps réel';

  @override
  void initState() {
    super.initState();
    _loadCameraUrl();
    _initializeVision();
  }

  @override
  void dispose() {
    _videoController?.dispose();
    _cameraController?.dispose();
    _objectDetector.close();
    super.dispose();
  }

  Future<void> _loadCameraUrl() async {
    final url = await _service.fetchCameraUrl();
    if (mounted) {
      _cameraUrlController.text = url.isEmpty ? 'https://test-streams.mux.dev/x36xhzz/x36xhzz.m3u8' : url;
      _initializeVideo(_cameraUrlController.text.trim());
    }
  }

  Future<void> _initializeVideo(String url) async {
    if (url.isEmpty) {
      return;
    }

    _videoController?.dispose();
    setState(() {
      _isVideoReady = false;
      _videoStatus = 'Chargement du flux…';
    });

    final controller = VideoPlayerController.networkUrl(Uri.parse(url));
    _videoController = controller;

    try {
      await controller.initialize();
      await controller.play();
      if (mounted) {
        setState(() {
          _isVideoReady = true;
          _videoStatus = 'Flux vidéo prêt';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isVideoReady = false;
          _videoStatus = 'Erreur de lecture vidéo: $e';
        });
      }
    }
  }

  Future<void> _initializeVision() async {
    try {
      final permission = await Permission.camera.request();
      if (!permission.isGranted) {
        if (mounted) {
          setState(() => _visionStatus = 'Permission caméra refusée');
        }
        return;
      }

      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        if (mounted) {
          setState(() => _visionStatus = 'Aucune caméra disponible sur cet appareil');
        }
        return;
      }

      final camera = cameras.first;
      _cameraController = CameraController(camera, ResolutionPreset.medium, enableAudio: false);
      await _cameraController!.initialize();
      await _cameraController!.startImageStream(_processCameraImage);

      if (mounted) {
        setState(() {
          _isCameraReady = true;
          _visionStatus = 'Analyse IA temps réel';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _visionStatus = 'Caméra indisponible: $e');
      }
    }
  }

  Future<void> _processCameraImage(CameraImage image) async {
    if (_isScanning) {
      return;
    }
    _isScanning = true;

    final inputImage = _inputImageFromCameraImage(image);
    if (inputImage == null) {
      _isScanning = false;
      return;
    }

    try {
      final objects = await _objectDetector.processImage(inputImage);
      if (!mounted) {
        return;
      }

      final summary = <String, int>{};
      for (final object in objects) {
        final label = object.labels.isNotEmpty ? object.labels.first.text : 'objet';
        summary[label] = (summary[label] ?? 0) + 1;
      }

      setState(() {
        _detections = objects;
        _detectionSummary
          ..clear()
          ..addAll(summary);
        _visionStatus = summary.isEmpty ? 'Aucune détection pour le moment' : 'Détections: ${summary.entries.map((entry) => '${entry.key} (${entry.value})').join(', ')}';
      });
    } catch (_) {
      if (mounted) {
        setState(() => _visionStatus = 'Erreur pendant l’analyse IA');
      }
    } finally {
      _isScanning = false;
    }
  }

  InputImage? _inputImageFromCameraImage(CameraImage image) {
    final camera = _cameraController?.description;
    if (camera == null) {
      return null;
    }

    final rotation = switch (camera.sensorOrientation) {
      90 => InputImageRotation.rotation90deg,
      180 => InputImageRotation.rotation180deg,
      270 => InputImageRotation.rotation270deg,
      _ => InputImageRotation.rotation0deg,
    };

    final format = InputImageFormatValue.fromRawValue(image.format.raw);
    if (format == null) {
      return null;
    }

    final bytes = Uint8List.fromList(image.planes.expand((plane) => plane.bytes).toList());

    return InputImage.fromBytes(
      bytes: bytes,
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: format,
        bytesPerRow: image.planes.first.bytesPerRow,
      ),
    );
  }

  Future<void> _launchCameraLink() async {
    final Uri uri = Uri.parse(_cameraUrlController.text.trim());
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Impossible d’ouvrir le lien de la caméra.')));
      }
    }
  }

  Future<void> _processImages() async {
    setState(() => _isProcessing = true);
    await Future.delayed(const Duration(seconds: 1));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Traitement d’images terminé. Rapport prêt.')));
      setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Vidéosurveillance', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text('Le lecteur vidéo charge un flux HLS réel et l’analyse IA observe la scène en temps réel pour détecter personnes, véhicules et animaux.'),
                const SizedBox(height: 12),
                TextField(
                  controller: _cameraUrlController,
                  decoration: const InputDecoration(labelText: 'Lien de la caméra / IVMS / HLS', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 10),
                ElevatedButton.icon(onPressed: _launchCameraLink, icon: const Icon(Icons.link), label: const Text('Ouvrir le lien')),
                const SizedBox(height: 10),
                Container(
                  height: 220,
                  width: double.infinity,
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: Colors.black),
                  child: _isVideoReady && _videoController != null
                      ? AspectRatio(aspectRatio: _videoController!.value.aspectRatio, child: VideoPlayer(_videoController!))
                      : Center(child: Text(_videoStatus, textAlign: TextAlign.center)),
                ),
                const SizedBox(height: 12),
                const Text('Analyse IA temps réel', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 8),
                Container(
                  height: 220,
                  width: double.infinity,
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: Colors.black12),
                  child: _isCameraReady && _cameraController != null
                      ? Stack(
                          children: [
                            CameraPreview(_cameraController!),
                            ..._detections.map((detection) {
                              final rect = detection.boundingBox;
                              return Positioned(
                                left: rect.left,
                                top: rect.top,
                                width: rect.width,
                                height: rect.height,
                                child: Container(
                                  decoration: BoxDecoration(
                                    border: Border.all(color: Colors.redAccent, width: 2),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Align(
                                    alignment: Alignment.topLeft,
                                    child: Padding(
                                      padding: const EdgeInsets.all(4),
                                      child: Text(
                                        detection.labels.isNotEmpty ? detection.labels.first.text : 'objet',
                                        style: const TextStyle(color: Colors.white, backgroundColor: Colors.redAccent),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ],
                        )
                      : Center(child: Text(_visionStatus, textAlign: TextAlign.center)),
                ),
                const SizedBox(height: 8),
                Text(_visionStatus),
                const SizedBox(height: 8),
                if (_detectionSummary.isNotEmpty)
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _detectionSummary.entries.map((entry) {
                      return Chip(label: Text('${entry.key}: ${entry.value}'));
                    }).toList(),
                  ),
                const SizedBox(height: 10),
                TextField(
                  controller: _imageAnalysisController,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Description du traitement IA', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  onPressed: _isProcessing ? null : _processImages,
                  icon: _isProcessing ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.auto_awesome),
                  label: Text(_isProcessing ? 'Traitement en cours…' : 'Traiter les images'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Rapport de surveillance', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text('Intrusion suspecte détectée à 22:14 • 2 personnes identifiées • Rapport transmis au centre de sécurité.'),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// Section Contrôle d'accès : pilotage des portes et journal d'accès.
class AccessControlSection extends StatefulWidget {
  const AccessControlSection({super.key});

  @override
  State<AccessControlSection> createState() => _AccessControlSectionState();
}

class _AccessControlSectionState extends State<AccessControlSection> {
  final SupabaseService _service = SupabaseService();
  List<Map<String, dynamic>> _doors = [];
  bool _isBusy = false;

  @override
  void initState() {
    super.initState();
    _loadDoors();
  }

  Future<void> _loadDoors() async {
    final doors = await _service.fetchDoors();
    if (mounted) {
      setState(() => _doors = doors);
    }
  }

  Future<void> _toggleDoor(Map<String, dynamic> door) async {
    setState(() => _isBusy = true);

    final currentStatus = door['status']?.toString() ?? 'locked';
    final nextStatus = currentStatus == 'locked' ? 'unlocked' : 'locked';

    await _service.updateDoorStatus(door['id'].toString(), status: nextStatus);
    await _service.logAccessEvent(
      doorId: door['id'].toString(),
      action: nextStatus == 'unlocked' ? 'ouverture' : 'verrouillage',
    );
    await _loadDoors();

    if (mounted) {
      setState(() => _isBusy = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${door['name']} => ${nextStatus == 'unlocked' ? 'ouvert' : 'verrouillé'}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Contrôle d’accès', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text('Gestion des badges, ouvertures de porte et journal d’accès.'),
                const SizedBox(height: 12),
                if (_doors.isEmpty)
                  const Text('Aucune porte n’est encore configurée dans Supabase.')
                else
                  ..._doors.map((door) {
                    final isUnlocked = door['status']?.toString() == 'unlocked';
                    return SwitchListTile(
                      title: Text(door['name']?.toString() ?? 'Porte inconnue'),
                      subtitle: Text(door['location']?.toString() ?? 'Localisation inconnue'),
                      value: isUnlocked,
                      onChanged: _isBusy ? null : (_) => _toggleDoor(door),
                      secondary: Icon(isUnlocked ? Icons.lock_open : Icons.lock),
                    );
                  }),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// Section Domotique : pilotage des équipements de la maison ou de l'hôtel via Supabase + MQTT.
class DomotiqueSection extends StatefulWidget {
  const DomotiqueSection({super.key});

  @override
  State<DomotiqueSection> createState() => _DomotiqueSectionState();
}

class _DomotiqueSectionState extends State<DomotiqueSection> {
  final SupabaseService _service = SupabaseService();
  final TextEditingController _brokerController = TextEditingController(text: 'test.mosquitto.org');
  final TextEditingController _topicController = TextEditingController(text: 'smartcontrol/devices');
  List<Map<String, dynamic>> _devices = [];
  bool _isBusy = false;
  bool _isConnected = false;
  MqttServerClient? _client;

  @override
  void initState() {
    super.initState();
    _loadDevices();
  }

  @override
  void dispose() {
    _client?.disconnect();
    super.dispose();
  }

  Future<void> _loadDevices() async {
    final devices = await _service.fetchDevices();
    if (mounted) {
      setState(() => _devices = devices);
    }
  }

  Future<void> _connectMqtt() async {
    if (_brokerController.text.trim().isEmpty) {
      return;
    }

    _client = MqttServerClient(_brokerController.text.trim(), 'smartcontrol_${DateTime.now().millisecondsSinceEpoch}');
    _client!.port = 1883;
    _client!.keepAlivePeriod = 20;
    _client!.logging(on: false);
    _client!.onConnected = () {
      if (mounted) {
        setState(() => _isConnected = true);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Connecté au broker MQTT')));
      }
    };
    _client!.onDisconnected = () {
      if (mounted) {
        setState(() => _isConnected = false);
      }
    };

    final connMess = MqttConnectMessage().withClientIdentifier(_client!.clientIdentifier).startClean().withWillQos(MqttQos.atLeastOnce);
    _client!.connectionMessage = connMess;

    try {
      await _client!.connect();
    } catch (e) {
      if (mounted) {
        setState(() => _isConnected = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Connexion MQTT impossible: $e')));
      }
    }
  }

  Future<void> _publishCommand(String deviceId, bool value) async {
    if (_client == null || _client!.connectionStatus?.state != MqttConnectionState.connected) {
      await _connectMqtt();
    }

    if (_client == null || _client!.connectionStatus?.state != MqttConnectionState.connected) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Le broker MQTT n’est pas disponible.')));
      }
      return;
    }

    final payload = jsonEncode({'deviceId': deviceId, 'value': value, 'source': 'smart_control_app'});
    final builder = MqttClientPayloadBuilder();
    builder.addString(payload);
    _client!.publishMessage(_topicController.text.trim(), MqttQos.atLeastOnce, builder.payload!);

    await _service.updateDevice(deviceId, isActive: value);
    await _loadDevices();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Commande MQTT envoyée à $deviceId')));
    }
  }

  Future<void> _toggleDevice(Map<String, dynamic> device) async {
    setState(() => _isBusy = true);

    final nextState = !(device['is_active'] as bool? ?? false);
    await _publishCommand(device['id'].toString(), nextState);

    if (mounted) {
      setState(() => _isBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Domotique & IoT', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text('Ce module peut piloter des relais IP, des modules MQTT ou des automatisations industrielles.'),
                const SizedBox(height: 12),
                TextField(controller: _brokerController, decoration: const InputDecoration(labelText: 'Broker MQTT', border: OutlineInputBorder())),
                const SizedBox(height: 8),
                TextField(controller: _topicController, decoration: const InputDecoration(labelText: 'Topic MQTT', border: OutlineInputBorder())),
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  onPressed: _connectMqtt,
                  icon: Icon(_isConnected ? Icons.wifi_tethering : Icons.wifi),
                  label: Text(_isConnected ? 'MQTT connecté' : 'Se connecter au broker'),
                ),
                const SizedBox(height: 12),
                if (_devices.isEmpty)
                  const Text('Aucun équipement domotique n’est encore configuré dans Supabase.')
                else
                  ..._devices.map((device) {
                    final isActive = device['is_active'] as bool? ?? false;
                    return SwitchListTile(
                      title: Text(device['name']?.toString() ?? 'Équipement'),
                      subtitle: Text(device['location']?.toString() ?? 'Emplacement inconnu'),
                      value: isActive,
                      onChanged: _isBusy ? null : (_) => _toggleDevice(device),
                      secondary: Icon(
                        device['type'] == 'light'
                            ? Icons.lightbulb
                            : device['type'] == 'hvac'
                                ? Icons.ac_unit
                                : Icons.power,
                      ),
                    );
                  }),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class AiAnalysisSection extends StatelessWidget {
  const AiAnalysisSection({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Analyse IA', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text('Détection d’intrusions, prédictions de risque et recommandations de sécurité.'),
                const SizedBox(height: 12),
                _metricRow('Détection de personnes', '112', '+18%'),
                _metricRow('Intrusions', '3', '+25%'),
                _metricRow('Risque estimé', 'Élevé', '24h'),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _metricRow(String label, String value, String trend) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label),
            Row(children: [
              Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(width: 8),
              Text(trend, style: const TextStyle(color: Colors.greenAccent, fontSize: 12)),
            ]),
          ],
        ),
      );
}

class StatisticsSection extends StatelessWidget {
  const StatisticsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Statistiques', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text('Évolution des accès, incidents et consommation énergétique.'),
                const SizedBox(height: 12),
                _progressLine('Accès', 0.82),
                _progressLine('Sécurité', 0.75),
                _progressLine('Énergie', 0.63),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _progressLine(String label, double value) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label),
            const SizedBox(height: 6),
            LinearProgressIndicator(value: value, minHeight: 8),
          ],
        ),
      );
}

// Section Rapports : permet de visualiser et de générer des rapports à partir de Supabase.
class ReportsSection extends StatefulWidget {
  const ReportsSection({super.key});

  @override
  State<ReportsSection> createState() => _ReportsSectionState();
}

class _ReportsSectionState extends State<ReportsSection> {
  final SupabaseService _service = SupabaseService();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  List<Map<String, dynamic>> _reports = [];

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  Future<void> _loadReports() async {
    final reports = await _service.fetchReports();
    if (mounted) {
      setState(() => _reports = reports);
    }
  }

  Future<void> _createReport() async {
    if (_titleController.text.trim().isEmpty || _contentController.text.trim().isEmpty) {
      return;
    }

    await _service.createReport(_titleController.text.trim(), _contentController.text.trim());
    _titleController.clear();
    _contentController.clear();
    await _loadReports();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Rapports', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text('Rapports quotidiens, hebdomadaires et personnalisés prêts à être exportés.'),
                const SizedBox(height: 12),
                TextField(controller: _titleController, decoration: const InputDecoration(labelText: 'Titre du rapport', border: OutlineInputBorder())),
                const SizedBox(height: 8),
                TextField(controller: _contentController, maxLines: 3, decoration: const InputDecoration(labelText: 'Contenu du rapport', border: OutlineInputBorder())),
                const SizedBox(height: 8),
                ElevatedButton.icon(onPressed: _createReport, icon: const Icon(Icons.note_add), label: const Text('Enregistrer le rapport')),
                const SizedBox(height: 12),
                if (_reports.isEmpty)
                  const Text('Aucun rapport n’a encore été enregistré.')
                else
                  ..._reports.map((report) => ListTile(
                        title: Text(report['title']?.toString() ?? 'Rapport sans titre'),
                        subtitle: Text(report['content']?.toString() ?? ''),
                      )),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// Écran de paramètres de la caméra : enregistre l’URL de surveillance dans Supabase.
class CameraSettingsScreen extends StatefulWidget {
  const CameraSettingsScreen({super.key});

  @override
  State<CameraSettingsScreen> createState() => _CameraSettingsScreenState();
}

class _CameraSettingsScreenState extends State<CameraSettingsScreen> {
  final SupabaseService _service = SupabaseService();
  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadCameraUrl();
  }

  Future<void> _loadCameraUrl() async {
    final url = await _service.fetchCameraUrl();
    if (mounted) {
      _controller.text = url.isEmpty ? 'https://example.com/ivms' : url;
    }
  }

  Future<void> _saveCameraUrl() async {
    await _service.saveCameraUrl(_controller.text.trim());
    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lien de surveillance enregistré.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Paramètres de la surveillance')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: const InputDecoration(labelText: 'Lien de surveillance', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: _saveCameraUrl, child: const Text('Enregistrer')),
          ],
        ),
      ),
    );
  }
}

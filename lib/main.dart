import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:video_player/video_player.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://lunfkpekilmvkljhozsk.supabase.co',   // ← à remplacer
    publishableKey: 'sb_publishable_5auINRUQeLnQs3hzJUBz2Q_dmElFezF',                       // ← à remplacer
  );
  runApp(SmartControlApp());
}

class SmartControlApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Control',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: Colors.black,
        cardColor: Color(0xFF1E1E1E),
        appBarTheme: AppBarTheme(backgroundColor: Colors.black, elevation: 0),
      ),
      home: AuthWrapper(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class AuthWrapper extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final session = Supabase.instance.client.auth.currentSession;
    if (session != null) {
      return DashboardScreen();
    } else {
      return LoginScreen();
    }
  }
}

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;

  Future<void> _signIn() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      await Supabase.instance.client.auth.signInWithPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
      if (mounted) {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => DashboardScreen()));
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  void _goToRegister() {
    Navigator.push(context, MaterialPageRoute(builder: (_) => RegisterScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Smart Control', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
            SizedBox(height: 40),
            TextField(
              controller: _emailController,
              decoration: InputDecoration(labelText: 'Email', border: OutlineInputBorder()),
              keyboardType: TextInputType.emailAddress,
            ),
            SizedBox(height: 16),
            TextField(
              controller: _passwordController,
              decoration: InputDecoration(labelText: 'Mot de passe', border: OutlineInputBorder()),
              obscureText: true,
            ),
            SizedBox(height: 24),
            if (_errorMessage != null)
              Padding(
                padding: EdgeInsets.only(bottom: 16),
                child: Text(_errorMessage!, style: TextStyle(color: Colors.red)),
              ),
            _isLoading
                ? CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: _signIn,
                    child: Text('Se connecter'),
                    style: ElevatedButton.styleFrom(minimumSize: Size(double.infinity, 48)),
                  ),
            TextButton(
              onPressed: _goToRegister,
              child: Text('Pas de compte ? Inscrivez-vous'),
            ),
          ],
        ),
      ),
    );
  }
}

class RegisterScreen extends StatefulWidget {
  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;

  Future<void> _signUp() async {
    if (_passwordController.text != _confirmController.text) {
      setState(() => _errorMessage = 'Les mots de passe ne correspondent pas');
      return;
    }
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      await Supabase.instance.client.auth.signUp(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Inscription réussie ! Connectez-vous')));
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Inscription')),
      body: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: _emailController,
              decoration: InputDecoration(labelText: 'Email', border: OutlineInputBorder()),
              keyboardType: TextInputType.emailAddress,
            ),
            SizedBox(height: 16),
            TextField(
              controller: _passwordController,
              decoration: InputDecoration(labelText: 'Mot de passe', border: OutlineInputBorder()),
              obscureText: true,
            ),
            SizedBox(height: 16),
            TextField(
              controller: _confirmController,
              decoration: InputDecoration(labelText: 'Confirmer mot de passe', border: OutlineInputBorder()),
              obscureText: true,
            ),
            SizedBox(height: 24),
            if (_errorMessage != null)
              Padding(
                padding: EdgeInsets.only(bottom: 16),
                child: Text(_errorMessage!, style: TextStyle(color: Colors.red)),
              ),
            _isLoading
                ? CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: _signUp,
                    child: Text('S\'inscrire'),
                    style: ElevatedButton.styleFrom(minimumSize: Size(double.infinity, 48)),
                  ),
          ],
        ),
      ),
    );
  }
}

class DashboardScreen extends StatefulWidget {
  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Map<String, dynamic> stats = {
    'cameras_count': 0,
    'lights_count': 0,
    'ac_count': 0,
    'critical_alerts': 0,
  };
  bool isLoading = true;

  List<Map<String, dynamic>> cameras = [];
  String? selectedCameraUrl;
  VideoPlayerController? _videoController;
  bool isVideoInitialized = false;

  @override
  void initState() {
    super.initState();
    fetchStats();
    fetchCameras();
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  Future<void> fetchStats() async {
    try {
      final response = await Supabase.instance.client.from('stats').select().single();
      setState(() {
        stats = response;
        isLoading = false;
      });
    } catch (e) {
      print('Erreur chargement stats: $e');
      setState(() => isLoading = false);
    }
  }

  Future<void> fetchCameras() async {
    try {
      final response = await Supabase.instance.client.from('cameras').select();
      setState(() {
        cameras = List<Map<String, dynamic>>.from(response);
        if (cameras.isNotEmpty) {
          selectedCameraUrl = cameras[0]['rtsp_url'];
          _initializeVideo(selectedCameraUrl!);
        }
      });
    } catch (e) {
      print('Erreur chargement caméras: $e');
    }
  }

  void _initializeVideo(String url) async {
    if (url.isEmpty) return;
    // Détection plateforme web
    if (identical(0, 0)) {
      // Pour le web, RTSP non supporté
      if (const bool.fromEnvironment('dart.library.html')) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Le flux RTSP n\'est pas supporté sur le web. Utilisez l\'application mobile.'),
        ));
        setState(() => isVideoInitialized = false);
        return;
      }
    }
    _videoController?.dispose();
    _videoController = VideoPlayerController.network(url);
    try {
      await _videoController!.initialize();
      setState(() => isVideoInitialized = true);
      _videoController!.play();
    } catch (e) {
      print('Erreur initialisation vidéo: $e');
      setState(() => isVideoInitialized = false);
    }
  }

  Future<void> _signOut() async {
    await Supabase.instance.client.auth.signOut();
    if (mounted) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LoginScreen()));
    }
  }

  void _openSettings() {
    Navigator.push(context, MaterialPageRoute(builder: (_) => SettingsScreen(cameras: cameras)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: NavigationDrawer(),
      appBar: AppBar(
        title: Text('TABLEAU DE BORD'),
        actions: [
          IconButton(icon: Icon(Icons.settings), onPressed: _openSettings),
          IconButton(icon: Icon(Icons.logout), onPressed: _signOut),
          IconButton(icon: Icon(Icons.notifications), onPressed: () {}),
        ],
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  KpiGrid(
                    cameras: stats['cameras_count'] ?? 0,
                    lights: stats['lights_count'] ?? 0,
                    ac: stats['ac_count'] ?? 0,
                    alerts: stats['critical_alerts'] ?? 0,
                  ),
                  SizedBox(height: 20),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 2, child: VideoPreviewCard(
                        controller: _videoController,
                        isInitialized: isVideoInitialized,
                        url: selectedCameraUrl,
                      )),
                      SizedBox(width: 16),
                      Expanded(flex: 1, child: IaDetectionsCard()),
                    ],
                  ),
                  SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(child: SiteMapCard()),
                      SizedBox(width: 16),
                      Expanded(child: AssistantChatCard()),
                    ],
                  ),
                  SizedBox(height: 20),
                  ModesRapidesCard(),
                  SizedBox(height: 20),
                  StatsGraphsCard(),
                  SizedBox(height: 20),
                  IaAnalysisCard(),
                  SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(child: RecommendationsCard()),
                      SizedBox(width: 16),
                      Expanded(child: PredictionsCard()),
                    ],
                  ),
                  SizedBox(height: 20),
                  DomotiqueQuickControl(),
                  SizedBox(height: 20),
                  SystemInfoRow(),
                ],
              ),
            ),
    );
  }
}

class SettingsScreen extends StatefulWidget {
  final List<Map<String, dynamic>> cameras;
  SettingsScreen({required this.cameras});
  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _urlController;
  String? _selectedCameraId;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    if (widget.cameras.isNotEmpty) {
      _selectedCameraId = widget.cameras[0]['id'].toString();
      _urlController = TextEditingController(text: widget.cameras[0]['rtsp_url'] ?? '');
    } else {
      _urlController = TextEditingController();
    }
  }

  Future<void> _saveUrl() async {
    if (_selectedCameraId == null) {
      // Créer une nouvelle caméra
      try {
        await Supabase.instance.client.from('cameras').insert({
          'name': 'Caméra ${DateTime.now().millisecondsSinceEpoch}',
          'rtsp_url': _urlController.text,
          'status': 'online',
        });
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Caméra ajoutée')));
        Navigator.pop(context, true);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur: $e')));
      }
      return;
    }
    setState(() => _isSaving = true);
    try {
      await Supabase.instance.client
          .from('cameras')
          .update({'rtsp_url': _urlController.text})
          .eq('id', int.parse(_selectedCameraId!));
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('URL mise à jour')));
      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur: $e')));
    } finally {
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Paramètres des caméras')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            if (widget.cameras.isNotEmpty)
              DropdownButtonFormField<String>(
                value: _selectedCameraId,
                items: widget.cameras.map((cam) {
                  return DropdownMenuItem<String>(
                    value: cam['id'].toString(),
                    child: Text(cam['name']),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedCameraId = value;
                    final cam = widget.cameras.firstWhere((c) => c['id'].toString() == value);
                    _urlController.text = cam['rtsp_url'] ?? '';
                  });
                },
                decoration: InputDecoration(labelText: 'Caméra'),
              ),
            SizedBox(height: 20),
            TextField(
              controller: _urlController,
              decoration: InputDecoration(
                labelText: 'URL du flux (RTSP, HLS, etc.)',
                hintText: 'ex: rtsp://192.168.1.100:554/stream1',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _isSaving ? null : _saveUrl,
              child: Text('Enregistrer'),
            ),
            SizedBox(height: 20),
            Text(
              'Note : Les flux RTSP sont supportés sur Android et iOS. Sur le web, utilisez une URL HTTP ou HLS.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}

// ====================== WIDGET VIDÉO (AFFICHAGE DU FLUX) ======================
class VideoPreviewCard extends StatelessWidget {
  final VideoPlayerController? controller;
  final bool isInitialized;
  final String? url;

  const VideoPreviewCard({this.controller, required this.isInitialized, this.url});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('VIDÉOSURVEILLANCE EN DIRECT', style: TextStyle(fontWeight: FontWeight.bold)),
            Text('Flux configuré dans les paramètres', style: TextStyle(fontSize: 12, color: Colors.grey)),
            SizedBox(height: 10),
            Container(
              height: 180,
              color: Colors.black54,
              child: Center(
                child: _buildVideoContent(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVideoContent(BuildContext context) {
    if (url == null || url!.isEmpty) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.videocam_off, size: 48, color: Colors.white70),
          SizedBox(height: 8),
          Text('Aucun flux configuré', style: TextStyle(fontSize: 12)),
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => SettingsScreen(cameras: [])),
              );
            },
            child: Text('Configurer'),
          ),
        ],
      );
    }
    if (isInitialized && controller != null && controller!.value.isInitialized) {
      return AspectRatio(
        aspectRatio: controller!.value.aspectRatio,
        child: VideoPlayer(controller!),
      );
    } else {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 8),
          Text('Chargement du flux...', style: TextStyle(fontSize: 12)),
        ],
      );
    }
  }
}

// ====================== TOUS LES AUTRES WIDGETS (MENU, KPI, etc.) ======================
class NavigationDrawer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: Color(0xFF0A0A0A)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('SMART CONTROL', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                SizedBox(height: 5),
                Text('Surveillance - Domotique - Sécurité - IA', style: TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
          ),
          ListTile(leading: Icon(Icons.dashboard), title: Text('Tableau de bord'), selected: true),
          ListTile(leading: Icon(Icons.videocam), title: Text('Vidéosurveillance')),
          ListTile(leading: Icon(Icons.door_back_door), title: Text('Contrôle d’accès')),
          ListTile(leading: Icon(Icons.home), title: Text('Domotique')),
          ListTile(leading: Icon(Icons.people), title: Text('Agents & Rondes')),
          ListTile(leading: Icon(Icons.warning), title: Text('Incidents')),
          ListTile(leading: Icon(Icons.analytics), title: Text('Analyse IA')),
          ListTile(leading: Icon(Icons.bar_chart), title: Text('Statistiques')),
          ListTile(leading: Icon(Icons.description), title: Text('Rapports')),
          ListTile(leading: Icon(Icons.chat), title: Text('IA Assistant')),
          ListTile(leading: Icon(Icons.notifications), title: Text('Notifications')),
          ListTile(leading: Icon(Icons.settings), title: Text('Paramètres')),
        ],
      ),
    );
  }
}

class KpiGrid extends StatelessWidget {
  final int cameras, lights, ac, alerts;
  const KpiGrid({required this.cameras, required this.lights, required this.ac, required this.alerts});
  @override
  Widget build(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      crossAxisCount: 4,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      children: [
        KpiCard(title: 'Caméras', value: cameras.toString(), subtitle: 'En ligne'),
        KpiCard(title: 'Lumières', value: lights.toString(), subtitle: 'Alarmées'),
        KpiCard(title: 'Climatiseurs', value: ac.toString(), subtitle: 'Actifs'),
        KpiCard(title: 'Alertes', value: alerts.toString(), subtitle: 'Critiques'),
      ],
    );
  }
}

class KpiCard extends StatelessWidget {
  final String title, value, subtitle;
  const KpiCard({required this.title, required this.value, required this.subtitle});
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(value, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            SizedBox(height: 5),
            Text(title, style: TextStyle(color: Colors.grey)),
            Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.green)),
          ],
        ),
      ),
    );
  }
}

class IaDetectionsCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('DÉTECTIONS IA', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 10),
            _detectionItem('Personnes', '12', '+20%'),
            _detectionItem('Véhicules', '8', '+14%'),
            _detectionItem('Mouvements', '24', '+33%'),
            _detectionItem('Intrusions', '1', '+100%'),
          ],
        ),
      ),
    );
  }
  Widget _detectionItem(String label, String value, String trend) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Row(
            children: [
              Text(value, style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(width: 8),
              Text(trend, style: TextStyle(color: Colors.green, fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }
}

class SiteMapCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('PLAN DU SITE', style: TextStyle(fontWeight: FontWeight.bold)),
            Text('Tous les bâtiments', style: TextStyle(fontSize: 12, color: Colors.grey)),
            SizedBox(height: 10),
            Container(
              height: 150,
              color: Colors.black54,
              child: Center(child: Text('Carte du site (simulée)')),
            ),
          ],
        ),
      ),
    );
  }
}

class AssistantChatCard extends StatefulWidget {
  @override
  _AssistantChatCardState createState() => _AssistantChatCardState();
}

class _AssistantChatCardState extends State<AssistantChatCard> {
  List<Map<String, String>> messages = [
    {'role': 'bot', 'content': 'Bonjour Jean ! Comment puis-je vous aider aujourd’hui ?'}
  ];
  final TextEditingController _controller = TextEditingController();
  final List<String> suggestions = [
    'Que s’est-il passé hier soir ?',
    'Y a-t-il eu des intrusions aujourd’hui ?',
    'Montre-moi les événements suspects',
    'Analyse de fréquentation du parking',
    'Optimiser la consommation d’énergie'
  ];

  void _sendMessage(String question) {
    if (question.trim().isEmpty) return;
    setState(() {
      messages.add({'role': 'user', 'content': question});
      String reply = "Voici ce que j’ai trouvé entre 20h et 23h hier :\n- 20:15 Mouvement détecté Parking\n- 20:42 Porte arrière ouverte\n- Voir les enregistrements.";
      messages.add({'role': 'bot', 'content': reply});
    });
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('ASSISTANT IA', style: TextStyle(fontWeight: FontWeight.bold)),
                SizedBox(width: 8),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(12)),
                  child: Text('En ligne', style: TextStyle(fontSize: 10)),
                ),
              ],
            ),
            SizedBox(height: 8),
            Container(
              height: 200,
              child: ListView.builder(
                itemCount: messages.length,
                itemBuilder: (context, index) {
                  bool isUser = messages[index]['role'] == 'user';
                  return Align(
                    alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: EdgeInsets.symmetric(vertical: 4),
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isUser ? Colors.blue.shade900 : Colors.grey.shade800,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(messages[index]['content']!),
                    ),
                  );
                },
              ),
            ),
            Wrap(
              spacing: 8,
              children: suggestions.map((s) => ActionChip(
                label: Text(s),
                onPressed: () => _sendMessage(s),
              )).toList(),
            ),
            SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: TextField(controller: _controller, decoration: InputDecoration(hintText: 'Posez une question...'))),
                IconButton(icon: Icon(Icons.send), onPressed: () => _sendMessage(_controller.text)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class ModesRapidesCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('MODES RAPIDES', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: ElevatedButton(onPressed: () {}, child: Text('Mode Absence'))),
                SizedBox(width: 8),
                Expanded(child: ElevatedButton(onPressed: () {}, child: Text('Mode Nuit'))),
                SizedBox(width: 8),
                Expanded(child: ElevatedButton(onPressed: () {}, child: Text('Mode Réunion'))),
                SizedBox(width: 8),
                Expanded(child: ElevatedButton(onPressed: () {}, child: Text('Tout Sécuriser'))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class StatsGraphsCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ANALYSE & STATISTIQUES', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _EventsByTypeChart()),
                SizedBox(width: 16),
                Expanded(child: _EventsOverTime()),
              ],
            ),
            SizedBox(height: 16),
            Text('Utilisation des équipements'),
            SizedBox(height: 8),
            _usageRow('Caméras', 0.85),
            _usageRow('Portes', 0.75),
            _usageRow('Lumières', 0.62),
            _usageRow('Climatiseurs', 0.80),
          ],
        ),
      ),
    );
  }
  Widget _usageRow(String label, double value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$label ${(value * 100).toInt()}%'),
          LinearProgressIndicator(value: value, backgroundColor: Colors.grey, color: Colors.blue),
        ],
      ),
    );
  }
}

class _EventsByTypeChart extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text('ÉVÉNEMENTS PAR TYPE'),
        SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: Column(
              children: [
                Icon(Icons.circle, color: Colors.blue, size: 12), Text('Mouvement 45%'),
                Icon(Icons.circle, color: Colors.red, size: 12), Text('Intrusion 20%'),
              ],
            )),
            Expanded(child: Column(
              children: [
                Icon(Icons.circle, color: Colors.green, size: 12), Text('Accès 15%'),
                Icon(Icons.circle, color: Colors.orange, size: 12), Text('Autres 20%'),
              ],
            )),
          ],
        ),
      ],
    );
  }
}

class _EventsOverTime extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text('ÉVÉNEMENTS DANS LE TEMPS'),
        SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _eventIcon(Icons.videocam, '100'),
            _eventIcon(Icons.door_front_door, '100'),
            _eventIcon(Icons.lightbulb, '100'),
            _eventIcon(Icons.ac_unit, '100'),
          ],
        ),
      ],
    );
  }
  Widget _eventIcon(IconData icon, String count) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70),
        Text(count, style: TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }
}

class IaAnalysisCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Chip(label: Text('Flux en direct'), avatar: Icon(Icons.video_library)),
                Chip(label: Text('Recherche intelligente'), avatar: Icon(Icons.search)),
                Chip(label: Text('Heatmap'), avatar: Icon(Icons.map)),
              ],
            ),
            SizedBox(height: 10),
            Text('Zones les plus fréquentes: Parking 76%, Entrée 45%, Couloir A 32%'),
          ],
        ),
      ),
    );
  }
}

class RecommendationsCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('RECOMMANDATIONS IA', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            ListTile(leading: Icon(Icons.warning, size: 20), title: Text('Augmenter l’éclairage parking')),
            ListTile(leading: Icon(Icons.security, size: 20), title: Text('Réduire les risques d’accès 22h-2h')),
            ListTile(leading: Icon(Icons.videocam_off, size: 20), title: Text('Vérifier caméra 7 (Entrepôt)')),
          ],
        ),
      ),
    );
  }
}

class PredictionsCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('PRÉDICTIONS IA', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text('Risque d’intrusion : Élevé (prochaines 24h)'),
            LinearProgressIndicator(value: 0.8, color: Colors.red),
            SizedBox(height: 8),
            Text('Panne d’équipement : Moyen'),
            LinearProgressIndicator(value: 0.5, color: Colors.orange),
          ],
        ),
      ),
    );
  }
}

class DomotiqueQuickControl extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            IconButton(icon: Icon(Icons.lightbulb), onPressed: () {}, tooltip: 'Lumières'),
            IconButton(icon: Icon(Icons.ac_unit), onPressed: () {}, tooltip: 'Climatisation'),
            IconButton(icon: Icon(Icons.power_settings_new), onPressed: () {}, tooltip: 'Prises'),
            IconButton(icon: Icon(Icons.garage), onPressed: () {}, tooltip: 'Portails'),
          ],
        ),
      ),
    );
  }
}

class SystemInfoRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _infoItem(Icons.storage, 'Stockage 68%'),
            _infoItem(Icons.speed, '245 Mbps'),
            _infoItem(Icons.power, 'Énergie : Maintenir'),
            _infoItem(Icons.cloud_upload, 'Sauvegarde 19/05'),
          ],
        ),
      ),
    );
  }
  Widget _infoItem(IconData icon, String label) {
    return Column(
      children: [
        Icon(icon, size: 24),
        Text(label, style: TextStyle(fontSize: 10)),
      ],
    );
  }
}
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://lunfkpekilmvkljhozsk.supabase.co',   // ← à remplacer
    anonKey: 'sb_publishable_5auINRUQeLnQs3hzJUBz2Q_dmElFezF',                       // ← à remplacer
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
      home: DashboardScreen(),
      debugShowCheckedModeBanner: false,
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

  @override
  void initState() {
    super.initState();
    fetchStats();
  }

  Future<void> fetchStats() async {
    try {
      final response = await Supabase.instance.client
          .from('stats')
          .select()
          .single();
      setState(() {
        stats = response;
        isLoading = false;
      });
    } catch (e) {
      print('Erreur chargement stats: $e');
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: NavigationDrawer(),
      appBar: AppBar(
        title: Text('TABLEAU DE BORD'),
        actions: [
          IconButton(icon: Icon(Icons.notifications), onPressed: () {}),
          IconButton(icon: Icon(Icons.settings), onPressed: () {}),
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
                      Expanded(flex: 2, child: VideoPreviewCard()),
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

// ==================== MENU LATÉRAL ====================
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
                Text('SMART CONTROL',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                SizedBox(height: 5),
                Text('Surveillance - Domotique - Sécurité - IA',
                    style: TextStyle(fontSize: 12, color: Colors.grey)),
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

// ==================== KPI ====================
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

// ==================== VIDÉO SIMULÉE ====================
class VideoPreviewCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('VIDÉOSURVEILLANCE EN DIRECT', style: TextStyle(fontWeight: FontWeight.bold)),
            Text('Vue principale - Toutes les caméras', style: TextStyle(fontSize: 12, color: Colors.grey)),
            SizedBox(height: 10),
            Container(
              height: 180,
              color: Colors.black54,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.videocam, size: 48, color: Colors.white70),
                    SizedBox(height: 8),
                    Text('19/05/2024 21:42:37', style: TextStyle(fontSize: 12)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==================== DÉTECTIONS IA ====================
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

// ==================== PLAN DU SITE ====================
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

// ==================== ASSISTANT IA (CHAT) ====================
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
      // Simulation d'une réponse (à remplacer par appel API plus tard)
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

// ==================== MODES RAPIDES ====================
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

// ==================== STATISTIQUES (graphiques simplifiés) ====================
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

// ==================== ANALYSE IA ====================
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

// ==================== RECOMMANDATIONS IA ====================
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

// ==================== PRÉDICTIONS IA ====================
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

// ==================== CONTROLE DOMOTIQUE RAPIDE ====================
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

// ==================== INFOS SYSTÈME ====================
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
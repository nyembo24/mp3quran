import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Parametre extends StatefulWidget {
  const Parametre({super.key});

  @override
  State<Parametre> createState() => _ParametreState();
}

class _ParametreState extends State<Parametre> {
  bool _notificationsEnabled = true;
  bool _autoPlayEnabled = false;
  double _volumeLevel = 0.8;
  String _selectedTheme = 'Dark';

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _notificationsEnabled = prefs.getBool('notifications') ?? true;
      _autoPlayEnabled = prefs.getBool('autoPlay') ?? false;
      _volumeLevel = prefs.getDouble('volume') ?? 0.8;
      _selectedTheme = prefs.getString('theme') ?? 'Dark';
    });
  }

  Future<void> _savePreferences() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications', _notificationsEnabled);
    await prefs.setBool('autoPlay', _autoPlayEnabled);
    await prefs.setDouble('volume', _volumeLevel);
    await prefs.setString('theme', _selectedTheme);
  }

  void _showNotification() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Paramètres sauvegardés !'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Paramètres", style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF0D1B2A),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        color: const Color(0xFF0D1B2A),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Section Lecture
                const Text(
                  "🎵 Paramètres de Lecture",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF90CAF9),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1B263B),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                      color: const Color(0xFF90CAF9),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      SwitchListTile(
                        title: const Text(
                          "Lecture automatique",
                          style: TextStyle(color: Colors.white),
                        ),
                        subtitle: const Text(
                          "Démarrer la lecture au lancement",
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                        value: _autoPlayEnabled,
                        onChanged: (value) {
                          setState(() {
                            _autoPlayEnabled = value;
                          });
                          _savePreferences();
                        },
                        activeColor: Colors.greenAccent,
                      ),
                      const Divider(color: Colors.white24),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  "Volume",
                                  style: TextStyle(color: Colors.white),
                                ),
                                Text(
                                  "${(_volumeLevel * 100).toStringAsFixed(0)}%",
                                  style: const TextStyle(
                                    color: Color(0xFF90CAF9),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Slider(
                              value: _volumeLevel,
                              onChanged: (value) {
                                setState(() {
                                  _volumeLevel = value;
                                });
                                _savePreferences();
                              },
                              activeColor: Colors.greenAccent,
                              inactiveColor: Colors.white24,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 25),

                // Section Notifications
                const Text(
                  "🔔 Notifications",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF90CAF9),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1B263B),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                      color: const Color(0xFF90CAF9),
                      width: 1,
                    ),
                  ),
                  child: SwitchListTile(
                    title: const Text(
                      "Activer les notifications",
                      style: TextStyle(color: Colors.white),
                    ),
                    subtitle: const Text(
                      "Recevoir les alertes de fin de sourate",
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                    value: _notificationsEnabled,
                    onChanged: (value) {
                      setState(() {
                        _notificationsEnabled = value;
                      });
                      _savePreferences();
                    },
                    activeColor: Colors.greenAccent,
                  ),
                ),
                const SizedBox(height: 25),

                // Section Apparence
                const Text(
                  "🎨 Apparence",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF90CAF9),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1B263B),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                      color: const Color(0xFF90CAF9),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Thème",
                        style: TextStyle(color: Colors.white),
                      ),
                      const SizedBox(height: 12),
                      DropdownButton<String>(
                        value: _selectedTheme,
                        dropdownColor: const Color(0xFF1B263B),
                        style: const TextStyle(color: Colors.white),
                        items: const [
                          DropdownMenuItem(
                            value: 'Dark',
                            child: Text('Mode Sombre'),
                          ),
                          DropdownMenuItem(
                            value: 'Light',
                            child: Text('Mode Clair'),
                          ),
                          DropdownMenuItem(
                            value: 'Auto',
                            child: Text('Automatique'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _selectedTheme = value;
                            });
                            _savePreferences();
                          }
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 25),

                // Section Info
                const Text(
                  "ℹ️ Informations",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF90CAF9),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1B263B),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                      color: const Color(0xFF90CAF9),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Version",
                            style: TextStyle(color: Colors.white),
                          ),
                          Text(
                            "1.0.0",
                            style: TextStyle(
                              color: Color(0xFF90CAF9),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Nombre de sourates",
                            style: TextStyle(color: Colors.white),
                          ),
                          Text(
                            "114",
                            style: TextStyle(
                              color: Color(0xFF90CAF9),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

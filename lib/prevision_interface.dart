import 'dart:convert';

import 'package:activite_acces_api/donnees_meteo.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class PrevisionInterface extends StatefulWidget {
  const PrevisionInterface({super.key});

  @override
  State<PrevisionInterface> createState() => _PrevisionInterfaceState();
}

class _PrevisionInterfaceState extends State<PrevisionInterface> {

  final String _apiKey = '1a1269f0629d14c0e2f6221595470623'; 
  final TextEditingController _villeController = TextEditingController();
  Map<String, dynamic>? _DonneesMeteo;
  bool _isLoading = false;
  String? _errorMessage; 
  static const String _apiHost = 'api.openweathermap.org';
  static const String _apiPath = '/data/2.5/weather';

  Future<void> _RecupererDonnees() async {
    final ville = _villeController.text.trim();

    if (ville.isEmpty) {
      setState(() {
        _errorMessage = "Veuillez entrer le nom d'une ville.";
        _DonneesMeteo = null;
      });
      return;
    }
    
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _DonneesMeteo = null;
    });

    try {
      final Uri uri = Uri.https(
        _apiHost,
        _apiPath,
        {
          'q': ville,
          'appid': _apiKey,
        },
      );
      final http.Response reponse = await http.get(uri);

      if (reponse.statusCode == 200) {
        _DonneesMeteo = json.decode(reponse.body);
        final String nomVilleExact = _DonneesMeteo!['name'] as String? ?? ville;
        _villeController.text = nomVilleExact;

      } else if (reponse.statusCode == 404) {
        _errorMessage = "Ville non trouvée. Veuillez vérifier l'orthographe.";
      } else if (reponse.statusCode == 401 && _apiKey == 'VOTRE_CLE_API') {
        _errorMessage = "Erreur: Veuillez remplacer 'VOTRE_CLE_API' par votre clé OpenWeather réelle.";
      }
      else {
        _errorMessage = "Erreur de la requête API: Code ${reponse.statusCode}";
      }

    } on Exception catch (e) {
      _errorMessage = "Erreur de connexion : $e";
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _villeController.text = 'Montréal'; 
  }

  @override
  void dispose() {
    _villeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Prévisions Météo'),
        centerTitle: true,
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
        elevation: 4,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: <Widget>[
            TextField(
              controller: _villeController,
              decoration: InputDecoration(
                labelText: 'Entrez le nom de la ville',
                hintText: 'Ex: Paris, Londres, Buenos Aires',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.location_city, color: Colors.blue),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear, color: Colors.grey),
                  onPressed: () => _villeController.clear(),
                ),
              ),
              onSubmitted: (_) => _RecupererDonnees(), 
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isLoading ? null : _RecupererDonnees,
                icon: const Icon(Icons.search),
                label: const Text('Obtenir la météo'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  textStyle: const TextStyle(fontSize: 18),
                ),
              ),
            ),
            const SizedBox(height: 30),
            Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(vertical: 20),
              constraints: const BoxConstraints(minHeight: 250),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.2),
                    spreadRadius: 2,
                    blurRadius: 5,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: _buildContent(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) { 
      return const CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
      );
    } else if (_errorMessage != null) {
      return Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 40),
            const SizedBox(height: 10),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red, fontSize: 16),
            ),
          ],
        ),
      );
    } else if (_DonneesMeteo != null) {
      return DonneesMeteoWidget(donneesMeteo: _DonneesMeteo!);
    } else {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.wb_sunny_outlined, color: Colors.orange, size: 50),
          const SizedBox(height: 10),
          Text(
            "Entrez une ville et appuyez sur 'Obtenir la météo'.",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.blueGrey.shade400, fontSize: 16),
          ),
        ],
      );
    }
  }
}
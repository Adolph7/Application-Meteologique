import 'package:flutter/material.dart';

class DonneesMeteoWidget extends StatelessWidget {
  final Map<String, dynamic> donneesMeteo;

  const DonneesMeteoWidget({super.key, required this.donneesMeteo});

  
  String _getWeatherIcon(String iconCode) {
    return 'http://openweathermap.org/img/wn/$iconCode@2x.png';
  }

  @override
  Widget build(BuildContext context) {
    
    final double? temperatureKelvin = donneesMeteo['main']?['temp'] as double?;
    final double? temperatureCelsius = temperatureKelvin != null ? temperatureKelvin - 273.15 : null;
    final String description = donneesMeteo['weather']?[0]?['description'] as String? ?? 'Non disponible';
    final String iconCode = donneesMeteo['weather']?[0]?['icon'] as String? ?? '50d';

    if (temperatureCelsius == null) {
      return const Center(
        child: Text(
          "Erreur: Impossible d'afficher les données météo.",
          style: TextStyle(color: Colors.redAccent, fontSize: 16),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.network(
                _getWeatherIcon(iconCode),
                width: 100,
                height: 100,
                errorBuilder: (context, error, stackTrace) => const Icon(Icons.cloud, size: 80, color: Colors.blueGrey),
              ),
              const SizedBox(width: 10),
              Text(
                '${temperatureCelsius.toStringAsFixed(1)} °C',
                style: const TextStyle(
                  fontSize: 58,
                  fontWeight: FontWeight.w300,
                  color: Colors.blue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            description.toUpperCase(),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.blueGrey.shade700,
            ),
          ),
          const SizedBox(height: 30),
          _buildInfoRow(
            icon: Icons.water_drop,
            label: 'Humidité',
            value: '${donneesMeteo['main']?['humidity'] ?? '?'} %',
          ),
          _buildInfoRow(
            icon: Icons.speed,
            label: 'Pression',
            value: '${donneesMeteo['main']?['pressure'] ?? '?'} hPa',
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow({required IconData icon, required String label, required String value}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.blue, size: 24),
              const SizedBox(width: 10),
              Text(
                label,
                style: const TextStyle(fontSize: 18, color: Colors.black54),
              ),
            ],
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.black87),
          ),
        ],
      ),
    );
  }
}
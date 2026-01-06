import 'package:flutter/material.dart';
import '../services/api_service.dart';

class MonitoringPage extends StatefulWidget {
  const MonitoringPage({super.key});

  @override
  State<MonitoringPage> createState() => _MonitoringPageState();
}

class _MonitoringPageState extends State<MonitoringPage> {
  Map<String, dynamic>? data;
  bool isLoading = true;
  String? errorMessage;

  Future<void> fetchMonitoring() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      var res = await ApiService().getMonitoring();

      if (res != null) {
        setState(() {
          data = res;
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage = "Gagal mengambil data monitoring";
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = "Error: $e";
        isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    fetchMonitoring();
  }

  // --- Helper Logika Jarak Pakan ---
  Map<String, dynamic> getDistanceStatus(dynamic distanceValue) {
    double distance = double.tryParse(distanceValue.toString()) ?? -1.0;

    if (distance <= 0 && distance != -1.0) {
      return {"label": "Kosong", "color": const Color(0xFFDC2626)};
    } else if (distance <= 5 && distance > 0) {
      return {"label": "Sedikit", "color": const Color(0xFFEF4444)};
    } else if (distance <= 10 && distance > 5) {
      return {"label": "Setengah", "color": const Color(0xFFF59E0B)};
    } else if (distance <= 13 && distance > 10) {
      return {"label": "Banyak", "color": const Color(0xFF3B82F6)};
    } else if (distance <= 16 && distance > 13) {
      return {"label": "Penuh", "color": const Color(0xFF22C55E)};
    } else {
      return {"label": "Tidak valid", "color": const Color(0xFF9CA3AF)};
    }
  }

  // --- Helper Logika Suhu Air ---
  Map<String, dynamic> getSuhuStatus(dynamic suhuValue) {
    double suhu = double.tryParse(suhuValue.toString()) ?? -1.0;

    if (suhu == -1.0) {
      return {"label": "N/A", "color": Colors.grey};
    } else if (suhu < 24) {
      return {"label": "Dingin", "color": Colors.blue.shade600};
    } else if (suhu >= 24 && suhu <= 28) {
      return {"label": "Ideal", "color": const Color(0xFF22C55E)}; // Hijau
    } else if (suhu > 28 && suhu <= 32) {
      return {"label": "Hangat", "color": const Color(0xFFF59E0B)}; // Oranye
    } else {
      return {"label": "Panas", "color": const Color(0xFFDC2626)}; // Merah
    }
  }

  Widget buildHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue.shade700, Colors.blue.shade500],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Monitoring Akuarium",
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 6),
              Text(
                "Status Real-time",
                style: TextStyle(fontSize: 16, color: Colors.white.withOpacity(0.9)),
              ),
            ],
          ),
          const Icon(Icons.water_drop, color: Colors.white, size: 32),
        ],
      ),
    );
  }

  Widget sensorCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    required String subtitle,
    required String statusText,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(icon, size: 32, color: color),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey.shade700),
                      ),
                      Text(subtitle, style: TextStyle(fontSize: 13, color: Colors.grey.shade500)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  value,
                  style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: color, height: 1),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    statusText,
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Ambil status dinamis berdasarkan data API
    final distInfo = data != null ? getDistanceStatus(data!["jarak"]) : null;
    final suhuInfo = data != null ? getSuhuStatus(data!["suhu"]) : null;

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: SafeArea(
        child: Column(
          children: [
            buildHeader(),
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : errorMessage != null
                      ? Center(child: Text(errorMessage!))
                      : RefreshIndicator(
                          onRefresh: fetchMonitoring,
                          child: SingleChildScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              children: [
                                // Kartu Suhu Air dengan Kondisi Dinamis
                                sensorCard(
                                  icon: Icons.thermostat,
                                  label: "Suhu Air",
                                  subtitle: "Water Temperature",
                                  value: "${data!["suhu"]}°C",
                                  color: suhuInfo!["color"], // Warna berubah sesuai suhu
                                  statusText: suhuInfo["label"], // Label: Ideal, Dingin, atau Panas
                                ),
                                
                                // Kartu Kapasitas Pakan dengan Kondisi Dinamis
                                sensorCard(
                                  icon: Icons.auto_graph,
                                  label: "Kapasitas Pakan",
                                  subtitle: "Food Level Detection",
                                  value: "${data!["jarak"]} cm",
                                  color: distInfo!["color"], // Warna berubah sesuai pakan
                                  statusText: distInfo["label"], // Label: Penuh, Setengah, dll
                                ),
                              ],
                            ),
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
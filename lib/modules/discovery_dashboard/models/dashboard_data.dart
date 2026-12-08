class DashboardData {
  final int totalLaporan;
  final int totalPorsi;
  final List<Map<String, dynamic>> statusVerifikasi;
  final List<Map<String, dynamic>> statusPenanganan;
  final List<Map<String, dynamic>> tindakLanjut;

  DashboardData({
    required this.totalLaporan,
    required this.totalPorsi,
    required this.statusVerifikasi,
    required this.statusPenanganan,
    required this.tindakLanjut,
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    return DashboardData(
      totalLaporan: json['total_laporan'] ?? 0,
      totalPorsi: json['total_porsi'] ?? 0,
      statusVerifikasi: List<Map<String, dynamic>>.from(
        json['status_verifikasi'] ?? [],
      ),
      statusPenanganan: List<Map<String, dynamic>>.from(
        json['status_penanganan'] ?? [],
      ),
      tindakLanjut: List<Map<String, dynamic>>.from(
        json['tindak_lanjut'] ?? [],
      ),
    );
  }
}

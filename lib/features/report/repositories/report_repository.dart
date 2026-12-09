import 'package:sentra/core/network/api_client.dart';
import 'package:sentra/core/network/endpoints.dart';
import 'package:sentra/features/report/models/report_model.dart';
import 'package:sentra/features/report/models/statistic_model.dart';

/// Hasil terstruktur dari endpoint `POST /api/track-report`.
class TrackingReportResult {
  final String idLaporan;
  final String status;
  final String? judul;
  final String? layananPjsrk;
  final String? layananLabel;
  final String? createdAt;
  final String? updatedAt;
  final bool isOwner;
  final LaporanModel? laporan;

  const TrackingReportResult({
    required this.idLaporan,
    required this.status,
    this.judul,
    this.layananPjsrk,
    this.layananLabel,
    this.createdAt,
    this.updatedAt,
    this.isOwner = false,
    this.laporan,
  });

  factory TrackingReportResult.fromResponse(
    Map<String, dynamic> data, {
    required String fallbackId,
  }) {
    final ringkasan =
        data['ringkasan'] is Map
            ? Map<String, dynamic>.from(data['ringkasan'] as Map)
            : const <String, dynamic>{};

    LaporanModel? detailModel;
    if (data['laporan'] is Map) {
      detailModel = LaporanModel.fromJson(
        Map<String, dynamic>.from(data['laporan'] as Map),
      );
    }

    return TrackingReportResult(
      idLaporan:
          ringkasan['id_laporan']?.toString() ??
          detailModel?.id ??
          fallbackId,
      status:
          data['status']?.toString() ??
          ringkasan['status']?.toString() ??
          detailModel?.status ??
          '',
      judul: ringkasan['judul']?.toString() ?? detailModel?.deskripsi,
      layananPjsrk:
          ringkasan['layanan_pjsrk']?.toString() ??
          (detailModel?.layanan.isNotEmpty == true
              ? detailModel!.layanan
              : null),
      layananLabel: ringkasan['layanan_label']?.toString(),
      createdAt: ringkasan['created_at']?.toString(),
      updatedAt: ringkasan['updated_at']?.toString(),
      isOwner: data['is_owner'] == true,
      laporan: detailModel,
    );
  }
}

class LaporanRepository {
  Future<List<LaporanModel>> getUserReports(int userId, {String? scope}) async {
    final response = await ApiClient.getRequest(
      '${Endpoints.userReports}/$userId',
      params: scope != null && scope.isNotEmpty ? {'scope': scope} : null,
    );
    final List<dynamic> data = (response.data['laporan'] as List?) ?? const [];
    return data
        .map((e) => LaporanModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<List<LaporanModel>> getUserReportsByCategory(
    int userId,
    String kategori, {
    String? scope,
  }) async {
    final response = await ApiClient.getRequest(
      '${Endpoints.userReportsByCategory}/$userId/$kategori',
      params: scope != null && scope.isNotEmpty ? {'scope': scope} : null,
    );
    final List<dynamic> data = (response.data['laporan'] as List?) ?? const [];
    return data
        .map((e) => LaporanModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  /// Mengirim laporan ke backend dan mengembalikan isi respons ({success, message, data}).
  Future<dynamic> postReport(Map<String, dynamic> laporanData) async {
    //! [LOGIC] Kirim JSON laporan PPA ke POST /api/post-report lewat ApiClient (otomatis bawa Bearer token).
    final response = await ApiClient.postRequest(
      Endpoints.postReport,
      laporanData,
    );
    return response.data;
  }

  Future<TrackingReportResult> trackingReport(
    String trackingCode, {
    String? scope,
  }) async {
    final normalizedCode = trackingCode.trim().toUpperCase();
    final response = await ApiClient.postRequest(Endpoints.trackReport, {
      'id_laporan': normalizedCode,
      if (scope != null && scope.isNotEmpty) 'scope': scope,
    });

    final raw = response.data;
    if (raw is Map) {
      return TrackingReportResult.fromResponse(
        Map<String, dynamic>.from(raw),
        fallbackId: normalizedCode,
      );
    }

    return TrackingReportResult(idLaporan: normalizedCode, status: '');
  }

  Future<StatistikModel> getReportStatistic() async {
    final response = await ApiClient.getRequest(Endpoints.reportStatistics);
    return StatistikModel.fromJson(response.data['data']);
  }
}

import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:sentra/features/report/views/pjsrk/data/indonesia_cities.dart';

/// WIDGET: LokasiAutocompleteField
/// Input lokasi dengan fitur Autocomplete Dropdown Rekomendasi:
/// - Memiliki header ikon berlatar belakang lembut seperti form PPPA.
/// - Saat user mengetik huruf (misal: "N"), dropdown rekomendasi muncul.
/// - Dua sumber rekomendasi:
///   1. Daftar lokal [kDaftarKotaDanLokasi] -> tampil instan & jadi cadangan
///      ketika perangkat sedang offline.
///   2. Mapbox Geocoding (sama seperti form Laporan Cepat PPPA) dengan
///      `types=address,place,locality,neighborhood` sehingga nama DESA /
///      KELURAHAN ikut terdeteksi, bukan hanya kota/kabupaten.
/// - Rekomendasi dapat DIKLIK secara responsif dan langsung mengisi field form.
/// ============================================================================

/// Satu baris rekomendasi lokasi pada dropdown.
class _LokasiSuggestion {
  /// Nama pendek yang ditampilkan sebagai judul baris (contoh: "Sukomoro").
  final String nama;

  /// Alamat lengkap yang diisikan ke field saat baris dipilih
  /// (contoh: "Sukomoro, Kabupaten Nganjuk, Jawa Timur, Indonesia").
  final String alamatLengkap;

  /// Penanda apakah data berasal dari Mapbox (desa/kelurahan/jalan) atau
  /// dari daftar lokal bawaan aplikasi.
  final bool dariMapbox;

  const _LokasiSuggestion({
    required this.nama,
    required this.alamatLengkap,
    this.dariMapbox = false,
  });
}

class LokasiAutocompleteField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String hintText;
  final IconData icon;
  final Color iconColor;
  final String? Function(String?)? validator;

  const LokasiAutocompleteField({
    super.key,
    required this.controller,
    this.label = "Lokasi",
    this.hintText = "Jalan,Desa,Kecamatan",
    this.icon = Icons.location_on_outlined,
    this.iconColor = Colors.red,
    this.validator,
  });

  @override
  State<LokasiAutocompleteField> createState() =>
      _LokasiAutocompleteFieldState();
}

class _LokasiAutocompleteFieldState extends State<LokasiAutocompleteField> {
  final FocusNode _focusNode = FocusNode();
  final Dio _dio = Dio();

  List<_LokasiSuggestion> _filteredSuggestions = [];
  bool _showDropdown = false;

  /// Status saat request rekomendasi (Mapbox) sedang berjalan.
  bool _sedangMemuat = false;

  /// Timer debounce agar request Mapbox tidak dikirim di setiap ketukan huruf.
  Timer? _debounce;

  /// Penanda agar listener tidak ikut terpicu saat teks field diisi otomatis
  /// dari pemilihan dropdown.
  bool _abaikanPerubahan = false;

  @override
  void initState() {
    super.initState();

    // Listener saat user mengetik untuk memfilter rekomendasi lokasi
    widget.controller.addListener(_onTextChanged);

    // Listener saat fokus berpindah dengan delay agar aksi klik di dropdown tetap tertangkap
    _focusNode.addListener(() {
      if (!_focusNode.hasFocus) {
        Future.delayed(const Duration(milliseconds: 200), () {
          if (mounted && !_focusNode.hasFocus) {
            setState(() {
              _showDropdown = false;
            });
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _dio.close();
    widget.controller.removeListener(_onTextChanged);
    _focusNode.dispose();
    super.dispose();
  }

  /// Menangani perubahan teks pada field lokasi.
  ///
  /// Alur:
  /// 1. Saring daftar lokal lebih dulu supaya rekomendasi langsung muncul.
  /// 2. Setelah jeda 350ms, minta rekomendasi Mapbox agar desa/kelurahan
  ///    ikut muncul dan menggantikan hasil lokal bila tersedia.
  void _onTextChanged() {
    if (_abaikanPerubahan) return;

    final query = widget.controller.text.trim();

    if (query.isEmpty) {
      _debounce?.cancel();
      if (_showDropdown || _filteredSuggestions.isNotEmpty) {
        setState(() {
          _filteredSuggestions = [];
          _showDropdown = false;
          _sedangMemuat = false;
        });
      }
      return;
    }

    // 1. Hasil instan dari daftar lokal (kota/kabupaten/kecamatan bawaan).
    final hasilLokal = kDaftarKotaDanLokasi
        .where((lokasi) => lokasi.toLowerCase().contains(query.toLowerCase()))
        .take(5)
        .map(
          (lokasi) => _LokasiSuggestion(
            nama: lokasi.split(',').first.trim(),
            alamatLengkap: lokasi,
          ),
        )
        .toList();

    setState(() {
      _filteredSuggestions = hasilLokal;
      // Dropdown hanya tampil jika sudah ada isi, supaya tidak muncul
      // kotak kosong selama menunggu respons Mapbox.
      _showDropdown = hasilLokal.isNotEmpty;
      _sedangMemuat = true;
    });

    // 2. Rekomendasi Mapbox (termasuk desa/kelurahan) setelah debounce.
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 350),
      () => _mintaRekomendasiMapbox(query),
    );
  }

  /// Merapikan alamat dari Mapbox, contoh:
  /// "Bagor Kulon, 64461, Bagor, Nganjuk, Jawa Timur, Indonesia"
  /// menjadi "Bagor Kulon, Bagor, Nganjuk, Jawa Timur, Indonesia".
  ///
  /// Bagian yang hanya berisi angka (kode pos) dibuang agar field lokasi
  /// lebih mudah dibaca pelapor.
  String _rapikanAlamat(String alamat) {
    return alamat
        .split(',')
        .map((bagian) => bagian.trim())
        .where(
          (bagian) => bagian.isNotEmpty && !RegExp(r'^\d+$').hasMatch(bagian),
        )
        .join(', ');
  }

  /// Mengambil rekomendasi alamat dari Mapbox Geocoding.
  ///
  /// `types` disamakan dengan form Laporan Cepat PPPA supaya perilakunya
  /// identik: `address` (jalan), `place` (kota/kabupaten), `locality`
  /// (kecamatan) dan `neighborhood` (desa/kelurahan).
  Future<void> _mintaRekomendasiMapbox(String query) async {
    List<_LokasiSuggestion> hasil = [];

    try {
      final String token = dotenv.env['MAPBOX_ACCESS_TOKEN'] ?? '';
      if (token.isNotEmpty) {
        final response = await _dio.get(
          'https://api.mapbox.com/geocoding/v5/mapbox.places/'
          '${Uri.encodeComponent(query)}.json',
          queryParameters: {
            'access_token': token,
            'country': 'id',
            'language': 'id',
            'types': 'address,place,locality,neighborhood',
            'autocomplete': true,
            'limit': 6,
          },
        );

        final features = (response.data['features'] as List?) ?? const [];
        hasil = features
            .map(
              (feature) => _LokasiSuggestion(
                nama: (feature['text'] ?? feature['place_name'] ?? '')
                    .toString(),
                alamatLengkap: _rapikanAlamat(
                  (feature['place_name'] ?? feature['text'] ?? '').toString(),
                ),
                dariMapbox: true,
              ),
            )
            .where((s) => s.alamatLengkap.isNotEmpty)
            .toList();
      }
    } catch (_) {
      // Gagal jaringan / token tidak tersedia: cukup gunakan hasil lokal
      // yang sudah tampil, tanpa mengganggu user dengan pesan error.
      hasil = const [];
    }

    if (!mounted) return;

    // Abaikan hasil yang sudah kedaluwarsa (user sudah mengetik lagi).
    if (widget.controller.text.trim() != query) return;

    setState(() {
      _sedangMemuat = false;
      if (hasil.isNotEmpty) {
        _filteredSuggestions = hasil;
        _showDropdown = true;
      } else if (_filteredSuggestions.isEmpty) {
        _showDropdown = false;
      }
    });
  }

  /// Memilih salah satu rekomendasi dari dropdown.
  void _selectSuggestion(_LokasiSuggestion suggestion) {
    // Tandai agar listener tidak memicu pencarian ulang saat teks diisi.
    _abaikanPerubahan = true;
    widget.controller.text = suggestion.alamatLengkap;
    widget.controller.selection = TextSelection.collapsed(
      offset: suggestion.alamatLengkap.length,
    );
    _abaikanPerubahan = false;

    _debounce?.cancel();
    setState(() {
      _showDropdown = false;
      _filteredSuggestions = [];
      _sedangMemuat = false;
    });

    _focusNode.unfocus(); // Tutup keyboard setelah memilih
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Label Teks + Ikon dengan Kotak Warna (Gaya PPPA)
        Padding(
          padding: const EdgeInsets.only(left: 2, bottom: 6),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: widget.iconColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(widget.icon, size: 15, color: widget.iconColor),
              ),
              const SizedBox(width: 8),
              Text(
                widget.label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade800,
                  fontFamily: 'Mulish',
                ),
              ),
              if (widget.validator != null)
                Padding(
                  padding: const EdgeInsets.only(left: 3),
                  child: Text(
                    "*",
                    style: TextStyle(
                      color: Colors.red.shade500,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
        ),

        // 2. Kotak Input Form
        TextFormField(
          controller: widget.controller,
          focusNode: _focusNode,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey.shade800,
            fontFamily: 'Mulish',
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            hintText: widget.hintText,
            hintStyle: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade400,
              fontFamily: 'Mulish',
            ),
            filled: true,
            fillColor: const Color(0xFFF9FAFB),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 15,
            ),
            // Prioritas ikon kanan: indikator loading -> tombol hapus -> ikon lokasi
            suffixIcon: _sedangMemuat
                ? Padding(
                    padding: const EdgeInsets.all(12),
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: widget.iconColor,
                      ),
                    ),
                  )
                : widget.controller.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear, size: 18, color: Colors.grey),
                    onPressed: () {
                      widget.controller.clear();
                      setState(() {
                        _showDropdown = false;
                      });
                    },
                  )
                : Icon(
                    Icons.location_on_outlined,
                    size: 20,
                    color: widget.iconColor.withOpacity(0.7),
                  ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300, width: 1.2),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade200, width: 1.2),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: widget.iconColor, width: 1.8),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.red.shade400, width: 1.2),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.red.shade400, width: 1.8),
            ),
            errorStyle: const TextStyle(
              fontSize: 11,
              fontFamily: 'Mulish',
              color: Colors.red,
            ),
          ),
          validator: widget.validator,
        ),

        // 3. Dropdown Menu Rekomendasi Lokasi (Dapat diklik responsif)
        if (_showDropdown)
          Container(
            margin: const EdgeInsets.only(top: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Material(
                color: Colors.white,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: _filteredSuggestions.map((saran) {
                    return Listener(
                      // Listener onPointerDown memastikan klik tertangkap instan sebelum fokus tertutup
                      onPointerDown: (_) => _selectSuggestion(saran),
                      child: InkWell(
                        onTap: () => _selectSuggestion(saran),
                        splashColor: const Color(0xFF2E7D5B).withOpacity(0.12),
                        highlightColor: const Color(0xFF2E7D5B).withOpacity(
                          0.06,
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: const BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                color: Color(0xFFF1F5F9),
                                width: 1,
                              ),
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE8F8F0),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                // Ikon berbeda untuk hasil Mapbox (desa/kelurahan/jalan)
                                // dan daftar lokal (kota/kecamatan).
                                child: Icon(
                                  saran.dariMapbox
                                      ? Icons.holiday_village_rounded
                                      : Icons.location_city_rounded,
                                  size: 16,
                                  color: const Color(0xFF2E7D5B),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      saran.nama,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: Color(0xFF1E293B),
                                        fontFamily: 'Mulish',
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    // Alamat lengkap (desa/kelurahan -> kecamatan -> kota)
                                    if (saran.alamatLengkap != saran.nama)
                                      Padding(
                                        padding: const EdgeInsets.only(top: 2),
                                        child: Text(
                                          saran.alamatLengkap,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: Color(0xFF64748B),
                                            fontFamily: 'Mulish',
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right_rounded,
                                size: 18,
                                color: Color(0xFF94A3B8),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

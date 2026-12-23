/// Semua string konstan yang digunakan di seluruh aplikasi.
/// Memudahkan localization di masa depan.
class AppStrings {
  AppStrings._();

  // === APP INFO ===
  static const String appName = 'PetMed AI';
  static const String appTagline = 'Deteksi Penyakit Hewan Peliharaan';
  static const String appVersion = 'v1.0.0';
  static const String appDescription =
      'Deteksi dini penyakit kucing & anjing menggunakan kecerdasan buatan';

  // === HOME SCREEN ===
  static const String homeTitle = 'PetMed AI';
  static const String homeSubtitle =
      'Pilih metode untuk mendeteksi penyakit hewan peliharaan Anda';
  static const String btnOpenCamera = 'Buka Kamera';
  static const String btnCameraSubtitle = 'Foto langsung & deteksi real-time';
  static const String btnOpenGallery = 'Unggah dari Galeri';
  static const String btnGallerySubtitle = 'Pilih foto dari penyimpanan';
  static const String featuredTitle = 'Penyakit yang Dapat Dideteksi';
  static const String statsDetections = 'Deteksi';
  static const String statsAccuracy = 'Akurasi';
  static const String statsDiseases = 'Penyakit';
  static const String howToUseTitle = 'Cara Penggunaan';

  // === DETECTION SCREEN ===
  static const String detectionTitle = 'Deteksi Penyakit';
  static const String analyzing = 'Menganalisis gambar...';
  static const String analyzingSubtitle =
      'Model AI sedang memproses gambar Anda';
  static const String btnAnalyze = 'Mulai Deteksi';
  static const String btnRetake = 'Ambil Ulang';
  static const String btnSelectAnother = 'Pilih Gambar Lain';
  static const String imagePreviewTitle = 'Pratinjau Gambar';
  static const String tapToChange = 'Ketuk untuk mengganti gambar';

  // === RESULT SCREEN ===
  static const String resultTitle = 'Hasil Deteksi';
  static const String resultFound = 'Penyakit Terdeteksi';
  static const String resultHealthy = 'Tidak Ada Penyakit Terdeteksi';
  static const String resultHealthyDesc =
      'Hewan peliharaan Anda terlihat sehat! Tetap jaga kesehatan dengan pemeriksaan rutin ke dokter hewan.';
  static const String confidenceLabel = 'Tingkat Keyakinan';
  static const String animalTypeLabel = 'Jenis Hewan';
  static const String descriptionLabel = 'Deskripsi Penyakit';
  static const String treatmentLabel = 'Saran Penanganan';
  static const String symptomsLabel = 'Gejala Umum';
  static const String btnDetectAgain = 'Deteksi Lagi';
  static const String btnShareResult = 'Bagikan Hasil';
  static const String btnSaveResult = 'Simpan Hasil';
  static const String disclaimerTitle = 'Perhatian';
  static const String disclaimerText =
      'Hasil deteksi ini hanya sebagai referensi awal. Konsultasikan dengan dokter hewan untuk diagnosis dan penanganan yang tepat.';
  static const String detectedAt = 'Dideteksi pada';

  // === VALIDATION / WARNING ===
  static const String warningTitle = 'Gambar Tidak Cocok';
  static const String warningMessage =
      'Gambar tidak cocok untuk dideteksi. Pastikan objek adalah kucing atau anjing dengan pencahayaan yang cukup.';
  static const String warningTip =
      'Tips: Foto wajah atau bagian tubuh hewan dengan jelas dan hindari gambar yang buram.';
  static const String warningBtnRetry = 'Coba Lagi';

  // Alasan penolakan spesifik
  static const String warningReasonHuman =
      'Gambar tampak mengandung manusia, bukan hewan peliharaan.';
  static const String warningReasonScenery =
      'Gambar tampak berupa pemandangan, bukan foto hewan.';
  static const String warningReasonObject =
      'Gambar tampak berupa benda mati, bukan hewan peliharaan.';
  static const String warningReasonDark =
      'Gambar terlalu gelap. Gunakan pencahayaan yang lebih baik.';
  static const String warningReasonBright =
      'Gambar terlalu terang. Hindari cahaya langsung ke kamera.';
  static const String warningReasonFlat =
      'Gambar tampak polos atau berwarna solid. Upload foto hewan yang nyata.';
  static const String warningBtnCancel = 'Batal';

  // === LOADING ===
  static const String loadingModel = 'Memuat model AI...';
  static const String loadingImage = 'Memproses gambar...';
  static const String loadingDetection = 'Mendeteksi penyakit...';
  static const String loadingResult = 'Menyiapkan hasil...';

  // === ERROR ===
  static const String errorGeneral = 'Terjadi kesalahan. Silakan coba lagi.';
  static const String errorCamera = 'Tidak dapat mengakses kamera.';
  static const String errorGallery = 'Tidak dapat mengakses galeri.';
  static const String errorPermission =
      'Izin akses diperlukan untuk menggunakan fitur ini.';
  static const String errorNetwork =
      'Koneksi jaringan bermasalah. Periksa koneksi Anda.';
  static const String errorModelLoad = 'Gagal memuat model AI.';
  static const String errorInference = 'Gagal memproses gambar.';
  static const String errorNoImage = 'Tidak ada gambar yang dipilih.';

  // === PERMISSION ===
  static const String permissionCameraTitle = 'Izin Kamera';
  static const String permissionCameraMessage =
      'Aplikasi memerlukan akses kamera untuk mengambil foto hewan peliharaan Anda.';
  static const String permissionGalleryTitle = 'Izin Galeri';
  static const String permissionGalleryMessage =
      'Aplikasi memerlukan akses galeri untuk memilih foto hewan peliharaan Anda.';
  static const String permissionBtnAllow = 'Izinkan';
  static const String permissionBtnDeny = 'Tolak';
  static const String permissionBtnSettings = 'Buka Pengaturan';

  // === HISTORY ===
  static const String historyTitle = 'Riwayat Deteksi';
  static const String historyEmpty = 'Belum ada riwayat deteksi';
  static const String historyEmptyDesc =
      'Mulai deteksi penyakit hewan peliharaan Anda untuk melihat riwayat di sini.';

  // === ABOUT ===
  static const String aboutTitle = 'Tentang Aplikasi';

  // === ANIMAL TYPES ===
  static const String cat = 'Kucing';
  static const String dog = 'Anjing';
  static const String unknown = 'Tidak Diketahui';
}

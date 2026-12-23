import '../../domain/entities/disease_info.dart';

/// Data lengkap 22 kelas penyakit sesuai dataset.
/// Setiap entri berisi: nama, jenis hewan, deskripsi, gejala, saran penanganan,
/// tingkat keparahan, dan warna badge.
class DiseaseData {
  DiseaseData._();

  /// Mapping dari label kelas model ke informasi penyakit lengkap.
  /// Key harus sesuai dengan output label model AI Anda (case-insensitive matching).
  static final Map<String, DiseaseInfo> diseaseMap = {
    // =====================================================================
    // KUCING
    // =====================================================================
    'dental disease in cat': DiseaseInfo(
      id: 'dental_disease_cat',
      name: 'Dental Disease',
      nameId: 'Penyakit Gigi & Mulut',
      animalType: AnimalType.cat,
      severity: DiseaseSeverity.moderate,
      description:
          'Penyakit gigi pada kucing mencakup radang gusi (gingivitis), plak, dan karang gigi. '
          'Kondisi ini dapat menyebabkan rasa sakit saat makan dan infeksi sekunder.',
      symptoms: [
        'Nafas berbau tidak sedap',
        'Gusi merah atau bengkak',
        'Air liur berlebihan',
        'Kesulitan makan atau mengunyah',
        'Penurunan nafsu makan',
        'Gigi berwarna kekuningan atau kecoklatan',
      ],
      treatments: [
        'Bawa ke dokter hewan untuk pembersihan gigi profesional',
        'Sikat gigi kucing secara rutin dengan pasta gigi khusus hewan',
        'Berikan makanan yang dirancang untuk kesehatan gigi',
        'Hindari memberikan makanan terlalu lunak setiap hari',
        'Lakukan pemeriksaan gigi setiap 6 bulan sekali',
      ],
      firstAid:
          'Hindari makanan keras sementara waktu. Berikan makanan lunak dan pastikan kucing tetap terhidrasi.',
    ),

    'ear mites in cat': DiseaseInfo(
      id: 'ear_mites_cat',
      name: 'Ear Mites',
      nameId: 'Tungau Telinga',
      animalType: AnimalType.cat,
      severity: DiseaseSeverity.moderate,
      description:
          'Tungau telinga (Otodectes cynotis) adalah parasit kecil yang hidup di saluran telinga kucing. '
          'Sangat menular ke hewan peliharaan lain namun jarang ke manusia.',
      symptoms: [
        'Menggaruk telinga secara berlebihan',
        'Menggelengkan kepala terus-menerus',
        'Kotoran hitam seperti bubuk kopi di telinga',
        'Telinga berbau tidak sedap',
        'Kulit di sekitar telinga menjadi kemerahan',
        'Luka lecet di sekitar telinga akibat garukan',
      ],
      treatments: [
        'Kunjungi dokter hewan untuk konfirmasi diagnosis',
        'Gunakan obat tetes telinga anti-tungau sesuai resep dokter',
        'Bersihkan telinga dengan larutan pembersih telinga hewan',
        'Isolasi dari hewan peliharaan lain untuk mencegah penularan',
        'Obati semua hewan peliharaan di rumah secara bersamaan',
      ],
      firstAid:
          'Jangan membersihkan telinga terlalu dalam. Cegah kucing menggaruk dengan e-collar jika diperlukan.',
    ),

    'eye infection in cat': DiseaseInfo(
      id: 'eye_infection_cat',
      name: 'Eye Infection',
      nameId: 'Infeksi Mata (Konjungtivitis)',
      animalType: AnimalType.cat,
      severity: DiseaseSeverity.moderate,
      description:
          'Infeksi mata pada kucing umumnya disebabkan oleh bakteri (Chlamydophila felis), '
          'virus (Feline Herpesvirus), atau alergi. Konjungtivitis adalah kondisi yang paling umum.',
      symptoms: [
        'Mata berair atau mengeluarkan cairan',
        'Cairan berwarna kuning atau hijau di sudut mata',
        'Kelopak mata bengkak atau merah',
        'Kucing sering mengedipkan mata',
        'Mata terlihat tertutup sebagian',
        'Sensitif terhadap cahaya',
      ],
      treatments: [
        'Periksakan ke dokter hewan untuk menentukan penyebab infeksi',
        'Gunakan obat tetes mata antibiotik sesuai resep dokter',
        'Bersihkan area sekitar mata dengan kapas basah steril',
        'Jaga area tidur kucing tetap bersih',
        'Jangan menggunakan obat tetes mata manusia',
      ],
      firstAid:
          'Bersihkan kotoran mata dengan kapas steril yang dibasahi air hangat. Usap dari sudut dalam ke luar.',
    ),

    'feline leukemia': DiseaseInfo(
      id: 'feline_leukemia',
      name: 'Feline Leukemia',
      nameId: 'Leukemia Kucing (FeLV)',
      animalType: AnimalType.cat,
      severity: DiseaseSeverity.severe,
      description:
          'Feline Leukemia Virus (FeLV) adalah retrovirus yang menyerang sistem imun kucing. '
          'Merupakan salah satu penyakit paling serius dan tidak dapat disembuhkan sepenuhnya.',
      symptoms: [
        'Penurunan berat badan drastis',
        'Lesu dan tidak berenergi',
        'Pucat pada gusi dan membrane mukosa',
        'Pembengkakan kelenjar getah bening',
        'Infeksi berulang yang tidak kunjung sembuh',
        'Diare dan muntah kronis',
        'Bulu kusam dan rontok',
      ],
      treatments: [
        'Segera bawa ke dokter hewan untuk diagnosis konfirmasi (tes darah)',
        'Tidak ada obat yang dapat menyembuhkan FeLV sepenuhnya',
        'Terapi suportif untuk meningkatkan kualitas hidup',
        'Isolasi dari kucing lain yang belum terinfeksi',
        'Vaksinasi FeLV untuk kucing yang belum terinfeksi',
        'Pemantauan rutin setiap 3-6 bulan',
      ],
      firstAid:
          'Isolasi kucing dari hewan lain segera. Ini adalah kondisi darurat — hubungi dokter hewan secepatnya.',
    ),

    'feline panleukopenia': DiseaseInfo(
      id: 'feline_panleukopenia',
      name: 'Feline Panleukopenia',
      nameId: 'Panleukopenia Kucing (Distemper)',
      animalType: AnimalType.cat,
      severity: DiseaseSeverity.severe,
      description:
          'Disebabkan oleh Feline Parvovirus, panleukopenia sangat menular dan berbahaya terutama '
          'pada anak kucing. Menyerang sumsum tulang dan saluran pencernaan.',
      symptoms: [
        'Muntah parah dan diare berdarah',
        'Demam tinggi kemudian suhu tubuh turun drastis',
        'Dehidrasi berat',
        'Lesu dan tidak mau makan',
        'Nyeri saat dipegang di area perut',
        'Bulu sangat kusam',
      ],
      treatments: [
        'DARURAT — segera ke dokter hewan terdekat',
        'Terapi cairan intravena untuk mengatasi dehidrasi',
        'Antibiotik untuk mencegah infeksi sekunder',
        'Antiemetik untuk mengurangi muntah',
        'Nutrisi pendukung melalui selang makan jika diperlukan',
        'Vaksinasi FVRCP untuk pencegahan',
      ],
      firstAid:
          'INI DARURAT MEDIS. Bawa kucing ke dokter hewan segera. Jangan berikan makanan/minuman apapun.',
    ),

    'fungal infection in cat': DiseaseInfo(
      id: 'fungal_infection_cat',
      name: 'Fungal Infection',
      nameId: 'Infeksi Jamur',
      animalType: AnimalType.cat,
      severity: DiseaseSeverity.moderate,
      description:
          'Infeksi jamur pada kucing dapat disebabkan oleh berbagai spesies, termasuk Aspergillus, '
          'Cryptococcus, dan Sporothrix. Dapat menyerang kulit, saluran napas, atau organ dalam.',
      symptoms: [
        'Lesi kulit berbentuk bulat atau tidak teratur',
        'Rambut rontok di area terinfeksi',
        'Kulit bersisik atau berkerak',
        'Gatal yang berlebihan',
        'Bersin-bersin atau discharge hidung (infeksi pernapasan)',
        'Luka yang tidak kunjung sembuh',
      ],
      treatments: [
        'Periksakan ke dokter hewan untuk kultur jamur',
        'Obat antijamur oral sesuai resep (Itraconazole, Fluconazole)',
        'Sampo atau salep antijamur untuk infeksi kulit',
        'Jaga area infeksi tetap bersih dan kering',
        'Cuci tangan setelah menangani kucing (beberapa spesies dapat menular ke manusia)',
      ],
      firstAid:
          'Jaga area yang terinfeksi tetap bersih dan kering. Gunakan sarung tangan saat menangani kucing.',
    ),

    'ringworm in cat': DiseaseInfo(
      id: 'ringworm_cat',
      name: 'Ringworm',
      nameId: 'Kurap (Dermatofitosis)',
      animalType: AnimalType.cat,
      severity: DiseaseSeverity.mild,
      description:
          'Kurap bukan disebabkan oleh cacing, melainkan infeksi jamur (Microsporum canis). '
          'Sangat menular ke hewan lain dan manusia. Umum pada anak kucing.',
      symptoms: [
        'Bercak melingkar dengan rambut rontok di tengah',
        'Kulit bersisik dan gatal',
        'Area yang botak biasanya di kepala, telinga, dan kaki',
        'Kuku rapuh dan berbentuk tidak normal',
        'Kulit menebal atau kemerahan',
      ],
      treatments: [
        'Konsultasikan dengan dokter hewan untuk diagnosis pasti',
        'Obat antijamur oral (Griseofulvin, Itraconazole) selama 4-8 minggu',
        'Sampo antijamur 2x seminggu',
        'Bersihkan dan disinfeksi lingkungan secara menyeluruh',
        'Isolasi dari hewan dan manusia lain',
        'Cuci tempat tidur dan peralatan kucing secara rutin',
      ],
      firstAid:
          'Isolasi kucing segera. Cuci tangan setelah menyentuh. Bersihkan area yang sering disentuh kucing.',
    ),

    'scabies in cat': DiseaseInfo(
      id: 'scabies_cat',
      name: 'Scabies',
      nameId: 'Scabies (Kudis)',
      animalType: AnimalType.cat,
      severity: DiseaseSeverity.moderate,
      description:
          'Scabies pada kucing disebabkan oleh tungau Notoedres cati yang menggali ke dalam kulit. '
          'Menyebabkan gatal yang ekstrem dan sangat menular.',
      symptoms: [
        'Gatal yang sangat parah, terutama di malam hari',
        'Bercak merah, berkerak di wajah, telinga, dan leher',
        'Rambut rontok di area yang terkena',
        'Kulit menebal dan berkerut',
        'Luka garukan yang bisa menyebabkan infeksi sekunder',
      ],
      treatments: [
        'Segera ke dokter hewan untuk diagnosis dan pengobatan',
        'Obat anti-parasit (Ivermectin, Selamectin) sesuai resep',
        'Mandi dengan sampo khusus anti-tungau',
        'Obati semua hewan peliharaan di rumah',
        'Cuci semua tempat tidur dan kain dengan air panas',
        'Vakum seluruh area rumah',
      ],
      firstAid:
          'Gunakan sarung tangan saat menangani. Tungau scabies kucing bisa sementara menular ke manusia.',
    ),

    'skin allergy in cat': DiseaseInfo(
      id: 'skin_allergy_cat',
      name: 'Skin Allergy',
      nameId: 'Alergi Kulit',
      animalType: AnimalType.cat,
      severity: DiseaseSeverity.mild,
      description:
          'Alergi kulit pada kucing bisa dipicu oleh makanan, lingkungan (serbuk sari, debu), '
          'atau gigitan kutu. Kondisi kronis yang perlu manajemen jangka panjang.',
      symptoms: [
        'Gatal berlebihan di sekujur tubuh',
        'Kulit kemerahan atau ruam',
        'Rambut rontok akibat digaruk atau dijilat berlebihan',
        'Luka di leher, kepala, atau tubuh',
        'Bersin dan mata berair',
        'Muntah atau diare (alergi makanan)',
      ],
      treatments: [
        'Identifikasi dan eliminasi alergen dengan bantuan dokter hewan',
        'Tes alergi untuk menentukan penyebab pasti',
        'Antihistamin atau kortikosteroid sesuai resep dokter',
        'Diet eliminasi selama 8-12 minggu (alergi makanan)',
        'Kontrol kutu secara rutin (alergi kutu)',
        'Omega-3 supplement untuk kesehatan kulit',
      ],
      firstAid:
          'Cegah kucing menggaruk. Bersihkan area yang gatal dengan air dingin. Hindari sabun kimia keras.',
    ),

    'urinary tract infection in cat': DiseaseInfo(
      id: 'uti_cat',
      name: 'Urinary Tract Infection',
      nameId: 'Infeksi Saluran Kemih',
      animalType: AnimalType.cat,
      severity: DiseaseSeverity.moderate,
      description:
          'Infeksi saluran kemih (ISK) pada kucing sering disebabkan oleh bakteri, kristal urin, '
          'atau penyumbatan. Pada kucing jantan bisa mengancam jiwa jika tidak ditangani.',
      symptoms: [
        'Sering ke kotak pasir tapi sedikit urin yang keluar',
        'Urin berwarna merah atau keruh',
        'Mengerang saat buang air kecil',
        'Menjilat area genital berlebihan',
        'Tidak mau makan dan lesu',
        'Muntah (tanda penyumbatan serius)',
      ],
      treatments: [
        'SEGERA ke dokter hewan jika kucing tidak bisa buang air kecil sama sekali',
        'Antibiotik untuk infeksi bakteri (Amoxicillin, Enrofloxacin)',
        'Perbanyak asupan air (gunakan air mancur kucing)',
        'Ganti ke makanan basah atau makanan khusus saluran kemih',
        'Pastikan kotak pasir selalu bersih',
        'Kurangi stres pada kucing',
      ],
      firstAid:
          'Jika kucing sama sekali tidak bisa buang air kecil selama >4 jam, ini adalah DARURAT MEDIS.',
    ),

    'worm infection in cat': DiseaseInfo(
      id: 'worm_infection_cat',
      name: 'Worm Infection',
      nameId: 'Infeksi Cacing',
      animalType: AnimalType.cat,
      severity: DiseaseSeverity.moderate,
      description:
          'Infeksi cacing pada kucing meliputi cacing gelang, cacing pita, cacing tambang, '
          'dan cacing jantung. Bisa ditularkan ke manusia (zoonosis).',
      symptoms: [
        'Perut kembung dan membuncit (terutama anak kucing)',
        'Diare atau feses berdarah',
        'Penurunan berat badan meski nafsu makan baik',
        'Bulu kusam',
        'Terlihat butiran putih kecil di sekitar anus (cacing pita)',
        'Batuk kronis (cacing jantung)',
        'Kucing mengesekkan pantat ke lantai',
      ],
      treatments: [
        'Kunjungi dokter hewan untuk pemeriksaan feses',
        'Obat cacing (Pyrantel, Praziquantel, Fenbendazole) sesuai jenis cacing',
        'Pencegahan rutin setiap 3 bulan',
        'Jaga kebersihan kotak pasir dan lingkungan',
        'Cegah kucing berburu atau memakan mangsa liar',
        'Cuci tangan setelah menangani kucing',
      ],
      firstAid:
          'Jaga kebersihan lingkungan. Cuci tangan setelah menyentuh kucing atau kotoran.',
    ),

    // =====================================================================
    // ANJING
    // =====================================================================
    'dental disease in dog': DiseaseInfo(
      id: 'dental_disease_dog',
      name: 'Dental Disease',
      nameId: 'Penyakit Gigi & Mulut',
      animalType: AnimalType.dog,
      severity: DiseaseSeverity.moderate,
      description:
          'Penyakit periodontal adalah masalah gigi paling umum pada anjing. '
          'Jika tidak ditangani, infeksi dapat menyebar ke organ vital seperti jantung dan ginjal.',
      symptoms: [
        'Nafas sangat berbau (halitosis)',
        'Gusi merah, bengkak, atau berdarah',
        'Gigi berwarna kuning/coklat',
        'Kesulitan mengunyah makanan keras',
        'Air liur berlebihan',
        'Menolak saat area mulut disentuh',
      ],
      treatments: [
        'Bersihkan gigi anjing 2-3x seminggu dengan pasta gigi khusus anjing',
        'Berikan dental chew untuk membantu membersihkan plak',
        'Scaling gigi oleh dokter hewan setiap tahun',
        'Pemeriksaan mulut rutin',
        'Gunakan additive air minum yang membantu kesehatan gigi',
      ],
      firstAid:
          'Berikan makanan lunak sementara. Hindari mainan keras yang dapat memperparah kondisi gigi.',
    ),

    'distemper in dog': DiseaseInfo(
      id: 'distemper_dog',
      name: 'Distemper',
      nameId: 'Distemper (Canine Distemper)',
      animalType: AnimalType.dog,
      severity: DiseaseSeverity.severe,
      description:
          'Distemper anjing adalah penyakit virus yang sangat menular dan mematikan. '
          'Menyerang sistem pernapasan, pencernaan, dan saraf. Tidak ada obat spesifik.',
      symptoms: [
        'Demam tinggi (39-41°C)',
        'Cairan hidung dan mata berwarna kuning/hijau',
        'Batuk keras dan sesak napas',
        'Muntah dan diare',
        'Kehilangan nafsu makan',
        'Kejang atau tremor (stadium lanjut)',
        'Pengerasan telapak kaki (hardpad)',
      ],
      treatments: [
        'DARURAT — segera ke dokter hewan',
        'Tidak ada antivirus spesifik — terapi suportif',
        'Antibiotik untuk cegah infeksi sekunder',
        'Terapi cairan intravena untuk dehidrasi',
        'Antikonvulsan untuk kejang',
        'Vaksinasi DHPPi untuk pencegahan (SANGAT direkomendasikan)',
        'Isolasi ketat dari anjing lain',
      ],
      firstAid:
          'INI DARURAT. Isolasi anjing segera dari hewan lain. Bawa ke dokter hewan secepat mungkin.',
    ),

    'eye infection in dog': DiseaseInfo(
      id: 'eye_infection_dog',
      name: 'Eye Infection',
      nameId: 'Infeksi Mata',
      animalType: AnimalType.dog,
      severity: DiseaseSeverity.moderate,
      description:
          'Infeksi mata pada anjing bisa berupa konjungtivitis, keratitis, atau uveitis. '
          'Penyebabnya beragam: bakteri, virus, alergi, atau trauma fisik.',
      symptoms: [
        'Mata berair atau belekan',
        'Cairan kental kuning/hijau di sudut mata',
        'Mata merah dan bengkak',
        'Anjing sering mengucek mata dengan kaki',
        'Kelopak mata menempel satu sama lain',
        'Sensitif terhadap cahaya',
      ],
      treatments: [
        'Periksakan ke dokter hewan untuk diagnosis',
        'Obat tetes mata antibiotik atau antivirus sesuai penyebab',
        'Bersihkan dengan kapas steril basah setiap hari',
        'Pasang e-collar untuk mencegah mengucek mata',
        'Jangan gunakan obat tetes mata manusia',
        'Kompres hangat untuk melunakkan cairan yang mengeras',
      ],
      firstAid:
          'Bersihkan area mata dengan kapas steril dan air hangat. Cegah anjing mengucek dengan e-collar.',
    ),

    'fungal infection in dog': DiseaseInfo(
      id: 'fungal_infection_dog',
      name: 'Fungal Infection',
      nameId: 'Infeksi Jamur',
      animalType: AnimalType.dog,
      severity: DiseaseSeverity.moderate,
      description:
          'Infeksi jamur pada anjing termasuk blastomycosis, histoplasmosis, dan aspergillosis. '
          'Bisa menyerang kulit, paru-paru, atau sistem saraf.',
      symptoms: [
        'Lesi kulit yang tidak kunjung sembuh',
        'Batuk kronis dan sesak napas',
        'Penurunan berat badan',
        'Demam yang tidak diketahui penyebabnya',
        'Pembengkakan kelenjar getah bening',
        'Keluarnya cairan dari hidung',
      ],
      treatments: [
        'Diagnosis laboratorium oleh dokter hewan',
        'Antijamur oral jangka panjang (Itraconazole, Fluconazole)',
        'Monitoring fungsi hati selama pengobatan',
        'Jaga anjing di lingkungan yang bersih dan kering',
        'Hindari area dengan tanah yang lembap atau berjamur',
      ],
      firstAid:
          'Jaga area lesi tetap bersih. Gunakan sarung tangan saat menangani. Bawa ke dokter hewan.',
    ),

    'hot spots in dog': DiseaseInfo(
      id: 'hot_spots_dog',
      name: 'Hot Spots',
      nameId: 'Dermatitis Lembap Akut (Hot Spot)',
      animalType: AnimalType.dog,
      severity: DiseaseSeverity.mild,
      description:
          'Hot spot adalah area peradangan kulit yang terlokalisir dan terasa panas. '
          'Sering dipicu oleh alergi, gigitan serangga, atau bulu yang lembap.',
      symptoms: [
        'Area kulit merah, lembap, dan berbau',
        'Rambut rontok di area tertentu',
        'Anjing menggaruk, menjilat, atau menggigit area tersebut',
        'Luka terbuka yang basah',
        'Area yang terkena terasa lebih hangat dari sekitarnya',
        'Cairan atau nanah dari luka',
      ],
      treatments: [
        'Cukur rambut di sekitar area hot spot',
        'Bersihkan dengan antiseptik ringan',
        'Obat antiinflamasi dan antibiotik topikal',
        'E-collar untuk mencegah menjilat/menggaruk',
        'Cari dan atasi penyebab dasar (alergi, kutu, dll)',
        'Jaga area tetap kering dan bersih',
      ],
      firstAid:
          'Cukur rambut di sekitar area. Bersihkan dengan larutan antiseptik ringan dan keringkan dengan baik.',
    ),

    'kennel cough in dog': DiseaseInfo(
      id: 'kennel_cough_dog',
      name: 'Kennel Cough',
      nameId: 'Batuk Kennel (Tracheobronchitis)',
      animalType: AnimalType.dog,
      severity: DiseaseSeverity.mild,
      description:
          'Kennel cough adalah infeksi saluran pernapasan yang sangat menular. '
          'Biasanya disebabkan oleh kombinasi Bordetella bronchiseptica dan virus canine parainfluenza.',
      symptoms: [
        'Batuk keras seperti suara angsa berteriak',
        'Batuk diikuti rasa hendak muntah',
        'Hidung berair',
        'Bersin-bersin',
        'Lesu ringan',
        'Nafsu makan normal (biasanya)',
      ],
      treatments: [
        'Istirahat total dan hindari aktivitas berat',
        'Jauhkan dari anjing lain selama 2-3 minggu',
        'Antibiotik jika ada komplikasi bakteri (Doxycycline)',
        'Antitusif untuk mengurangi batuk',
        'Pastikan kelembapan udara yang cukup',
        'Vaksinasi Bordetella untuk pencegahan',
      ],
      firstAid:
          'Isolasi dari anjing lain segera. Pastikan anjing cukup istirahat dan terhidrasi dengan baik.',
    ),

    'mange in dog': DiseaseInfo(
      id: 'mange_dog',
      name: 'Mange',
      nameId: 'Mange (Kudis Anjing)',
      animalType: AnimalType.dog,
      severity: DiseaseSeverity.moderate,
      description:
          'Mange pada anjing disebabkan oleh tungau Demodex canis (demodectik) atau '
          'Sarcoptes scabiei (sarkoptik). Keduanya menyebabkan gatal parah dan kerontokan bulu.',
      symptoms: [
        'Kerontokan bulu yang parah (alopecia)',
        'Kulit menebal, berkerak, dan kehitaman',
        'Gatal ekstrem (sarkoptik)',
        'Bau tidak sedap dari kulit',
        'Luka dan infeksi sekunder',
        'Benjolan kecil berisi cairan di kulit',
      ],
      treatments: [
        'Bawa ke dokter hewan untuk skin scraping test',
        'Medikasi anti-parasit sesuai jenis mange (Ivermectin, Amitraz)',
        'Mandi dengan sampo obat (Benzoyl peroxide)',
        'Antibiotik jika ada infeksi sekunder',
        'Peningkatan nutrisi dan imun untuk mange demodetik',
        'Obati seluruh hewan peliharaan untuk sarkoptik',
      ],
      firstAid:
          'Gunakan sarung tangan. Mange sarkoptik dapat menular ke manusia. Isolasi anjing segera.',
    ),

    'parvovirus in dog': DiseaseInfo(
      id: 'parvovirus_dog',
      name: 'Parvovirus',
      nameId: 'Parvovirus Anjing (CPV)',
      animalType: AnimalType.dog,
      severity: DiseaseSeverity.severe,
      description:
          'Parvovirus anjing adalah salah satu penyakit paling mematikan, terutama pada anak anjing. '
          'Menyerang sel-sel yang membelah cepat di saluran cerna dan sumsum tulang.',
      symptoms: [
        'Diare berdarah yang sangat parah',
        'Muntah tak terkendali',
        'Dehidrasi ekstrem',
        'Letargi berat',
        'Demam tinggi atau suhu di bawah normal',
        'Nyeri abdomen',
        'Bau yang sangat menyengat dari feses',
      ],
      treatments: [
        'DARURAT MEDIS — angka kematian 91% tanpa pengobatan',
        'Rawat inap di klinik hewan dengan terapi cairan intravena',
        'Antibiotik intensif untuk infeksi sekunder',
        'Antiemetik dan antidiare',
        'Plasma atau transfusi darah jika perlu',
        'Vaksinasi DHPPi WAJIB untuk pencegahan',
      ],
      firstAid:
          'INI DARURAT JIWA. Bawa ke dokter hewan atau klinik hewan 24 jam SEKARANG JUGA.',
    ),

    'skin allergy in dog': DiseaseInfo(
      id: 'skin_allergy_dog',
      name: 'Skin Allergy',
      nameId: 'Alergi Kulit (Atopi)',
      animalType: AnimalType.dog,
      severity: DiseaseSeverity.mild,
      description:
          'Dermatitis atopik adalah alergi lingkungan pada anjing yang bersifat genetik. '
          'Dipicu oleh serbuk sari, debu, jamur, atau makanan tertentu.',
      symptoms: [
        'Gatal parah di kaki, wajah, perut, dan lipatan kulit',
        'Kulit kemerahan dan meradang',
        'Kulit menebal dan berwarna lebih gelap (likenifikasi)',
        'Bau tidak sedap dari kulit',
        'Infeksi telinga berulang',
        'Mata berair',
      ],
      treatments: [
        'Identifikasi alergen melalui tes alergi oleh dokter hewan',
        'Imunoterapi alergen (jangka panjang)',
        'Apoquel atau Cytopoint (obat anti-gatal modern)',
        'Mandi reguler dengan sampo hypoallergenic',
        'Suplemen omega-3 dan omega-6',
        'Diet hipoalergenik jika dicurigai alergi makanan',
      ],
      firstAid:
          'Mandi dengan air dingin untuk meredakan gatal. Hindari sabun yang keras. Pasang e-collar.',
    ),

    'tick infestation in dog': DiseaseInfo(
      id: 'tick_infestation_dog',
      name: 'Tick Infestation',
      nameId: 'Infestasi Kutu Keras (Caplak)',
      animalType: AnimalType.dog,
      severity: DiseaseSeverity.moderate,
      description:
          'Caplak (tick) adalah parasit eksternal yang menghisap darah dan dapat menularkan '
          'berbagai penyakit berbahaya seperti ehrlichiosis, babesiosis, dan Lyme disease.',
      symptoms: [
        'Caplak terlihat menempel di kulit (terutama leher, telinga, sela jari)',
        'Gatal di area tertentu',
        'Demam dan lesu (jika ada infeksi penyakit)',
        'Kehilangan nafsu makan',
        'Anemia (kulit pucat, gusi putih) pada infestasi parah',
        'Kelumpuhan tungkai (tick paralysis)',
      ],
      treatments: [
        'Cabut caplak dengan tweezer khusus — jangan dipuntir',
        'Obat anti-caplak (Bravecto, NexGard, Simparica) dari dokter hewan',
        'Periksakan ke dokter hewan untuk tes penyakit yang ditularkan',
        'Vaksinasi Lyme disease jika tersedia di daerah Anda',
        'Bersihkan lingkungan dari semak-semak dan rumput tinggi',
        'Gunakan spot-on atau kalung anti-kutu secara rutin',
      ],
      firstAid:
          'Cabut caplak segera dengan tweezer. Pegang dekat kepala caplak, tarik tegak lurus. Jangan dipelintir.',
    ),

    'worm infection in dog': DiseaseInfo(
      id: 'worm_infection_dog',
      name: 'Worm Infection',
      nameId: 'Infeksi Cacing',
      animalType: AnimalType.dog,
      severity: DiseaseSeverity.moderate,
      description:
          'Cacingan pada anjing meliputi cacing gelang (Toxocara), cacing pita (Taenia), '
          'cacing tambang (Ancylostoma), dan cacing jantung (Dirofilaria). Bisa menular ke manusia.',
      symptoms: [
        'Perut buncit pada anak anjing',
        'Diare atau sembelit bergantian',
        'Penurunan berat badan',
        'Bulu kusam dan kering',
        'Batuk (cacing jantung)',
        'Mengesekkan pantat di lantai',
        'Segmen cacing putih di feses atau sekitar anus',
      ],
      treatments: [
        'Pemeriksaan feses oleh dokter hewan setiap 6 bulan',
        'Obat cacing rutin setiap 3 bulan (Drontal Plus, Milbemax)',
        'Pencegahan cacing jantung dengan obat bulanan',
        'Hindari anjing memakan bangkai atau hewan liar',
        'Bersihkan feses anjing setiap hari',
        'Cuci tangan setelah bermain dengan anjing',
      ],
      firstAid:
          'Cacingan pada anjing bisa menular ke manusia. Jaga kebersihan dan cuci tangan setelah menyentuh anjing.',
    ),
  };

  /// Mendapatkan semua penyakit untuk kucing
  static List<DiseaseInfo> get catDiseases =>
      diseaseMap.values.where((d) => d.animalType == AnimalType.cat).toList();

  /// Mendapatkan semua penyakit untuk anjing
  static List<DiseaseInfo> get dogDiseases =>
      diseaseMap.values.where((d) => d.animalType == AnimalType.dog).toList();

  /// Mendapatkan info penyakit berdasarkan label model (case-insensitive)
  static DiseaseInfo? getByLabel(String label) {
    final normalizedLabel = label.trim().toLowerCase();
    return diseaseMap[normalizedLabel];
  }

  /// Mendapatkan semua nama penyakit (untuk UI chips/filter)
  static List<String> get allDiseaseNames =>
      diseaseMap.values.map((d) => d.nameId).toList();
}

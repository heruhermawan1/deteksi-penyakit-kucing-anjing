# Model AI — Folder Ini

Letakkan file model Anda di folder ini:

## TFLite (Mode Lokal)
- `petmed_model.tflite` — model utama (YOLOv10 / CNN yang sudah dikonversi ke TFLite)
- `labels.txt` — daftar label kelas, satu per baris, urutan sesuai output model

### Format labels.txt:
```
dental disease in cat
ear mites in cat
eye infection in cat
feline leukemia
feline panleukopenia
fungal infection in cat
ringworm in cat
scabies in cat
skin allergy in cat
urinary tract infection in cat
worm infection in cat
dental disease in dog
distemper in dog
eye infection in dog
fungal infection in dog
hot spots in dog
kennel cough in dog
mange in dog
parvovirus in dog
skin allergy in dog
tick infestation in dog
worm infection in dog
```

## HTTP API (Mode Backend)
Tidak perlu meletakkan file di sini.
Ubah `AIConfig.baseUrl` di `lib/data/services/ai_detection_service.dart`.

import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:file_picker/file_picker.dart';
import 'package:csv/csv.dart';
import 'package:uuid/uuid.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:cloud_firestore/cloud_firestore.dart' as fs;
import 'package:shared_preferences/shared_preferences.dart';

import 'download_helper.dart'
    if (dart.library.html) 'download_helper_web.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_radius.dart';
import '../../../core/constants/app_shadows.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_snackbar.dart';
import '../../../data/models/user_model.dart';
import '../../../main.dart';

// ─── CSV column definition ───────────────────────────────────────────────────
class _CsvColumn {
  final String key;
  final String label;
  final String hint;
  final bool required;
  final String? allowedValues;

  const _CsvColumn({
    required this.key,
    required this.label,
    required this.hint,
    this.required = false,
    this.allowedValues,
  });
}

const _columns = [
  _CsvColumn(
    key: 'email',
    label: 'email',
    hint: 'budi@email.com',
    required: true,
  ),
  _CsvColumn(
    key: 'password',
    label: 'password',
    hint: 'minmal 6 karakter',
    required: true,
  ),
  _CsvColumn(
    key: 'full_name',
    label: 'full_name',
    hint: 'Dr. Budi Santoso',
    required: true,
  ),
  _CsvColumn(
    key: 'role',
    label: 'role',
    hint: 'dosen / mahasiswa',
    required: true,
    allowedValues: 'dosen atau mahasiswa',
  ),
  _CsvColumn(
    key: 'nim_nidn',
    label: 'nim_nidn',
    hint: 'NPM. 2201010001',
    required: false,
  ),
  _CsvColumn(
    key: 'prodi',
    label: 'prodi',
    hint: 'Teknik Informatika',
    required: false,
  ),
  _CsvColumn(
    key: 'institusi',
    label: 'institusi',
    hint: 'Universitas Nusa Bangsa',
    required: false,
  ),
];

// ─── Template CSV content (1 header row + 2 example rows) ────────────────────
String _buildTemplateCsv() {
  final header = _columns.map((c) => c.key).join(',');
  const row1 =
      'dosen.baru@absenku.com,password123,Dr. Budi Utomo,dosen,NIDN. 1985021201,Sistem Informasi,Universitas Nusa Bangsa';
  const row2 =
      'mhs.baru@absenku.com,password123,Andi Saputra,mahasiswa,NPM. 2201010099,Teknik Informatika,Universitas Nusa Bangsa';
  return '$header\n$row1\n$row2';
}

// ─── Screen ──────────────────────────────────────────────────────────────────
class ImportDataScreen extends ConsumerStatefulWidget {
  const ImportDataScreen({super.key});

  @override
  ConsumerState<ImportDataScreen> createState() => _ImportDataScreenState();
}

class _ImportDataScreenState extends ConsumerState<ImportDataScreen> {
  final _textController = TextEditingController();
  bool _isImporting = false;
  bool _showPasteArea = false;
  String _selectedFileName = '';
  String _selectedFileContent = '';

  // Progress tracking
  List<String> _logs = [];
  int _totalRows = 0;
  int _successCount = 0;
  int _errorCount = 0;
  double _progress = 0.0;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  // ── Download template ──────────────────────────────────────────────────────
  Future<void> _handleDownloadTemplate() async {
    final csvContent = _buildTemplateCsv();
    try {
      if (kIsWeb) {
        downloadWebCsv(csvContent);
      } else {
        final directory = await getTemporaryDirectory();
        final file = File('${directory.path}/template_import.csv');
        await file.writeAsString(csvContent);
        await Share.shareXFiles([XFile(file.path)], text: 'Template Import AbsenKu');
      }
      if (mounted) {
        AppSnackbar.show(context, message: 'Template CSV berhasil diunduh.');
      }
    } catch (e) {
      if (mounted) {
        AppSnackbar.show(context, message: 'Gagal mengunduh template: $e', isError: true);
      }
    }
  }

  // ── Pick CSV file ──────────────────────────────────────────────────────────
  Future<void> _handlePickFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv'],
        withData: true,
      );

      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        String content = '';
        if (file.bytes != null) {
          content = utf8.decode(file.bytes!);
        } else if (file.path != null) {
          content = await File(file.path!).readAsString();
        }
        setState(() {
          _selectedFileName = file.name;
          _selectedFileContent = content;
        });
        if (mounted) {
          AppSnackbar.show(context, message: 'File "${file.name}" berhasil dimuat.');
        }
      }
    } catch (e) {
      if (mounted) {
        AppSnackbar.show(context, message: 'Gagal membaca file: $e', isError: true);
      }
    }
  }

  // ── Parse & Import ─────────────────────────────────────────────────────────
  Future<void> _startImport(String csvData) async {
    if (csvData.trim().isEmpty) {
      AppSnackbar.show(context, message: 'Data CSV tidak boleh kosong', isError: true);
      return;
    }

    setState(() {
      _isImporting = true;
      _logs = ['Memulai proses impor data...', 'Menganalisis format CSV...'];
      _totalRows = 0;
      _successCount = 0;
      _errorCount = 0;
      _progress = 0.0;
    });

    try {
      // Normalize line endings then parse
      final normalized = csvData.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
      final rows = const CsvToListConverter(eol: '\n').convert(normalized);

      if (rows.isEmpty || rows.length < 2) {
        throw Exception('Format CSV tidak valid atau tidak memiliki baris data.');
      }

      // Header → index map (case-insensitive, trim)
      final headers =
          rows[0].map((e) => e.toString().trim().toLowerCase()).toList();

      int _idx(String key) => headers.indexOf(key);

      final emailIdx    = _idx('email');
      final passwordIdx = _idx('password');
      final fullNameIdx = _idx('full_name');
      final roleIdx     = _idx('role');
      final nimNidnIdx  = _idx('nim_nidn');
      final prodiIdx    = _idx('prodi');
      final institusiIdx= _idx('institusi');

      // Validate required headers
      final missing = <String>[];
      if (emailIdx    == -1) missing.add('email');
      if (passwordIdx == -1) missing.add('password');
      if (fullNameIdx == -1) missing.add('full_name');
      if (roleIdx     == -1) missing.add('role');

      if (missing.isNotEmpty) {
        throw Exception(
          'Kolom wajib tidak ditemukan di header CSV: ${missing.join(', ')}.\n'
          'Pastikan baris pertama berisi: ${_columns.map((c) => c.key).join(", ")}',
        );
      }

      final dataRows = rows.sublist(1);
      setState(() {
        _totalRows = dataRows.length;
        _logs.add('Ditemukan $_totalRows baris data.');
      });

      String _val(List<dynamic> row, int idx, String def) {
        if (idx >= 0 && idx < row.length) {
          return row[idx]?.toString().trim() ?? def;
        }
        return def;
      }

      for (int i = 0; i < dataRows.length; i++) {
        final row = dataRows[i];
        // Skip completely empty rows
        if (row.isEmpty || row.join('').trim().isEmpty) continue;

        final email    = _val(row, emailIdx,    '');
        final password = _val(row, passwordIdx, '');
        final fullName = _val(row, fullNameIdx, '');
        final roleVal  = _val(row, roleIdx,     '').toLowerCase();
        final nimNidn  = _val(row, nimNidnIdx,  '-');
        final prodi    = _val(row, prodiIdx,    'Teknik Informatika');
        final institusi= _val(row, institusiIdx,'Universitas Nusa Bangsa');

        final rowNum = i + 2; // 1-based + skip header

        setState(() {
          _logs.add('[$rowNum] Memproses: $email...');
        });

        // Per-field validation
        if (email.isEmpty) {
          _addError(rowNum, 'Kolom "email" kosong'); continue;
        }
        if (password.isEmpty || password.length < 6) {
          _addError(rowNum, 'Password kosong atau kurang dari 6 karakter'); continue;
        }
        if (fullName.isEmpty) {
          _addError(rowNum, 'Kolom "full_name" kosong'); continue;
        }
        if (roleVal != 'dosen' && roleVal != 'mahasiswa') {
          _addError(rowNum, 'Kolom "role" harus "dosen" atau "mahasiswa", ditemukan: "$roleVal"');
          continue;
        }
        if (!email.contains('@')) {
          _addError(rowNum, 'Format email tidak valid: "$email"'); continue;
        }

        try {
          if (isOfflineMode) {
            await _importOffline(
              email: email, password: password, fullName: fullName,
              role: roleVal, nimNidn: nimNidn, prodi: prodi, institusi: institusi,
            );
          } else {
            await _importFirebase(
              email: email, password: password, fullName: fullName,
              role: roleVal, nimNidn: nimNidn, prodi: prodi, institusi: institusi,
            );
          }

          setState(() {
            _successCount++;
            _logs.add('[$rowNum] ✓ Berhasil diimpor: $fullName');
            _progress = (i + 1) / _totalRows;
          });
        } catch (e) {
          String errMsg = e.toString();
          // Friendlier Firebase messages
          if (errMsg.contains('email-already-in-use')) {
            errMsg = 'Email sudah terdaftar di sistem';
          } else if (errMsg.contains('invalid-email')) {
            errMsg = 'Format email tidak valid';
          } else if (errMsg.contains('weak-password')) {
            errMsg = 'Password terlalu lemah (min. 6 karakter)';
          }
          setState(() {
            _errorCount++;
            _logs.add('[$rowNum] ✗ Gagal: $errMsg');
            _progress = (i + 1) / _totalRows;
          });
        }
      }

      setState(() {
        _progress = 1.0;
        _logs.add('═══════════ Selesai ═══════════');
        _logs.add('✓ Berhasil : $_successCount akun');
        _logs.add('✗ Gagal    : $_errorCount akun');
        _logs.add('Total Data : $_totalRows baris');
      });

      if (mounted) {
        AppSnackbar.show(
          context,
          message: 'Impor selesai! $_successCount berhasil, $_errorCount gagal.',
          isError: _errorCount > 0 && _successCount == 0,
        );
      }
    } catch (e) {
      setState(() {
        _logs.add('⚠ Kesalahan Sistem: $e');
      });
      if (mounted) {
        AppSnackbar.show(context, message: 'Gagal memproses CSV: $e', isError: true);
      }
    } finally {
      setState(() => _isImporting = false);
    }
  }

  void _addError(int rowNum, String msg) {
    setState(() {
      _errorCount++;
      _logs.add('[$rowNum] ✗ Gagal: $msg');
      _progress = _totalRows > 0 ? (_errorCount + _successCount) / _totalRows : 0;
    });
  }

  Future<void> _importOffline({
    required String email,
    required String password,
    required String fullName,
    required String role,
    required String nimNidn,
    required String prodi,
    required String institusi,
  }) async {
    final user = UserModel(
      id: const Uuid().v4(),
      fullName: fullName,
      email: email,
      role: role,
      nimNidn: nimNidn,
      prodi: prodi,
      institusi: institusi,
      avatarUrl: role == 'dosen'
          ? 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=150'
          : 'https://images.unsplash.com/photo-1539571696357-5a69c17a67c6?w=150',
    );
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList('offline_imported_profiles') ?? [];
    // Remove duplicate by email
    list.removeWhere((p) {
      try {
        return UserModel.fromJson(jsonDecode(p)).email.toLowerCase() ==
            email.toLowerCase();
      } catch (_) {
        return false;
      }
    });
    list.add(jsonEncode(user.toJson()));
    await prefs.setStringList('offline_imported_profiles', list);
  }

  Future<void> _importFirebase({
    required String email,
    required String password,
    required String fullName,
    required String role,
    required String nimNidn,
    required String prodi,
    required String institusi,
  }) async {
    final appName = 'TempImport_${DateTime.now().microsecondsSinceEpoch}';
    final tempApp = await Firebase.initializeApp(
      name: appName,
      options: Firebase.app().options,
    );
    try {
      final tempAuth = fb.FirebaseAuth.instanceFor(app: tempApp);
      final creds = await tempAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      await fs.FirebaseFirestore.instance
          .collection('profiles')
          .doc(creds.user!.uid)
          .set({
        'full_name': fullName,
        'email': email,
        'role': role,
        'nim_nidn': nimNidn,
        'prodi': prodi,
        'institusi': institusi,
        'avatar_url': role == 'dosen'
            ? 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=150'
            : 'https://images.unsplash.com/photo-1539571696357-5a69c17a67c6?w=150',
      });
      await tempAuth.signOut();
    } finally {
      await tempApp.delete();
    }
  }

  // ════════════════════════════════════════════════════════════════════════════
  // BUILD
  // ════════════════════════════════════════════════════════════════════════════
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Impor Data Pengguna'),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildInfoBanner(),
              const SizedBox(height: AppSpacing.lg),
              _buildTemplateSection(),
              const SizedBox(height: AppSpacing.lg),
              _buildColumnGuide(),
              const SizedBox(height: AppSpacing.lg),
              _buildSourceSelector(),
              const SizedBox(height: AppSpacing.lg),
              if (_logs.isNotEmpty) ...[
                _buildProgressConsole(),
                const SizedBox(height: AppSpacing.lg),
              ],
              AppButton(
                text: _isImporting ? 'Sedang Mengimpor...' : 'Mulai Impor',
                isLoading: _isImporting,
                onPressed: _isImporting
                    ? null
                    : () {
                        final csvData = _showPasteArea
                            ? _textController.text
                            : _selectedFileContent;
                        _startImport(csvData);
                      },
              ),
              const SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
      ),
    );
  }

  // ── Info banner ─────────────────────────────────────────────────────────────
  Widget _buildInfoBanner() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withOpacity(0.08),
            AppColors.secondary.withOpacity(0.05),
          ],
        ),
        borderRadius: AppRadius.cardRadius,
        border: Border.all(color: AppColors.primary.withOpacity(0.15)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.upload_file_rounded,
                color: AppColors.primary, size: 22),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Impor Akun Massal via CSV',
                  style: AppTypography.bodyMedium
                      .copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 2),
                Text(
                  'Daftarkan banyak dosen & mahasiswa sekaligus. '
                  'Satu baris = satu akun, satu kolom = satu data.',
                  style: AppTypography.caption
                      .copyWith(color: AppColors.textSecondary, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Template section ───────────────────────────────────────────────────────
  Widget _buildTemplateSection() {
    return _SectionCard(
      step: '1',
      title: 'Unduh Template CSV',
      subtitle:
          'Isi file template lalu upload kembali. Jangan ubah nama kolom di baris pertama.',
      child: Column(
        children: [
          // Preview sample rows
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header row
                  _CsvPreviewRow(
                    cells: _columns.map((c) => c.key).toList(),
                    isHeader: true,
                  ),
                  const Divider(height: 1),
                  // Example rows
                  _CsvPreviewRow(cells: const [
                    'dosen@email.com',
                    'password123',
                    'Dr. Budi Utomo',
                    'dosen',
                    'NIDN. 1985021201',
                    'Sistem Informasi',
                    'Univ. Nusa Bangsa',
                  ]),
                  _CsvPreviewRow(cells: const [
                    'mhs@email.com',
                    'password123',
                    'Andi Saputra',
                    'mahasiswa',
                    'NPM. 2201010099',
                    'Teknik Informatika',
                    'Univ. Nusa Bangsa',
                  ]),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            icon: const Icon(Icons.download_rounded, size: 18),
            label: const Text('Unduh Template CSV'),
            onPressed: _handleDownloadTemplate,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 44),
              side: const BorderSide(color: AppColors.primary),
              foregroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ],
      ),
    );
  }

  // ── Column guide table ─────────────────────────────────────────────────────
  Widget _buildColumnGuide() {
    return _SectionCard(
      step: '2',
      title: 'Panduan Kolom CSV',
      subtitle: 'Setiap kolom dalam file CSV harus diisi sesuai ketentuan berikut.',
      child: Column(
        children: [
          // Table header
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.07),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(8),
                topRight: Radius.circular(8),
              ),
            ),
            child: Row(
              children: [
                _GuideHeader('Nama Kolom', flex: 3),
                _GuideHeader('Contoh Isi', flex: 4),
                _GuideHeader('Keterangan', flex: 3),
              ],
            ),
          ),
          // Table rows
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.border),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(8),
                bottomRight: Radius.circular(8),
              ),
            ),
            child: Column(
              children: _columns.asMap().entries.map((entry) {
                final i = entry.key;
                final col = entry.value;
                return Container(
                  decoration: BoxDecoration(
                    color: i.isEven
                        ? AppColors.surface
                        : AppColors.background,
                    border: i < _columns.length - 1
                        ? const Border(
                            bottom: BorderSide(color: AppColors.border))
                        : null,
                  ),
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm, vertical: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Column name + required badge
                      Expanded(
                        flex: 3,
                        child: Row(
                          children: [
                            Flexible(
                              child: Text(
                                col.key,
                                style: const TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.secondary,
                                ),
                              ),
                            ),
                            if (col.required)
                              Container(
                                margin: const EdgeInsets.only(left: 4),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 4, vertical: 1),
                                decoration: BoxDecoration(
                                  color: AppColors.danger.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text(
                                  '*',
                                  style: TextStyle(
                                      color: AppColors.danger,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                          ],
                        ),
                      ),
                      // Example
                      Expanded(
                        flex: 4,
                        child: Text(
                          col.hint,
                          style: AppTypography.caption.copyWith(
                            color: AppColors.textSecondary,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                      // Allowed values / note
                      Expanded(
                        flex: 3,
                        child: Text(
                          col.allowedValues ??
                              (col.required ? 'Wajib diisi' : 'Opsional'),
                          style: AppTypography.caption.copyWith(
                            color: col.required
                                ? AppColors.danger.withOpacity(0.8)
                                : AppColors.textDisabled,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.danger.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text('*',
                    style: TextStyle(
                        color: AppColors.danger,
                        fontSize: 12,
                        fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 6),
              Text(
                'Kolom wajib diisi',
                style: AppTypography.caption
                    .copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Source selector ────────────────────────────────────────────────────────
  Widget _buildSourceSelector() {
    return _SectionCard(
      step: '3',
      title: 'Upload atau Paste Data CSV',
      subtitle: 'Pilih file CSV dari perangkat Anda, atau paste isi CSV secara langsung.',
      child: Column(
        children: [
          // Tab selector
          Container(
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                _TabButton(
                  label: 'Upload File',
                  icon: Icons.upload_file_rounded,
                  isSelected: !_showPasteArea,
                  onTap: () => setState(() => _showPasteArea = false),
                ),
                _TabButton(
                  label: 'Paste Teks',
                  icon: Icons.content_paste_rounded,
                  isSelected: _showPasteArea,
                  onTap: () => setState(() => _showPasteArea = true),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Content area
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: _showPasteArea
                ? _buildPasteArea()
                : _buildFileUploadArea(),
          ),
        ],
      ),
    );
  }

  Widget _buildFileUploadArea() {
    final hasFile = _selectedFileName.isNotEmpty;
    return GestureDetector(
      onTap: _isImporting ? null : _handlePickFile,
      child: Container(
        key: const ValueKey('file'),
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: hasFile
              ? AppColors.accent.withOpacity(0.05)
              : AppColors.background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: hasFile ? AppColors.accent : AppColors.border,
            width: hasFile ? 1.5 : 1,
            style: hasFile ? BorderStyle.solid : BorderStyle.solid,
          ),
        ),
        child: Column(
          children: [
            Icon(
              hasFile
                  ? Icons.check_circle_rounded
                  : Icons.cloud_upload_outlined,
              color: hasFile ? AppColors.accent : AppColors.textDisabled,
              size: 40,
            ),
            const SizedBox(height: 10),
            Text(
              hasFile ? _selectedFileName : 'Ketuk untuk memilih file CSV',
              style: AppTypography.bodyMedium.copyWith(
                color: hasFile ? AppColors.textPrimary : AppColors.textSecondary,
                fontWeight:
                    hasFile ? FontWeight.w600 : FontWeight.normal,
              ),
              textAlign: TextAlign.center,
            ),
            if (!hasFile) ...[
              const SizedBox(height: 4),
              Text(
                'Format: .csv — Ukuran maks. 5 MB',
                style: AppTypography.caption
                    .copyWith(color: AppColors.textDisabled),
              ),
            ],
            if (hasFile) ...[
              const SizedBox(height: 8),
              TextButton.icon(
                icon: const Icon(Icons.swap_horiz_rounded, size: 16),
                label: const Text('Ganti File'),
                onPressed: _isImporting ? null : _handlePickFile,
                style: TextButton.styleFrom(
                    foregroundColor: AppColors.secondary,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 4)),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPasteArea() {
    return Column(
      key: const ValueKey('paste'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _textController,
          maxLines: 8,
          style: const TextStyle(
            fontFamily: 'monospace',
            fontSize: 12.5,
            height: 1.5,
          ),
          decoration: InputDecoration(
            hintText:
                'email,password,full_name,role,nim_nidn,prodi,institusi\n'
                'dosen@email.com,pass123,Dr. Ahmad,dosen,NIDN.001,Informatika,Universitas X\n'
                'mhs@email.com,pass123,Budi,mahasiswa,NPM.001,Informatika,Universitas X',
            hintStyle: TextStyle(
              color: AppColors.textDisabled,
              fontFamily: 'monospace',
              fontSize: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            contentPadding: const EdgeInsets.all(AppSpacing.md),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Icon(Icons.lightbulb_outline_rounded,
                size: 14, color: AppColors.warning),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                'Baris pertama harus header kolom. Setiap baris berikutnya adalah satu akun.',
                style: AppTypography.caption
                    .copyWith(color: AppColors.textSecondary),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ── Progress console ───────────────────────────────────────────────────────
  Widget _buildProgressConsole() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A1D23),
        borderRadius: AppRadius.cardRadius,
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Console title bar
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md, vertical: 10),
            decoration: const BoxDecoration(
              color: Color(0xFF252830),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Row(
                  children: [
                    _DotIndicator(color: Colors.redAccent),
                    const SizedBox(width: 6),
                    _DotIndicator(color: Colors.orangeAccent),
                    const SizedBox(width: 6),
                    _DotIndicator(color: Colors.greenAccent),
                  ],
                ),
                const SizedBox(width: 12),
                Text(
                  'LOG IMPOR DATA',
                  style: AppTypography.caption.copyWith(
                    color: Colors.grey[400],
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
                const Spacer(),
                // Stats chips
                if (_successCount > 0)
                  _ConsoleBadge(
                      label: '$_successCount ✓', color: Colors.greenAccent),
                if (_errorCount > 0) ...[
                  const SizedBox(width: 6),
                  _ConsoleBadge(
                      label: '$_errorCount ✗', color: Colors.redAccent),
                ],
              ],
            ),
          ),

          // Progress bar
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _isImporting
                          ? 'Memproses $_totalRows akun...'
                          : 'Selesai',
                      style: AppTypography.caption
                          .copyWith(color: Colors.grey[500]),
                    ),
                    Text(
                      '${(_progress * 100).toStringAsFixed(0)}%',
                      style: AppTypography.label.copyWith(
                        color: AppColors.secondary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: _progress,
                    backgroundColor: const Color(0xFF333742),
                    color: _errorCount > 0 && _successCount == 0
                        ? Colors.redAccent
                        : AppColors.accent,
                    minHeight: 5,
                  ),
                ),
              ],
            ),
          ),

          // Log list
          Container(
            height: 200,
            margin: const EdgeInsets.fromLTRB(
                AppSpacing.sm, 0, AppSpacing.sm, AppSpacing.sm),
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: const Color(0xFF13151A),
              borderRadius: BorderRadius.circular(8),
            ),
            child: ListView.builder(
              itemCount: _logs.length,
              reverse: false,
              itemBuilder: (context, index) {
                final log = _logs[index];
                Color color = Colors.white60;
                if (log.contains('✓') || log.contains('Berhasil')) {
                  color = Colors.greenAccent;
                } else if (log.contains('✗') || log.contains('Gagal') ||
                    log.contains('Kesalahan')) {
                  color = Colors.redAccent;
                } else if (log.contains('═══') || log.contains('Selesai')) {
                  color = AppColors.secondary;
                } else if (log.contains('Total') || log.contains('Ditemukan')) {
                  color = Colors.amber;
                }
                return Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Text(
                    log,
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                      color: color,
                      height: 1.4,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// Helper Widgets
// ════════════════════════════════════════════════════════════════════════════

class _SectionCard extends StatelessWidget {
  final String step;
  final String title;
  final String subtitle;
  final Widget child;

  const _SectionCard({
    required this.step,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.cardRadius,
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  step,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: AppTypography.bodyMedium
                      .copyWith(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          if (subtitle.isNotEmpty) ...[
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.only(left: 36),
              child: Text(
                subtitle,
                style: AppTypography.caption
                    .copyWith(color: AppColors.textSecondary, height: 1.4),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          child,
        ],
      ),
    );
  }
}

class _CsvPreviewRow extends StatelessWidget {
  final List<String> cells;
  final bool isHeader;

  const _CsvPreviewRow({required this.cells, this.isHeader = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: cells
            .map((cell) => Container(
                  margin: const EdgeInsets.only(right: 6),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isHeader
                        ? AppColors.primary.withOpacity(0.1)
                        : AppColors.surface,
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(
                        color: isHeader
                            ? AppColors.primary.withOpacity(0.3)
                            : AppColors.border),
                  ),
                  child: Text(
                    cell,
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 11,
                      color: isHeader ? AppColors.primary : AppColors.textPrimary,
                      fontWeight: isHeader ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ))
            .toList(),
      ),
    );
  }
}

class _GuideHeader extends StatelessWidget {
  final String text;
  final int flex;
  const _GuideHeader(this.text, {required this.flex});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        style: AppTypography.caption.copyWith(
          fontWeight: FontWeight.bold,
          color: AppColors.primary,
        ),
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _TabButton({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          margin: const EdgeInsets.all(3),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon,
                  size: 16,
                  color: isSelected ? Colors.white : AppColors.textSecondary),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight:
                      isSelected ? FontWeight.bold : FontWeight.normal,
                  color:
                      isSelected ? Colors.white : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DotIndicator extends StatelessWidget {
  final Color color;
  const _DotIndicator({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _ConsoleBadge extends StatelessWidget {
  final String label;
  final Color color;
  const _ConsoleBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
            color: color, fontSize: 11, fontWeight: FontWeight.bold),
      ),
    );
  }
}

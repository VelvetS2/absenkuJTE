import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_shadows.dart';
import '../shared/widgets/app_button.dart';
import '../shared/widgets/app_text_field.dart';
import '../shared/widgets/app_snackbar.dart';
import '../providers/state_providers.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nimNidnController = TextEditingController();
  final _prodiController = TextEditingController();
  final _institusiController = TextEditingController();

  String _selectedRole = 'dosen'; // 'dosen' or 'mahasiswa'
  bool _obscurePassword = true;

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _nimNidnController.dispose();
    _prodiController.dispose();
    _institusiController.dispose();
    super.dispose();
  }

  void _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    final success = await ref.read(authProvider.notifier).register(
          email: _emailController.text,
          password: _passwordController.text,
          fullName: _fullNameController.text,
          role: _selectedRole,
          nimNidn: _nimNidnController.text,
          prodi: _prodiController.text,
          institusi: _institusiController.text,
        );

    if (mounted) {
      final authState = ref.read(authProvider);
      if (success) {
        AppSnackbar.show(
          context,
          message: 'Pendaftaran Berhasil sebagai ${_selectedRole == 'dosen' ? 'Dosen' : 'Mahasiswa'}',
          isError: false,
        );
        if (_selectedRole == 'dosen') {
          context.go('/dosen/dashboard');
        } else {
          context.go('/mahasiswa/dashboard');
        }
      } else if (authState.errorMessage != null) {
        AppSnackbar.show(
          context,
          message: authState.errorMessage!,
          isError: true,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.screenPadding),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Header
                  _buildHeader(),
                  const SizedBox(height: AppSpacing.lg),

                  // Register Card
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: AppRadius.cardRadius,
                      boxShadow: AppShadows.card,
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Role Toggle Selector
                          _buildRoleSelector(),
                          const SizedBox(height: AppSpacing.lg),

                          // Full Name
                          AppTextField(
                            controller: _fullNameController,
                            label: 'Nama Lengkap',
                            hint: 'Masukkan nama lengkap',
                            prefixIcon: const Icon(Icons.person_outline),
                            validator: (val) => val == null || val.isEmpty ? 'Nama tidak boleh kosong' : null,
                          ),
                          const SizedBox(height: AppSpacing.md),

                          // Email
                          AppTextField(
                            controller: _emailController,
                            label: 'Email',
                            hint: 'contoh@domain.com',
                            prefixIcon: const Icon(Icons.mail_outline),
                            keyboardType: TextInputType.emailAddress,
                            validator: (val) {
                              if (val == null || val.isEmpty) return 'Email tidak boleh kosong';
                              if (!val.contains('@')) return 'Format email tidak valid';
                              return null;
                            },
                          ),
                          const SizedBox(height: AppSpacing.md),

                          // Password
                          AppTextField(
                            controller: _passwordController,
                            label: 'Password',
                            hint: '••••••••',
                            prefixIcon: const Icon(Icons.lock_outline),
                            obscureText: _obscurePassword,
                            validator: (val) {
                              if (val == null || val.isEmpty) return 'Password tidak boleh kosong';
                              if (val.length < 6) return 'Password minimal 6 karakter';
                              return null;
                            },
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword ? Icons.visibility : Icons.visibility_off,
                                color: AppColors.textSecondary,
                                size: 20,
                              ),
                              onPressed: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),

                          // NPM or NIDN
                          AppTextField(
                            controller: _nimNidnController,
                            label: _selectedRole == 'dosen' ? 'NIDN' : 'NPM',
                            hint: _selectedRole == 'dosen' ? 'Masukkan NIDN Anda' : 'Masukkan NPM Anda',
                            prefixIcon: const Icon(Icons.badge_outlined),
                            validator: (val) => val == null || val.isEmpty 
                                ? '${_selectedRole == 'dosen' ? 'NIDN' : 'NPM'} tidak boleh kosong' 
                                : null,
                          ),
                          const SizedBox(height: AppSpacing.md),

                          // Program Studi
                          AppTextField(
                            controller: _prodiController,
                            label: 'Program Studi',
                            hint: 'contoh: Teknik Informatika',
                            prefixIcon: const Icon(Icons.school_outlined),
                            validator: (val) => val == null || val.isEmpty ? 'Program Studi tidak boleh kosong' : null,
                          ),
                          const SizedBox(height: AppSpacing.md),

                          // Institusi
                          AppTextField(
                            controller: _institusiController,
                            label: 'Institusi',
                            hint: 'Nama Universitas / Kampus',
                            prefixIcon: const Icon(Icons.business_outlined),
                            validator: (val) => val == null || val.isEmpty ? 'Institusi tidak boleh kosong' : null,
                          ),
                          const SizedBox(height: AppSpacing.xl),

                          // Submit Button
                          AppButton(
                            text: 'Daftar Sekarang',
                            isLoading: authState.isLoading,
                            onPressed: _handleRegister,
                          ),
                          const SizedBox(height: AppSpacing.lg),

                          // Already have an account link
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Sudah punya akun? ',
                                style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
                              ),
                              GestureDetector(
                                onTap: () => context.go('/login'),
                                child: Text(
                                  'Masuk',
                                  style: AppTypography.bodyMedium.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.primary.withOpacity(0.05),
          ),
          child: const Icon(
            Icons.app_registration_outlined,
            size: 36,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        const Text(
          'Daftar Absenku',
          style: AppTypography.h2,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Buat akun dosen atau mahasiswa baru',
          style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildRoleSelector() {
    final isDosen = _selectedRole == 'dosen';

    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      padding: const EdgeInsets.all(4),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            alignment: isDosen ? Alignment.centerLeft : Alignment.centerRight,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    setState(() {
                      _selectedRole = 'dosen';
                    });
                  },
                  child: Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.school_outlined,
                          size: 18,
                          color: isDosen ? AppColors.textOnPrimary : AppColors.textSecondary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Dosen',
                          style: AppTypography.label.copyWith(
                            color: isDosen ? AppColors.textOnPrimary : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    setState(() {
                      _selectedRole = 'mahasiswa';
                    });
                  },
                  child: Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.person_outline,
                          size: 18,
                          color: !isDosen ? AppColors.textOnPrimary : AppColors.textSecondary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Mahasiswa',
                          style: AppTypography.label.copyWith(
                            color: !isDosen ? AppColors.textOnPrimary : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

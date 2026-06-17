import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_radius.dart';
import '../../../core/constants/app_shadows.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_text_field.dart';
import '../../shared/widgets/app_snackbar.dart';
import '../../providers/state_providers.dart';

class JoinClassScreen extends ConsumerStatefulWidget {
  const JoinClassScreen({super.key});

  @override
  ConsumerState<JoinClassScreen> createState() => _JoinClassScreenState();
}

class _JoinClassScreenState extends ConsumerState<JoinClassScreen> {
  final _codeController = TextEditingController();
  final List<TextEditingController> _otpControllers = List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  @override
  void dispose() {
    _codeController.dispose();
    for (var controller in _otpControllers) {
      controller.dispose();
    }
    for (var node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _handleJoin() async {
    final code = _codeController.text.trim();
    if (code.isEmpty) {
      AppSnackbar.show(
        context,
        message: 'Kode kelas tidak boleh kosong',
        isError: true,
      );
      return;
    }

    final password = _otpControllers.map((c) => c.text).join();
    if (password.isNotEmpty && password.length < 6) {
      AppSnackbar.show(
        context,
        message: 'Masukkan 6 digit password kelas',
        isError: true,
      );
      return;
    }

    final classId = await ref.read(classProvider.notifier).joinClass(code, password);
 
     if (mounted) {
       if (classId != null) {
         AppSnackbar.show(
           context,
           message: 'Berhasil verifikasi kelas!',
         );
         
         context.replace('/mahasiswa/course/$code');
       } else {
         final classState = ref.read(classProvider);
         AppSnackbar.show(
           context,
           message: classState.errorMessage ?? 'Gagal bergabung ke kelas',
           isError: true,
         );
       }
     }
  }

  @override
  Widget build(BuildContext context) {
    final classState = ref.watch(classProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bergabung ke Kelas'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSpacing.lg),
              // Lock/Key illustration
              Center(
                child: Container(
                  width: 128,
                  height: 128,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primary.withOpacity(0.05),
                  ),
                  child: const Icon(
                    Icons.lock_outline,
                    size: 64,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Code Input
              AppTextField(
                label: 'Kode Kelas',
                controller: _codeController,
                hint: 'Contoh: CS-201',
                textCapitalization: TextCapitalization.characters,
              ),
              const SizedBox(height: AppSpacing.lg),

              // Password OTP Input
              Text(
                'Password Kelas (6 digit)',
                style: AppTypography.label.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(6, (index) {
                  return SizedBox(
                    width: 44,
                    height: 56,
                    child: TextField(
                      controller: _otpControllers[index],
                      focusNode: _focusNodes[index],
                      keyboardType: TextInputType.text,
                      textAlign: TextAlign.center,
                      maxLength: 1,
                      style: AppTypography.h2.copyWith(color: AppColors.textPrimary),
                      decoration: const InputDecoration(
                        counterText: '',
                        contentPadding: EdgeInsets.zero,
                      ),
                      onChanged: (value) {
                        if (value.isNotEmpty && index < 5) {
                          _focusNodes[index + 1].requestFocus();
                        }
                        if (value.isEmpty && index > 0) {
                          _focusNodes[index - 1].requestFocus();
                        }
                      },
                    ),
                  );
                }),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Submit Button
              AppButton(
                text: 'Verifikasi',
                isLoading: classState.isLoading,
                onPressed: _handleJoin,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

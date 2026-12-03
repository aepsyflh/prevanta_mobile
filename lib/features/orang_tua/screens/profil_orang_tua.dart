import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:prevanta_mobile/app/routes/app_routes.dart';
import 'package:prevanta_mobile/core/constants/app_colors.dart';
import 'package:prevanta_mobile/core/constants/app_text_styles.dart';
import 'package:prevanta_mobile/core/utils/orang_tua_validators.dart';
import 'package:prevanta_mobile/core/widgets/mockup_background.dart';
import 'package:prevanta_mobile/features/auth/models/user_models.dart';
import 'package:prevanta_mobile/features/auth/service/auth_service.dart';
import 'package:prevanta_mobile/features/orang_tua/service/profil_orang_tua_service.dart';
import 'package:prevanta_mobile/features/orang_tua/widgets/anakku_widgets.dart';
import 'package:prevanta_mobile/features/orang_tua/widgets/bottom_nav_orangTua.dart';
import 'package:prevanta_mobile/features/orang_tua/widgets/profil_orang_tua_widgets.dart';

class ProfilOrangTuaScreen extends StatefulWidget {
  const ProfilOrangTuaScreen({super.key});

  @override
  State<ProfilOrangTuaScreen> createState() => _ProfilOrangTuaScreenState();
}

class _ProfilOrangTuaScreenState extends State<ProfilOrangTuaScreen> {
  static const int _maxPhotoSizeBytes = 2 * 1024 * 1024; // 2 MB
  static const Set<String> _allowedExtensions = {'jpg', 'jpeg', 'png', 'webp'};

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final ProfilOrangTuaService _profilService = ProfilOrangTuaService();
  final ImagePicker _imagePicker = ImagePicker();

  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _nikController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _noHpController = TextEditingController();
  final TextEditingController _currentPasswordController =
      TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _passwordConfirmController =
      TextEditingController();

  UserModel? _initialUser;
  XFile? _pickedImageFile;
  Uint8List? _pickedImageBytes;
  bool _hapusFoto = false;

  bool _isLoading = true;
  bool _isSaving = false;
  String? _loadError;

  bool _obscureCurrentPassword = true;
  bool _obscurePassword = true;
  bool _obscurePasswordConfirm = true;
  Map<String, String> _serverErrors = {};

  @override
  void initState() {
    super.initState();
    _initialUser = AuthService.currentUser;
    if (_initialUser != null) {
      _populateFormFromUser(_initialUser!);
    }
    _loadProfil();
  }

  @override
  void dispose() {
    _namaController.dispose();
    _nikController.dispose();
    _emailController.dispose();
    _noHpController.dispose();
    _currentPasswordController.dispose();
    _passwordController.dispose();
    _passwordConfirmController.dispose();
    super.dispose();
  }

  void _populateFormFromUser(UserModel user) {
    _namaController.text = user.nama;
    _nikController.text = user.orangTua?.nik ?? '';
    _emailController.text = user.email;
    _noHpController.text = user.noHp ?? '';
    _currentPasswordController.clear();
    _passwordController.clear();
    _passwordConfirmController.clear();
  }

  Future<void> _loadProfil({bool isRefresh = false}) async {
    setState(() {
      if (!isRefresh && _initialUser == null) _isLoading = true;
      _loadError = null;
    });

    final result = await _profilService.fetchProfil();
    if (!mounted) return;

    if (result.isUnauthorized) {
      await _handleSessionExpired(result.message);
      return;
    }

    if (result.success && result.user != null) {
      setState(() {
        _initialUser = result.user;
        _populateFormFromUser(result.user!);
        _pickedImageFile = null;
        _pickedImageBytes = null;
        _hapusFoto = false;
        _serverErrors = {};
        _isLoading = false;
      });
    } else {
      setState(() {
        _isLoading = false;
        _loadError = result.message;
      });
      if (isRefresh) _showSnackBar(result.message, isError: true);
    }
  }

  Future<void> _handleSessionExpired(String message) async {
    await AuthService().clearSession();
    if (!mounted) return;
    _showSnackBar(message, isError: true);
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.login,
      (route) => false,
    );
  }

  void _clearServerError(String field) {
    if (_serverErrors.containsKey(field)) {
      setState(() {
        _serverErrors = Map<String, String>.from(_serverErrors)..remove(field);
      });
    }
  }

  Future<void> _pickPhotoFromGallery() async {
    if (_isSaving) return;

    try {
      final picked = await _imagePicker.pickImage(source: ImageSource.gallery);
      if (picked == null) return;

      final fileName = picked.name.trim().isNotEmpty
          ? picked.name.trim()
          : picked.path.split(RegExp(r'[/\\]')).last;
      final extension = fileName.contains('.')
          ? fileName.split('.').last.toLowerCase()
          : '';

      if (!_allowedExtensions.contains(extension)) {
        if (!mounted) return;
        _showSnackBar(
          'Format foto profil harus JPG, JPEG, PNG, atau WEBP.',
          isError: true,
        );
        return;
      }

      final bytes = await picked.readAsBytes();
      if (bytes.length > _maxPhotoSizeBytes) {
        if (!mounted) return;
        _showSnackBar('Ukuran foto profil maksimal 2 MB.', isError: true);
        return;
      }

      if (!mounted) return;
      setState(() {
        _pickedImageFile = picked;
        _pickedImageBytes = bytes;
        _hapusFoto = false;
        _serverErrors = Map<String, String>.from(_serverErrors)
          ..remove('foto_profil');
      });

      _showSnackBar(
        'Foto profil siap disimpan. Tekan "Simpan Perubahan" untuk menerapkan.',
      );
    } catch (e) {
      if (!mounted) return;
      _showSnackBar('Gagal membuka galeri foto ($e)', isError: true);
    }
  }

  void _markPhotoForRemoval() {
    if (_isSaving) return;
    final hasServerPhoto =
        (_initialUser?.orangTua?.resolvedFotoProfilUrl ?? '').isNotEmpty;

    setState(() {
      _pickedImageFile = null;
      _pickedImageBytes = null;
      _hapusFoto = hasServerPhoto;
      _serverErrors = Map<String, String>.from(_serverErrors)
        ..remove('foto_profil');
    });

    _showSnackBar(
      hasServerPhoto
          ? 'Foto profil ditandai untuk dihapus. Tekan "Simpan Perubahan" untuk menerapkan.'
          : 'Pilihan foto dibatalkan.',
    );
  }

  void _resetForm() {
    if (_isSaving) return;
    FocusScope.of(context).unfocus();

    setState(() {
      _pickedImageFile = null;
      _pickedImageBytes = null;
      _hapusFoto = false;
      _serverErrors = {};
      _obscureCurrentPassword = true;
      _obscurePassword = true;
      _obscurePasswordConfirm = true;
    });

    _formKey.currentState?.reset();
    if (_initialUser != null) {
      _populateFormFromUser(_initialUser!);
    } else {
      _namaController.clear();
      _nikController.clear();
      _emailController.clear();
      _noHpController.clear();
      _currentPasswordController.clear();
      _passwordController.clear();
      _passwordConfirmController.clear();
    }

    _showSnackBar('Perubahan dibatalkan dan form dikembalikan ke data awal.');
  }

  Future<void> _onSavePressed() async {
    if (_isSaving) return;
    FocusScope.of(context).unfocus();

    final normalizedNama = OrangTuaValidators.normalizeNama(
      _namaController.text,
    );
    if (_namaController.text != normalizedNama) {
      _namaController.text = normalizedNama;
    }

    final normalizedEmail = OrangTuaValidators.normalizeEmail(
      _emailController.text,
    );
    if (_emailController.text != normalizedEmail) {
      _emailController.text = normalizedEmail;
    }

    setState(() => _serverErrors = {});

    if (!(_formKey.currentState?.validate() ?? false)) {
      _showSnackBar(
        'Mohon periksa kembali data yang ditandai merah.',
        isError: true,
      );
      return;
    }

    final confirmed = await ProfilConfirmSaveDialog.show(context);
    if (confirmed != true || !mounted) return;

    await _submitUpdateProfil();
  }

  Future<void> _submitUpdateProfil() async {
    setState(() => _isSaving = true);

    final result = await _profilService.updateProfil(
      nama: _namaController.text,
      nik: _nikController.text,
      email: _emailController.text,
      noHp: _noHpController.text,
      currentPassword: _currentPasswordController.text,
      password: _passwordController.text,
      passwordConfirmation: _passwordConfirmController.text,
      fotoProfil: _pickedImageFile,
      hapusFoto: _hapusFoto,
    );

    if (!mounted) return;

    if (result.isUnauthorized) {
      setState(() => _isSaving = false);
      await _handleSessionExpired(result.message);
      return;
    }

    if (result.success && result.user != null) {
      setState(() {
        _isSaving = false;
        _initialUser = result.user;
        _pickedImageFile = null;
        _pickedImageBytes = null;
        _hapusFoto = false;
        _serverErrors = {};
        _obscureCurrentPassword = true;
        _obscurePassword = true;
        _obscurePasswordConfirm = true;
      });
      _formKey.currentState?.reset();
      _populateFormFromUser(result.user!);
      _showSnackBar(result.message);
    } else {
      setState(() {
        _isSaving = false;
        _serverErrors = result.fieldErrors;
      });
      _showSnackBar(result.message, isError: true);
    }
  }

  void _onNavTap(int index) {
    if (index == 3) return;
    const routes = [
      AppRoutes.ortuAnakku,
      AppRoutes.ortuRiwayat,
      AppRoutes.ortuEdukasi,
    ];
    if (index >= 0 && index < routes.length) {
      Navigator.pushReplacementNamed(context, routes[index]);
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: AppTextStyles.captionMedium.copyWith(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
          backgroundColor: isError ? AppColors.primaryDark : AnakkuColors.green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        ),
      );
  }

  String _formatHubungan(String? raw) =>
      (raw ?? '').trim().toLowerCase() == 'wali' ? 'Wali' : 'Orang Tua / Wali';

  String _formatJenisKelamin(String? raw) {
    final normalized = (raw ?? '').trim().toLowerCase();
    return (normalized == 'l' || normalized.contains('laki'))
        ? 'Laki-laki'
        : 'Perempuan';
  }

  @override
  Widget build(BuildContext context) {
    final double horizontalPadding =
        MediaQuery.of(context).size.width > 600 ? 24.0 : 16.0;
    final user = _initialUser;
    final orangTua = user?.orangTua;

    return Scaffold(
      extendBody: true,
      backgroundColor: const Color(0xFFFAF7F2),
      body: Stack(
        children: [
          const MockupBackground(),
          SafeArea(
            top: true,
            bottom: false,
            child: Column(
              children: [
                PrevantaAppBar(
                  namaPosyandu: 'Posyandu Terpadu Prevanta',
                  horizontalPadding: horizontalPadding,
                  onNotifikasiTap: () =>
                      Navigator.pushNamed(context, AppRoutes.ortuNotifikasi),
                ),
                Expanded(
                  child: RefreshIndicator(
                    color: AppColors.primaryDark,
                    onRefresh: () => _loadProfil(isRefresh: true),
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      padding: EdgeInsets.fromLTRB(
                        horizontalPadding,
                        8,
                        horizontalPadding,
                        108,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Profil & Pengaturan Akun',
                            style: AppTextStyles.pageTitle,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Kelola identitas akun, kontak, foto profil orang tua, dan keamanan kata sandi Anda.',
                            style: AppTextStyles.pageSubtitle.copyWith(
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 16),

                          if (_loadError != null && !_isLoading) ...[
                            ProfilErrorBanner(
                              message: _loadError!,
                              onRetry: () => _loadProfil(isRefresh: true),
                            ),
                            const SizedBox(height: 14),
                          ],

                          if (_isLoading && _initialUser == null)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 64),
                              child: Center(
                                child: CircularProgressIndicator(
                                  color: AppColors.primaryDark,
                                ),
                              ),
                            )
                          else
                            Form(
                              key: _formKey,
                              child: Column(
                                children: [
                                  ProfilHeroCard(
                                    nama: user?.nama ?? '',
                                    nik: orangTua?.nik ?? '',
                                    hubunganLabel: _formatHubungan(
                                      orangTua?.hubunganDenganBalita,
                                    ),
                                    jenisKelaminLabel: _formatJenisKelamin(
                                      orangTua?.jenisKelamin,
                                    ),
                                    photoUrl: orangTua?.resolvedFotoProfilUrl,
                                    localImageBytes: _pickedImageBytes,
                                    isPhotoMarkedDeleted: _hapusFoto,
                                    isSaving: _isSaving,
                                    onPickPhoto: _pickPhotoFromGallery,
                                    onRemovePhoto: _markPhotoForRemoval,
                                  ),
                                  if (_serverErrors['foto_profil'] != null) ...[
                                    const SizedBox(height: 10),
                                    ProfilErrorBanner(
                                      message: _serverErrors['foto_profil']!,
                                    ),
                                  ],
                                  const SizedBox(height: 18),
                                  ProfilIdentitasSection(
                                    namaController: _namaController,
                                    nikController: _nikController,
                                    emailController: _emailController,
                                    noHpController: _noHpController,
                                    serverErrors: _serverErrors,
                                    isSaving: _isSaving,
                                    onFieldChanged: _clearServerError,
                                  ),
                                  const SizedBox(height: 18),
                                  ProfilPasswordSection(
                                    currentPasswordController:
                                        _currentPasswordController,
                                    passwordController: _passwordController,
                                    passwordConfirmController:
                                        _passwordConfirmController,
                                    serverErrors: _serverErrors,
                                    isSaving: _isSaving,
                                    obscureCurrentPassword:
                                        _obscureCurrentPassword,
                                    obscurePassword: _obscurePassword,
                                    obscurePasswordConfirm:
                                        _obscurePasswordConfirm,
                                    onToggleCurrentPassword: () => setState(
                                      () => _obscureCurrentPassword =
                                          !_obscureCurrentPassword,
                                    ),
                                    onTogglePassword: () => setState(
                                      () => _obscurePassword =
                                          !_obscurePassword,
                                    ),
                                    onTogglePasswordConfirm: () => setState(
                                      () => _obscurePasswordConfirm =
                                          !_obscurePasswordConfirm,
                                    ),
                                    onFieldChanged: _clearServerError,
                                  ),
                                  const SizedBox(height: 20),
                                  ProfilActionButtons(
                                    isSaving: _isSaving,
                                    onCancel: _resetForm,
                                    onSave: _onSavePressed,
                                    onLogout: () =>
                                        showPrevantaLogoutDialog(context),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNav(
        currentIndex: 3,
        onTap: _onNavTap,
      ),
    );
  }
}

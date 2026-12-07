import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:iqacs/constants/api_constant.dart';
import 'package:iqacs/functions/snackbar_func.dart';
import 'package:iqacs/providers/forgot_password_provider.dart';
import 'package:iqacs/providers/profile_provider.dart';
import 'package:iqacs/providers/user_provider.dart';
import 'package:iqacs/widgets/auth_widgets.dart';
import 'package:iqacs/widgets/iqacs_icons.dart';
import 'package:shimmer/shimmer.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  Future<void> _handleImageSelection(BuildContext context) async {
    showModalBottomSheet(
      context: context,
      backgroundColor: AuthPalette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Wrap(
              children: <Widget>[
                ListTile(
                  leading: const IqacsIcon(
                    IqacsIconType.scan,
                    size: 22,
                    color: AuthPalette.forest,
                  ),
                  title: Text(
                    'Ambil Foto Kamera',
                    style: GoogleFonts.poppins(
                      color: AuthPalette.ink,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  onTap: () async {
                    Navigator.pop(sheetContext);
                    await _pickAndUploadImage(ImageSource.camera);
                  },
                ),
                ListTile(
                  leading: const IqacsIcon(
                    IqacsIconType.folder,
                    size: 22,
                    color: AuthPalette.forest,
                  ),
                  title: Text(
                    'Pilih dari Galeri',
                    style: GoogleFonts.poppins(
                      color: AuthPalette.ink,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  onTap: () async {
                    Navigator.pop(sheetContext);
                    await _pickAndUploadImage(ImageSource.gallery);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickAndUploadImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: source,
        imageQuality: 70,
      );

      if (pickedFile != null) {
        final file = File(pickedFile.path);
        final fileSize = await file.length();
        final fileName = pickedFile.name.replaceAll('scaled_', '');
        if (!['jpeg', 'jpg', 'png']
            .contains(file.path.split('.').last.toLowerCase())) {
          if (mounted) {
            showErrorSnackbar(context,
                'File harus berupa gambar dengan format jpg, jpeg, atau png');
          }
          return;
        }
        if (fileSize > 2 * 1024 * 1024) {
          if (mounted) {
            showErrorSnackbar(
                context, 'Ukuran file tidak boleh lebih dari 2 MB');
          }
          return;
        }

        final updateProfileResult = await ref.read(
          updateProfileProvider(pickedFile).future,
        );

        if (updateProfileResult.status == 'success') {
          if (mounted) {
            ref.invalidate(getDataPenggunaProvider);
            showSuccessSnackbar(context, updateProfileResult.message);
            logger.d(updateProfileResult.message);
            logger.d(fileName);
          }
        } else {
          if (mounted) {
            showErrorSnackbar(context, updateProfileResult.message);
            logger.d(updateProfileResult.message);
          }
        }
      }
    } catch (e) {
      if (mounted) {
        showErrorSnackbar(context, e.toString());
        logger.d(e.toString());
      }
    }
  }

  final List<TextEditingController> controllers = [];
  final inputLabels = [
    'Nama Lengkap',
    'Email',
    'No. Telepon',
    'Alamat',
    'Bio',
  ];

  @override
  void initState() {
    super.initState();
    final penggunaResponse = ref.read(getDataPenggunaProvider);
    controllers.addAll([
      TextEditingController(
          text: penggunaResponse.when(
        data: (data) => data.pengguna?.nama ?? '',
        loading: () => '',
        error: (err, stack) => '',
      )),
      TextEditingController(
          text: penggunaResponse.when(
        data: (data) => data.user?.email ?? '',
        loading: () => '',
        error: (err, stack) => '',
      )),
      TextEditingController(
          text: penggunaResponse.when(
        data: (data) => data.user?.noTelepon ?? '',
        loading: () => '',
        error: (err, stack) => '',
      )),
      TextEditingController(
          text: penggunaResponse.when(
        data: (data) => data.pengguna?.alamat ?? '',
        loading: () => '',
        error: (err, stack) => '',
      )),
      TextEditingController(
          text: penggunaResponse.when(
        data: (data) => data.pengguna?.deskripsi ?? '',
        loading: () => '',
        error: (err, stack) => '',
      )),
    ]);
  }

  @override
  void dispose() {
    for (var controller in controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final penggunaResponse = ref.watch(getDataPenggunaProvider);
    return Scaffold(
      backgroundColor: AuthPalette.canvas,
      appBar: AppBar(
        backgroundColor: AuthPalette.canvas,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leadingWidth: 64,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16, top: 8, bottom: 8),
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => Navigator.pop(context),
            child: Container(
              decoration: BoxDecoration(
                color: AuthPalette.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AuthPalette.border),
              ),
              child: const Center(
                child: IqacsIcon(
                  IqacsIconType.arrowLeft,
                  size: 18,
                  color: AuthPalette.ink,
                ),
              ),
            ),
          ),
        ),
        title: Text(
          'Edit Profil',
          style: GoogleFonts.poppins(
            color: AuthPalette.ink,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          child: Container(
            padding: const EdgeInsets.all(20),
            width: MediaQuery.of(context).size.width,
            decoration: BoxDecoration(
              color: AuthPalette.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AuthPalette.border),
            ),
            child: Column(
              children: [
                Stack(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AuthPalette.forest,
                          width: 2.5,
                        ),
                      ),
                      child: ClipOval(
                        child: penggunaResponse.when(
                          data: (fotoUrl) {
                            final foto = fotoUrl.pengguna?.foto;
                            final hasFoto = foto != null &&
                                foto.trim().isNotEmpty &&
                                foto != 'avatar.png';
                            return hasFoto
                                ? Image.network(
                                    '${ApiConstants.baseUrl}${ApiConstants.fotoProfilPath}$foto',
                                    width: 112,
                                    height: 112,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) =>
                                        _EditAvatarFallback(
                                            name: fotoUrl.pengguna?.nama),
                                  )
                                : _EditAvatarFallback(
                                    name: fotoUrl.pengguna?.nama);
                          },
                          loading: () => Shimmer.fromColors(
                            baseColor: AuthPalette.wash,
                            highlightColor: AuthPalette.canvas,
                            child: Container(
                              width: 112,
                              height: 112,
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                          error: (_, __) => const _EditAvatarFallback(name: null),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 2,
                      right: 2,
                      child: InkWell(
                        onTap: () => _handleImageSelection(context),
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: const Color(0xFFBFFA01),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AuthPalette.surface,
                              width: 2.5,
                            ),
                          ),
                          child: const Center(
                            child: IqacsIcon(
                              IqacsIconType.scan,
                              size: 18,
                              color: Color(0xFF0D1D12),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const Gap(22),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: inputLabels.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AuthFieldLabel(label: inputLabels[index]),
                          const Gap(6),
                          TextFormField(
                            controller: controllers[index],
                            maxLines: index >= 3 ? 2 : 1,
                            style: GoogleFonts.poppins(
                              color: AuthPalette.ink,
                              fontSize: 15,
                            ),
                            decoration: InputDecoration(
                              hintText:
                                  'Masukkan ${inputLabels[index].toLowerCase()}',
                              hintStyle: GoogleFonts.poppins(
                                color: AuthPalette.inkMuted.withValues(alpha: 0.65),
                                fontSize: 14,
                              ),
                              filled: true,
                              fillColor: AuthPalette.canvas,
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 14.0,
                                horizontal: 14.0,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide:
                                    const BorderSide(color: AuthPalette.border),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: Color(0xFF42A510),
                                  width: 1.6,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const Gap(10),
                SizedBox(
                  width: double.infinity,
                  child: Consumer(builder: (context, ref, _) {
                    final isLoading = ref.watch(loadingProvider);
                    return ElevatedButton(
                      onPressed: isLoading
                          ? null
                          : () async {
                              ref.read(loadingProvider.notifier).state = true;
                              try {
                                final params = ParamsUpdateDatPengguna(
                                  email: controllers[1].text,
                                  notTelfon: controllers[2].text,
                                  namaLengkap: controllers[0].text,
                                  alamat: controllers[3].text,
                                  deskripsi: controllers[4].text,
                                );
                                final responseServer = await ref.read(
                                    updateDataPenggunaWithoutPhoto(params)
                                        .future);
                                if (context.mounted) {
                                  if (responseServer.message != null) {
                                    ref.invalidate(getDataPenggunaProvider);
                                    showSuccessSnackbar(
                                        context, responseServer.message!);
                                  } else {
                                    showErrorSnackbar(
                                        context, 'Gagal memperbarui data');
                                  }
                                }
                              } catch (e) {
                                if (context.mounted) {
                                  showErrorSnackbar(context,
                                      'Terjadi kesalahan: ${e.toString()}');
                                }
                              } finally {
                                ref.read(loadingProvider.notifier).state = false;
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AuthPalette.forest,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(50),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: isLoading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : Text(
                              'Simpan Perubahan',
                              style: GoogleFonts.poppins(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    );
                  }),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EditAvatarFallback extends StatelessWidget {
  final String? name;

  const _EditAvatarFallback({required this.name});

  @override
  Widget build(BuildContext context) {
    final initials = (name ?? '')
        .trim()
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .take(2)
        .map((e) => e[0].toUpperCase())
        .join();
    return Container(
      width: 112,
      height: 112,
      color: AuthPalette.wash,
      alignment: Alignment.center,
      child: Text(
        initials.isEmpty ? 'OP' : initials,
        style: GoogleFonts.poppins(
          color: AuthPalette.forest,
          fontSize: 34,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

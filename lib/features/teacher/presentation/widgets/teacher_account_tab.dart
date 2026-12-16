import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/teacher_strings.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../data/models/teacher_models.dart';
import '../cubit/teacher_workspace_cubit.dart';
import '../cubit/teacher_workspace_state.dart';
import 'teacher_ui.dart';

/// Account tab: teacher profile photo, personal info form, read-only account
/// details, save and logout actions.
class TeacherAccountTab extends StatefulWidget {
  const TeacherAccountTab({super.key, required this.workspace});

  final TeacherWorkspace workspace;

  @override
  State<TeacherAccountTab> createState() => _TeacherAccountTabState();
}

class _TeacherAccountTabState extends State<TeacherAccountTab> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _specialtyController;
  late final TextEditingController _addressController;
  final ValueNotifier<Uint8List?> _pickedBytes = ValueNotifier<Uint8List?>(
    null,
  );
  final ValueNotifier<bool> _removePhoto = ValueNotifier<bool>(false);
  String? _pickedFileName;

  static const int _maxPhotoBytes = 5 * 1024 * 1024;
  static const List<String> _allowedExtensions = <String>[
    'png',
    'jpg',
    'jpeg',
    'webp',
  ];

  @override
  void initState() {
    super.initState();
    final TeacherInfo teacher = widget.workspace.teacher;
    _nameController = TextEditingController(text: teacher.name);
    _phoneController = TextEditingController(text: teacher.phone);
    _specialtyController = TextEditingController(text: teacher.specialty);
    _addressController = TextEditingController(text: teacher.address);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _specialtyController.dispose();
    _addressController.dispose();
    _pickedBytes.dispose();
    _removePhoto.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _syncFromTeacher(TeacherInfo teacher) {
    _nameController.text = teacher.name;
    _phoneController.text = teacher.phone;
    _specialtyController.text = teacher.specialty;
    _addressController.text = teacher.address;
    _pickedFileName = null;
    _pickedBytes.value = null;
    _removePhoto.value = false;
  }

  Future<void> _pickPhoto() async {
    final bool saving = context
        .read<TeacherWorkspaceCubit>()
        .state
        .savingProfile;
    if (saving) return;
    try {
      final PlatformFile? file = await FilePicker.pickFile(
        type: FileType.image,
      );
      if (!mounted || file == null) return;
      final Uint8List bytes = await file.readAsBytes();
      if (!mounted) return;
      if (bytes.isEmpty) {
        _showMessage(TeacherStrings.photoEmpty);
        return;
      }
      if (bytes.length > _maxPhotoBytes) {
        _showMessage(TeacherStrings.photoTooLarge);
        return;
      }
      String extension = (file.extension ?? '').toLowerCase();
      if (extension.isEmpty && file.name.contains('.')) {
        extension = file.name.split('.').last.toLowerCase();
      }
      if (!_allowedExtensions.contains(extension)) {
        _showMessage(TeacherStrings.photoInvalid);
        return;
      }
      _pickedFileName = file.name;
      _removePhoto.value = false;
      _pickedBytes.value = bytes;
    } catch (_) {
      if (mounted) _showMessage(TeacherStrings.genericError);
    }
  }

  void _removePhotoDraft() {
    _pickedFileName = null;
    _pickedBytes.value = null;
    _removePhoto.value = true;
  }

  void _save() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<TeacherWorkspaceCubit>().updateProfile(
      name: _nameController.text,
      phone: _phoneController.text,
      specialty: _specialtyController.text,
      address: _addressController.text,
      photoBytes: _pickedBytes.value,
      photoFileName: _pickedFileName,
      removePhoto: _removePhoto.value,
    );
  }

  Future<void> _confirmLogout() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text(
            TeacherStrings.logoutConfirmTitle,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
          content: const Text(
            TeacherStrings.logoutConfirmMessage,
            style: TeacherText.body,
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text(TeacherStrings.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 38),
                shape: const StadiumBorder(),
                textStyle: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: const Text(TeacherStrings.logout),
            ),
          ],
        );
      },
    );
    if (confirmed == true && mounted) {
      await context.read<AuthCubit>().signOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TeacherWorkspaceCubit, TeacherWorkspaceState>(
      listenWhen:
          (TeacherWorkspaceState previous, TeacherWorkspaceState current) =>
              current.profileError != null ||
              current.profileSavedTick != previous.profileSavedTick,
      listener: (BuildContext context, TeacherWorkspaceState state) {
        if (state.profileError != null) {
          _showMessage(state.profileError!);
          context.read<TeacherWorkspaceCubit>().clearProfileFeedback();
          return;
        }
        _showMessage(TeacherStrings.profileSaved);
        final TeacherWorkspace? workspace = state.workspace;
        if (workspace != null) _syncFromTeacher(workspace.teacher);
      },
      builder: (BuildContext context, TeacherWorkspaceState state) {
        final TeacherWorkspace workspace = state.workspace ?? widget.workspace;
        final TeacherInfo teacher = workspace.teacher;
        final bool saving = state.savingProfile;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _buildProfileCard(workspace, teacher, saving),
              const SizedBox(height: 10),
              _buildPersonalCard(workspace, teacher, saving),
              const SizedBox(height: 12),
              SizedBox(
                height: 46,
                child: FilledButton.icon(
                  onPressed: saving ? null : _save,
                  style: FilledButton.styleFrom(
                    shape: const StadiumBorder(),
                    textStyle: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  icon: saving
                      ? const SizedBox(
                          width: 15,
                          height: 15,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.check_rounded, size: 18),
                  label: Text(
                    saving
                        ? TeacherStrings.savingProfile
                        : TeacherStrings.saveProfile,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 44,
                child: OutlinedButton.icon(
                  onPressed: saving ? null : _confirmLogout,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: TeacherTones.dangerFg,
                    side: BorderSide(
                      color: AppColors.danger.withValues(alpha: 0.28),
                    ),
                    shape: const StadiumBorder(),
                    textStyle: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  icon: const Icon(Icons.logout_rounded, size: 17),
                  label: const Text(TeacherStrings.logout),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                TeacherStrings.copyright,
                textAlign: TextAlign.center,
                style: TeacherText.small.copyWith(
                  fontSize: 9.5,
                  color: AppColors.subtle,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildProfileCard(
    TeacherWorkspace workspace,
    TeacherInfo teacher,
    bool saving,
  ) {
    final String specialty = teacher.specialty.trim();
    final String displayName = teacher.displayName;

    return TeacherCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              ValueListenableBuilder<Uint8List?>(
                valueListenable: _pickedBytes,
                builder: (BuildContext context, Uint8List? bytes, Widget? _) {
                  return ValueListenableBuilder<bool>(
                    valueListenable: _removePhoto,
                    builder: (BuildContext context, bool removed, Widget? _) {
                      return TeacherAvatar(
                        name: displayName,
                        photoUrl: removed ? '' : teacher.photoUrl,
                        bytes: bytes,
                        size: 58,
                      );
                    },
                  );
                },
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      specialty.isEmpty
                          ? TeacherStrings.teacherRole
                          : specialty,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TeacherText.caption,
                    ),
                    const SizedBox(height: 5),
                    TeacherBadge(
                      label: teacher.isActive
                          ? TeacherStrings.accountStatusActive
                          : TeacherStrings.accountStatusInactive,
                      foreground: teacher.isActive
                          ? TeacherTones.successFg
                          : TeacherTones.neutralFg,
                      background: teacher.isActive
                          ? TeacherTones.successBg
                          : TeacherTones.neutralBg,
                      dot: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          ValueListenableBuilder<Uint8List?>(
            valueListenable: _pickedBytes,
            builder: (BuildContext context, Uint8List? bytes, Widget? _) {
              return ValueListenableBuilder<bool>(
                valueListenable: _removePhoto,
                builder: (BuildContext context, bool removed, Widget? _) {
                  final bool hasPhoto =
                      bytes != null ||
                      (!removed && teacher.photoUrl.trim().isNotEmpty);
                  return Row(
                    children: <Widget>[
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: saving ? null : _pickPhoto,
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 36),
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            shape: const StadiumBorder(),
                            side: const BorderSide(color: AppColors.border),
                            textStyle: const TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          icon: const Icon(
                            Icons.photo_camera_outlined,
                            size: 15,
                          ),
                          label: const Text(TeacherStrings.changePhoto),
                        ),
                      ),
                      if (hasPhoto) ...<Widget>[
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: saving ? null : _removePhotoDraft,
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 36),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                              foregroundColor: TeacherTones.dangerFg,
                              shape: const StadiumBorder(),
                              side: BorderSide(
                                color: AppColors.danger.withValues(alpha: 0.25),
                              ),
                              textStyle: const TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              size: 15,
                            ),
                            label: const Text(TeacherStrings.removePhoto),
                          ),
                        ),
                      ],
                    ],
                  );
                },
              );
            },
          ),
          const SizedBox(height: 6),
          const Text(
            TeacherStrings.photoHint,
            textAlign: TextAlign.center,
            style: TeacherText.small,
          ),
          const SizedBox(height: 10),
          const Divider(height: 1),
          const SizedBox(height: 9),
          Row(
            children: <Widget>[
              Expanded(
                child: _AccountSummary(
                  label: TeacherStrings.accountGroups,
                  value: '${workspace.groups.length}',
                ),
              ),
              Expanded(
                child: _AccountSummary(
                  label: TeacherStrings.accountStudents,
                  value: '${workspace.students.length}',
                ),
              ),
              Expanded(
                child: _AccountSummary(
                  label: TeacherStrings.accountLessons,
                  value: '${workspace.lessons.length}',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalCard(
    TeacherWorkspace workspace,
    TeacherInfo teacher,
    bool saving,
  ) {
    final String email = teacher.email.trim().isEmpty
        ? '—'
        : teacher.email.trim();

    return TeacherCard(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const Row(
              children: <Widget>[
                Icon(Icons.badge_outlined, size: 17, color: AppColors.primary),
                SizedBox(width: 6),
                Text(TeacherStrings.personalInfo, style: TeacherText.section),
              ],
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _nameController,
              enabled: !saving,
              textInputAction: TextInputAction.next,
              style: _fieldStyle,
              cursorColor: AppColors.primary,
              decoration: teacherInputDecoration(
                hint: TeacherStrings.fullNameHint,
                labelText: TeacherStrings.fullName,
              ),
              validator: (String? value) {
                if (value == null || value.trim().length < 3) {
                  return TeacherStrings.nameRequired;
                }
                return null;
              },
            ),
            const SizedBox(height: 9),
            TextFormField(
              controller: _phoneController,
              enabled: !saving,
              keyboardType: TextInputType.phone,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.left,
              textInputAction: TextInputAction.next,
              style: _fieldStyle,
              cursorColor: AppColors.primary,
              decoration: teacherInputDecoration(
                hint: TeacherStrings.phoneHint,
                labelText: TeacherStrings.phone,
                prefixIcon: Icons.phone_outlined,
              ),
            ),
            const SizedBox(height: 9),
            TextFormField(
              controller: _specialtyController,
              enabled: !saving,
              textInputAction: TextInputAction.next,
              style: _fieldStyle,
              cursorColor: AppColors.primary,
              decoration: teacherInputDecoration(
                hint: TeacherStrings.specialtyHint,
                labelText: TeacherStrings.specialty,
              ),
            ),
            const SizedBox(height: 9),
            TextFormField(
              controller: _addressController,
              enabled: !saving,
              textInputAction: TextInputAction.done,
              style: _fieldStyle,
              cursorColor: AppColors.primary,
              decoration: teacherInputDecoration(
                hint: TeacherStrings.addressHint,
                labelText: TeacherStrings.addressLabel,
              ),
            ),
            const SizedBox(height: 11),
            const Divider(height: 1),
            const SizedBox(height: 9),
            _ReadOnlyRow(
              icon: Icons.mail_outline_rounded,
              label: TeacherStrings.emailLabel,
              value: email,
              ltr: true,
            ),
            const SizedBox(height: 7),
            _ReadOnlyRow(
              icon: Icons.apartment_rounded,
              label: TeacherStrings.academyLabel,
              value: workspace.academy.displayName,
            ),
            const SizedBox(height: 7),
            const Text(TeacherStrings.readOnlyNote, style: TeacherText.small),
          ],
        ),
      ),
    );
  }

  static const TextStyle _fieldStyle = TextStyle(
    fontFamily: 'Cairo',
    fontSize: 12.5,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );
}

class _AccountSummary extends StatelessWidget {
  const _AccountSummary({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          value,
          style: const TextStyle(
            fontFamily: 'Cairo',
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppColors.primaryDark,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 1),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TeacherText.small,
        ),
      ],
    );
  }
}

class _ReadOnlyRow extends StatelessWidget {
  const _ReadOnlyRow({
    required this.icon,
    required this.label,
    required this.value,
    this.ltr = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool ltr;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Icon(icon, size: 16, color: AppColors.muted),
        const SizedBox(width: 8),
        Text(label, style: TeacherText.caption),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            value,
            textDirection: ltr ? TextDirection.ltr : null,
            textAlign: TextAlign.end,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
        ),
      ],
    );
  }
}

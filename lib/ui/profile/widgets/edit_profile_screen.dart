import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:yarn/domain/models/picked_media.dart';
import 'package:yarn/ui/core/attempt.dart';
import 'package:yarn/ui/core/profile_rules.dart';
import 'package:yarn/ui/core/theme.dart';
import 'package:yarn/ui/core/widgets/app_text_field.dart';
import 'package:yarn/ui/core/widgets/avatar.dart';
import 'package:yarn/ui/profile/view_models/edit_profile_view_model.dart';

/// Changes the current user's photo, name and handle.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _handle;

  @override
  void initState() {
    super.initState();
    final user = context.read<EditProfileViewModel>().user;
    _name = TextEditingController(text: user.name);
    _handle = TextEditingController(text: user.handle.substring(1));
  }

  @override
  void dispose() {
    _name.dispose();
    _handle.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final navigator = Navigator.of(context);
    FocusScope.of(context).unfocus();
    final viewModel = context.read<EditProfileViewModel>();
    final saved = await attempt(
      context,
      () => viewModel.save(name: _name.text, handle: _handle.text),
    );
    if (saved && navigator.mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<EditProfileViewModel>();
    final saving = viewModel.saving;

    return PopScope(
      canPop: !saving,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Edit profile',
            style: TextStyle(fontSize: 17.5, fontWeight: .w600),
          ),
          centerTitle: true,
          backgroundColor: YarnColors.page,
          systemOverlayStyle: SystemUiOverlayStyle.dark,
          leading: IconButton(
            tooltip: 'Close',
            onPressed: saving ? null : () => Navigator.of(context).pop(),
            icon: const Icon(CupertinoIcons.xmark, size: 21),
          ),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: maxContentWidth),
              child: Form(
                key: _form,
                child: ListView(
                  padding: const .all(pageMargin),
                  children: [
                    Center(child: _photo(viewModel)),
                    const SizedBox(height: 4),
                    Wrap(
                      alignment: .center,
                      children: [
                        TextButton(
                          onPressed: saving
                              ? null
                              : () => unawaited(
                                  attemptPick(context, viewModel.choosePhoto),
                                ),
                          child: Text(
                            viewModel.hasPhoto ? 'Change photo' : 'Add a photo',
                          ),
                        ),
                        if (viewModel.hasPhoto)
                          TextButton(
                            onPressed: saving ? null : viewModel.removePhoto,
                            style: TextButton.styleFrom(
                              foregroundColor: Theme.of(context)
                                  .colorScheme
                                  .error,
                            ),
                            child: const Text('Remove photo'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _name,
                      decoration: appFieldDecoration('Name'),
                      validator: checkName,
                      enabled: !saving,
                      textCapitalization: .words,
                      textInputAction: .next,
                      maxLength: 80,
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _handle,
                      decoration: appFieldDecoration('Handle')
                          .copyWith(prefixText: '@'),
                      validator: checkHandle,
                      enabled: !saving,
                      autocorrect: false,
                    ),
                    const SizedBox(height: 24),
                    SubmitButton(
                      label: 'Save',
                      busy: saving,
                      onPressed: () => unawaited(_save()),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _photo(EditProfileViewModel viewModel) {
    const size = 118.0;
    final picked = viewModel.newPhoto;
    return picked == null
        ? Avatar(viewModel.currentPhoto, size: size)
        : ClipOval(
            child: SizedBox.square(
              dimension: size,
              child: _PickedPhoto(picked, key: ObjectKey(picked)),
            ),
          );
  }
}

class _PickedPhoto extends StatefulWidget {
  const _PickedPhoto(this.photo, {super.key});

  final PickedMedia photo;

  @override
  State<_PickedPhoto> createState() => _PickedPhotoState();
}

class _PickedPhotoState extends State<_PickedPhoto> {
  late final Future<Uint8List> _bytes = widget.photo.readAsBytes();

  @override
  Widget build(BuildContext context) {
    const background = ColoredBox(color: YarnColors.brandTint);
    return FutureBuilder(
      future: _bytes,
      builder: (_, snapshot) => switch (snapshot.data) {
        null => background,
        final bytes => Image.memory(
          bytes,
          fit: .cover,
          semanticLabel: 'New photo',
          errorBuilder: (_, _, _) => background,
        ),
      },
    );
  }
}

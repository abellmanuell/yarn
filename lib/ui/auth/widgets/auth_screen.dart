import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:yarn/ui/core/profile_rules.dart';
import 'package:yarn/ui/auth/view_models/auth_view_model.dart';
import 'package:yarn/ui/core/theme.dart';
import 'package:yarn/ui/core/widgets/app_text_field.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _handle = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    for (final field in [_name, _handle, _email, _password]) {
      field.dispose();
    }
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    unawaited(
      context.read<AuthViewModel>().submit(
        name: _name.text,
        handle: _handle.text,
        email: _email.text,
        password: _password.text,
      ),
    );
  }

  void _switchMode() {
    _form.currentState!.reset();
    context.read<AuthViewModel>().switchMode();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<AuthViewModel>();
    final signUp = viewModel.isSignUp;
    final error = viewModel.error;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: .dark,
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const .all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Form(
                  key: _form,
                  child: AutofillGroup(
                    child: Column(
                      crossAxisAlignment: .stretch,
                      spacing: 14,
                      children: [
                        const Text(
                          'Yarn',
                          textAlign: .center,
                          style: TextStyle(
                            fontSize: 40,
                            fontWeight: .w700,
                            color: YarnColors.accent,
                          ),
                        ),
                        Padding(
                          padding: const .only(bottom: 14),
                          child: Text(
                            signUp ? 'Create your account' : 'Welcome back',
                            textAlign: .center,
                            style: const TextStyle(
                              fontSize: 17,
                              color: YarnColors.muted,
                            ),
                          ),
                        ),
                        if (signUp) ...[
                          TextFormField(
                            controller: _name,
                            decoration: appFieldDecoration('Name'),
                            validator: checkName,
                            textCapitalization: .words,
                            textInputAction: .next,
                            autofillHints: const [AutofillHints.name],
                            maxLength: 80,
                            buildCounter: _noCounter,
                          ),
                          TextFormField(
                            controller: _handle,
                            decoration: appFieldDecoration('Handle')
                                .copyWith(prefixText: '@'),
                            validator: checkHandle,
                            autocorrect: false,
                            textInputAction: .next,
                            autofillHints: const [AutofillHints.newUsername],
                          ),
                        ],
                        TextFormField(
                          controller: _email,
                          decoration: appFieldDecoration('Email'),
                          validator: AuthViewModel.checkEmail,
                          keyboardType: .emailAddress,
                          autocorrect: false,
                          textInputAction: .next,
                          autofillHints: const [AutofillHints.email],
                        ),
                        TextFormField(
                          controller: _password,
                          decoration: appFieldDecoration('Password'),
                          validator: signUp
                              ? AuthViewModel.checkNewPassword
                              : AuthViewModel.checkPassword,
                          obscureText: true,
                          textInputAction: .done,
                          onFieldSubmitted: (_) => _submit(),
                          autofillHints: [
                            signUp
                                ? AutofillHints.newPassword
                                : AutofillHints.password,
                          ],
                        ),
                        if (error != null)
                          Semantics(
                            liveRegion: true,
                            child: Text(
                              error,
                              textAlign: .center,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                              ),
                            ),
                          ),
                        SubmitButton(
                          label: signUp ? 'Create account' : 'Sign in',
                          busy: viewModel.busy,
                          onPressed: _submit,
                        ),
                        TextButton(
                          onPressed: viewModel.busy ? null : _switchMode,
                          child: Text(
                            signUp
                                ? 'I already have an account'
                                : 'Create an account',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static Widget? _noCounter(
    BuildContext context, {
    required int currentLength,
    required int? maxLength,
    required bool isFocused,
  }) => null;
}

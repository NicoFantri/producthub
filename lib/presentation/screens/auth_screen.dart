import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_tokens.dart';
import '../../core/utils/validators.dart';
import '../providers/product_provider.dart';
import '../routes/app_routes.dart';
import '../widgets/app_feedback.dart';
import '../widgets/circular_icon_button.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({
    super.key,
    this.navigateToHomeOnSuccess = false,
  });

  final bool navigateToHomeOnSuccess;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isLoginMode = false;
  bool _obscurePassword = true;
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _toggleMode() {
    setState(() {
      _isLoginMode = !_isLoginMode;
      _autovalidateMode = AutovalidateMode.disabled;
      _formKey.currentState?.reset();
    });
  }

  void _submit() {
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) {
      if (_autovalidateMode == AutovalidateMode.disabled) {
        setState(() => _autovalidateMode = AutovalidateMode.onUserInteraction);
      }
      return;
    }

    FocusScope.of(context).unfocus();
    final provider = context.read<ProductProvider>();

    final result = _isLoginMode
        ? provider.loginAccount(
            email: _emailController.text,
            password: _passwordController.text,
          )
        : provider.registerAccount(
            name: _nameController.text,
            email: _emailController.text,
            password: _passwordController.text,
          );

    AppFeedback.show(
      context,
      isError: !result.isSuccess,
      message: result.message ?? 'Done.',
    );

    if (result.isSuccess) {
      if (widget.navigateToHomeOnSuccess) {
        Navigator.of(context).pushNamedAndRemoveUntil(
          AppRoutes.productList,
          (_) => false,
        );
      } else {
        Navigator.of(context).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final title = _isLoginMode ? 'Sign In' : 'Create Account';

    return Scaffold(
      appBar: AppBar(
        leadingWidth: 66,
        leading: const AppBarBackButton(),
        title: Text(title),
      ),
      body: Form(
        key: _formKey,
        autovalidateMode: _autovalidateMode,
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    _isLoginMode
                        ? 'Welcome back to ProductHub'
                        : 'Register your ProductHub profile',
                    style: theme.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    _isLoginMode
                        ? 'Sign in with your registered email and password.'
                        : 'Create a session profile to manage your catalog preferences.',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  if (!_isLoginMode) ...[
                    TextFormField(
                      controller: _nameController,
                      textInputAction: TextInputAction.next,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Full Name',
                        hintText: 'e.g. Alex Morgan',
                      ),
                      validator: ProductValidators.validateFullName,
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  TextFormField(
                    controller: _emailController,
                    textInputAction: TextInputAction.next,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email Address',
                      hintText: 'you@example.com',
                    ),
                    validator: ProductValidators.validateEmail,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    textInputAction: _isLoginMode
                        ? TextInputAction.done
                        : TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      hintText: 'Minimum 6 characters',
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() => _obscurePassword = !_obscurePassword);
                        },
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          size: AppIconSize.sm,
                        ),
                      ),
                    ),
                    validator: ProductValidators.validatePassword,
                  ),
                  if (!_isLoginMode) ...[
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _confirmPasswordController,
                      obscureText: _obscurePassword,
                      textInputAction: TextInputAction.done,
                      decoration: const InputDecoration(
                        labelText: 'Confirm Password',
                        hintText: 'Re-enter your password',
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please confirm your password.';
                        }
                        if (value != _passwordController.text) {
                          return 'Passwords do not match.';
                        }
                        return null;
                      },
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  FilledButton(
                    onPressed: _submit,
                    child: Text(_isLoginMode ? 'Login' : 'Register'),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          _isLoginMode
                              ? "Don't have an account?"
                              : 'Already have an account?',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                      TextButton(
                        onPressed: _toggleMode,
                        child: Text(_isLoginMode ? 'Register' : 'Login'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

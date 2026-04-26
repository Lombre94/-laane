import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';
import '../providers/user_provider.dart';

class RegisterScreen extends StatefulWidget {
  final bool isBlocked;
  final VoidCallback? onSuccess;

  const RegisterScreen({super.key, this.isBlocked = false, this.onSuccess});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  bool _loading = false;
  bool _obscurePassword = true;
  bool _verificationPending = false;
  String? _error;

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _loading = true; _error = null; });

    final userProvider = context.read<UserProvider>();
    final err = await userProvider.register(
      firstName: _firstNameCtrl.text.trim(),
      lastName: _lastNameCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      password: _passwordCtrl.text,
    );

    if (!mounted) return;
    setState(() { _loading = false; });

    if (err != null) {
      setState(() { _error = err; });
    } else {
      setState(() { _verificationPending = true; });
    }
  }

  Future<void> _checkVerification() async {
    setState(() { _loading = true; });
    final verified = await context.read<UserProvider>().checkEmailVerification();
    if (!mounted) return;
    setState(() { _loading = false; });

    if (verified) {
      if (widget.onSuccess != null) {
        widget.onSuccess!();
      } else if (widget.isBlocked) {
        Navigator.of(context).popUntil((r) => r.isFirst);
      } else {
        Navigator.pop(context);
      }
    } else {
      final isFr = context.read<LanguageProvider>().languageCode == 'fr';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(isFr
            ? 'Email pas encore vérifié. Vérifie ta boîte mail.'
            : 'Email not verified yet. Check your inbox.'),
        backgroundColor: Colors.orange,
        behavior: SnackBarBehavior.floating,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isFr = context.watch<LanguageProvider>().languageCode == 'fr';

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: widget.isBlocked
          ? null
          : AppBar(
              backgroundColor: const Color(0xFF4A3AFF),
              leading: IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
              title: Text(
                isFr ? 'Créer un compte' : 'Create account',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
              ),
            ),
      body: SafeArea(
        child: _verificationPending
            ? _buildVerificationPending(isFr)
            : _buildForm(isFr),
      ),
    );
  }

  Widget _buildForm(bool isFr) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.isBlocked) ...[
              const SizedBox(height: 16),
              Text(
                isFr ? 'Crée ton compte gratuit' : 'Create your free account',
                style: const TextStyle(
                    fontSize: 24, fontWeight: FontWeight.w800, color: Color(0xFF1F2937)),
              ),
              const SizedBox(height: 8),
              Text(
                isFr
                    ? 'Pour continuer à utiliser Laane sans limite.'
                    : 'To keep using Laane without limits.',
                style: const TextStyle(color: Color(0xFF6B7280), fontSize: 14),
              ),
              const SizedBox(height: 24),
            ],
            Row(children: [
              Expanded(child: _field(_firstNameCtrl, isFr ? 'Prénom' : 'First name',
                  Icons.person_outline, required: true)),
              const SizedBox(width: 12),
              Expanded(child: _field(_lastNameCtrl, isFr ? 'Nom' : 'Last name',
                  Icons.person_outline, required: true)),
            ]),
            const SizedBox(height: 16),
            _field(_phoneCtrl, isFr ? 'Téléphone' : 'Phone', Icons.phone_outlined,
                keyboardType: TextInputType.phone),
            const SizedBox(height: 16),
            _field(_emailCtrl, 'Email', Icons.email_outlined,
                keyboardType: TextInputType.emailAddress, required: true,
                validator: (v) {
                  if (v == null || !v.contains('@')) {
                    return isFr ? 'Email invalide' : 'Invalid email';
                  }
                  return null;
                }),
            const SizedBox(height: 16),
            _passwordField(isFr),
            if (_error != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFEF5350).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(children: [
                  const Icon(Icons.error_outline, color: Color(0xFFEF5350), size: 18),
                  const SizedBox(width: 8),
                  Expanded(child: Text(_error!,
                      style: const TextStyle(color: Color(0xFFEF5350), fontSize: 13))),
                ]),
              ),
            ],
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4A3AFF),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: _loading
                    ? const SizedBox(
                        width: 20, height: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : Text(
                        isFr ? 'Créer mon compte' : 'Create account',
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVerificationPending(bool isFr) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: const Color(0xFF4A3AFF).withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.mark_email_unread_outlined,
                size: 44, color: Color(0xFF4A3AFF)),
          ),
          const SizedBox(height: 28),
          Text(
            isFr ? 'Vérifie ton email' : 'Check your email',
            style: const TextStyle(
                fontSize: 22, fontWeight: FontWeight.w800, color: Color(0xFF1F2937)),
          ),
          const SizedBox(height: 12),
          Text(
            isFr
                ? 'Un lien de vérification a été envoyé à ${_emailCtrl.text}.\nClique sur le lien, puis reviens ici.'
                : 'A verification link was sent to ${_emailCtrl.text}.\nClick the link, then come back here.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF6B7280), fontSize: 14, height: 1.6),
          ),
          const SizedBox(height: 36),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _loading ? null : _checkVerification,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4A3AFF),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              child: _loading
                  ? const SizedBox(
                      width: 20, height: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : Text(
                      isFr ? 'J\'ai vérifié mon email' : 'I\'ve verified my email',
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w700)),
            ),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () => context.read<UserProvider>().resendVerificationEmail(),
            child: Text(
              isFr ? 'Renvoyer l\'email' : 'Resend email',
              style: const TextStyle(color: Color(0xFF4A3AFF)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _field(
    TextEditingController ctrl,
    String label,
    IconData icon, {
    TextInputType? keyboardType,
    bool required = false,
    String? Function(String?)? validator,
  }) {
    final isFr = context.read<LanguageProvider>().languageCode == 'fr';
    return TextFormField(
      controller: ctrl,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide:
                const BorderSide(color: Color(0xFF4A3AFF), width: 1.5)),
      ),
      validator: validator ??
          (required
              ? (v) => (v == null || v.trim().isEmpty)
                  ? (isFr ? 'Champ requis' : 'Required field')
                  : null
              : null),
    );
  }

  Widget _passwordField(bool isFr) {
    return TextFormField(
      controller: _passwordCtrl,
      obscureText: _obscurePassword,
      decoration: InputDecoration(
        labelText: isFr ? 'Mot de passe' : 'Password',
        prefixIcon: const Icon(Icons.lock_outline, size: 20),
        suffixIcon: IconButton(
          icon: Icon(
              _obscurePassword ? Icons.visibility_off : Icons.visibility,
              size: 20),
          onPressed: () =>
              setState(() => _obscurePassword = !_obscurePassword),
        ),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide:
                const BorderSide(color: Color(0xFF4A3AFF), width: 1.5)),
      ),
      validator: (v) {
        if (v == null || v.length < 6) {
          return isFr
              ? 'Au moins 6 caractères'
              : 'At least 6 characters';
        }
        return null;
      },
    );
  }
}

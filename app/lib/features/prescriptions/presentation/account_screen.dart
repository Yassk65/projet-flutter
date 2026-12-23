import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sante_faso/core/config/app_config.dart';
import 'package:sante_faso/core/errors/app_failure.dart';
import 'package:sante_faso/core/widgets/state_views.dart';
import 'package:sante_faso/features/prescriptions/presentation/prescription_providers.dart';

class AccountScreen extends ConsumerStatefulWidget {
  const AccountScreen({super.key});

  @override
  ConsumerState<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends ConsumerState<AccountScreen> {
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isRegisterMode = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final id = _identifierController.text.trim();
    final pwd = _passwordController.text;
    if (id.length < 4 || pwd.length < 8) {
      setState(
        () => _error =
            'Identifiant (≥ 4 caractères) et mot de passe (≥ 8 caractères) requis.',
      );
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      final api = ref.read(backendApiClientProvider);
      if (_isRegisterMode) {
        await api.register(identifier: id, password: pwd);
      } else {
        await api.login(identifier: id, password: pwd);
      }
      ref.invalidate(signedInIdentifierProvider);
      ref.invalidate(backendHealthProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isRegisterMode ? 'Compte créé et connecté.' : 'Connexion réussie.',
          ),
        ),
      );
      setState(() => _busy = false);
    } on AppFailure catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = e.userMessage;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = 'Impossible de joindre le serveur backend.';
      });
    }
  }

  Future<void> _logout() async {
    setState(() => _busy = true);
    await ref.read(backendApiClientProvider).logout();
    ref.invalidate(signedInIdentifierProvider);
    if (!mounted) return;
    setState(() => _busy = false);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Déconnecté.')));
  }

  Future<void> _deleteServerAccountOnly() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer le compte serveur ?'),
        content: const Text(
          'Votre compte et vos consentements côté serveur seront supprimés immédiatement. '
          'Vos données locales sur ce téléphone resteront intactes.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
              foregroundColor: Theme.of(ctx).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Supprimer le compte'),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(backendApiClientProvider).deleteServerAccount();
      ref.invalidate(signedInIdentifierProvider);
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Compte supprimé côté serveur.')),
      );
    } on AppFailure catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = e.userMessage;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final signedInAsync = ref.watch(signedInIdentifierProvider);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Compte (scan IA)')),
      body: signedInAsync.when(
        loading: () => const AppLoadingView(),
        error: (_, _) => AppErrorView(
          message: 'Impossible de lire l\'état du compte.',
          onRetry: () => ref.invalidate(signedInIdentifierProvider),
        ),
        data: (identifier) {
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Compte facultatif',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'En V1, le compte sert uniquement au scan d\'ordonnance par IA, '
                        'au suivi de votre consentement et à la suppression côté serveur. '
                        'Vos rappels et votre carnet restent 100 % locaux et hors ligne.',
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Serveur configuré : ${AppConfig.validatedApiBaseUrl ?? 'Invalide (HTTPS requis en release)'}',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              if (identifier != null && identifier.isNotEmpty) ...[
                Card(
                  color: scheme.primaryContainer,
                  child: ListTile(
                    leading: Icon(
                      Icons.verified_user_outlined,
                      color: scheme.onPrimaryContainer,
                    ),
                    title: Text(
                      'Connecté en tant que',
                      style: TextStyle(color: scheme.onPrimaryContainer),
                    ),
                    subtitle: Text(
                      identifier,
                      style: TextStyle(
                        color: scheme.onPrimaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: _busy ? null : _logout,
                  icon: const Icon(Icons.logout),
                  label: const Text('Se déconnecter'),
                ),
                const SizedBox(height: 12),
                TextButton.icon(
                  onPressed: _busy ? null : _deleteServerAccountOnly,
                  icon: Icon(Icons.delete_forever, color: scheme.error),
                  label: Text(
                    'Supprimer uniquement mon compte serveur',
                    style: TextStyle(color: scheme.error),
                  ),
                ),
              ] else ...[
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: false, label: Text('Connexion')),
                    ButtonSegment(value: true, label: Text('Créer un compte')),
                  ],
                  selected: {_isRegisterMode},
                  onSelectionChanged: (s) => setState(() {
                    _isRegisterMode = s.first;
                    _error = null;
                  }),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _identifierController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email ou numéro de téléphone',
                    prefixIcon: Icon(Icons.alternate_email),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Mot de passe (8 caractères min.)',
                    prefixIcon: Icon(Icons.password_outlined),
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _error!,
                    style: TextStyle(
                      color: scheme.error,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: _busy ? null : _submit,
                  icon: Icon(_isRegisterMode ? Icons.person_add : Icons.login),
                  label: Text(
                    _busy
                        ? 'Connexion…'
                        : (_isRegisterMode
                              ? 'Créer mon compte'
                              : 'Se connecter'),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sante_faso/core/errors/app_failure.dart';
import 'package:sante_faso/core/widgets/sky.dart';
import 'package:sante_faso/core/widgets/state_views.dart';
import 'package:sante_faso/core/widgets/ui_kit.dart';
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
  bool _hidePassword = true;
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
        () => _error = 'Identifiant (≥ 4 caractères) et mot de passe (≥ 8 caractères) requis.',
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
      showMessage(
        context,
        _isRegisterMode ? 'Compte créé et connecté.' : 'Connexion réussie.',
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
        _error = 'Impossible de joindre le serveur. Vérifiez votre connexion.';
      });
    }
  }

  Future<void> _logout() async {
    setState(() => _busy = true);
    await ref.read(backendApiClientProvider).logout();
    ref.invalidate(signedInIdentifierProvider);
    if (!mounted) return;
    setState(() => _busy = false);
    showMessage(context, 'Déconnecté.');
  }

  Future<void> _deleteServerAccountOnly() async {
    final confirm = await confirmDestructive(
      context,
      title: 'Supprimer le compte serveur ?',
      message:
          'Votre compte et vos consentements côté serveur seront supprimés immédiatement. '
          'Vos données locales sur ce téléphone resteront intactes.',
      confirmLabel: 'Supprimer le compte',
    );
    if (!confirm) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(backendApiClientProvider).deleteServerAccount();
      ref.invalidate(signedInIdentifierProvider);
      if (!mounted) return;
      setState(() => _busy = false);
      showMessage(context, 'Compte supprimé côté serveur.');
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

    return SkyPage(
      header: const SkyHeader(
        back: true,
        title: 'Compte (scan IA)',
      ),
      children: signedInAsync.when(
        loading: () => const [AppLoadingView()],
        error: (_, _) => [
          AppErrorView(
            message: 'Impossible de lire l\'état du compte.',
            onRetry: () => ref.invalidate(signedInIdentifierProvider),
          ),
        ],
        data: (identifier) => [
          const Notice(
            tone: Tone.info,
            title: 'Compte facultatif',
            message:
                'Il sert seulement à analyser une photo d\'ordonnance. '
                'Vos rappels et votre carnet restent sur ce téléphone.',
          ),
          const SizedBox(height: 12),
          const _ServiceStatus(),
          const SizedBox(height: 18),
          if (identifier != null && identifier.isNotEmpty) ...[
            TileGroup(
              children: [
                ListTile(
                  leading: const Icon(Icons.verified_user_outlined),
                  title: const Text('Connecté en tant que'),
                  subtitle: Text(identifier),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SecondaryButton(
              onPage: true,
              onPressed: _busy ? null : _logout,
              icon: Icons.logout,
              label: 'Se déconnecter',
            ),
            const SizedBox(height: 10),
            SecondaryButton(
              onPage: true,
              color: scheme.error,
              onPressed: _busy ? null : _deleteServerAccountOnly,
              icon: Icons.delete_forever_outlined,
              label: 'Supprimer uniquement mon compte serveur',
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Notice.error(_error!),
            ],
          ] else ...[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (register, label) in const [
                  (false, 'J\'ai un compte'),
                  (true, 'Créer un compte'),
                ])
                  ChoicePill(
                    selected: _isRegisterMode == register,
                    label: label,
                    onSelected: (_) => setState(() {
                      _isRegisterMode = register;
                      _error = null;
                    }),
                  ),
              ],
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
              obscureText: _hidePassword,
              decoration: InputDecoration(
                labelText: 'Mot de passe',
                helperText: '8 caractères au minimum',
                suffixIcon: IconButton(
                  tooltip: _hidePassword
                      ? 'Afficher le mot de passe'
                      : 'Masquer le mot de passe',
                  onPressed: () =>
                      setState(() => _hidePassword = !_hidePassword),
                  icon: Icon(
                    _hidePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                ),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Notice.error(_error!),
            ],
            const SizedBox(height: 18),
            PrimaryButton(
              label: _isRegisterMode ? 'Créer mon compte' : 'Se connecter',
              busyLabel: 'Connexion au serveur…',
              icon: _isRegisterMode ? Icons.person_add_outlined : Icons.login,
              busy: _busy,
              onPressed: _submit,
            ),
          ],
        ],
      ),
    );
  }
}

/// État réel du serveur (`GET /health`), pour savoir si l'analyse est possible
/// avant de saisir un mot de passe ou de prendre une photo.
class _ServiceStatus extends ConsumerWidget {
  const _ServiceStatus();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final health = ref.watch(backendHealthProvider);
    return Align(
      alignment: Alignment.centerLeft,
      child: health.when(
        skipLoadingOnRefresh: false,
        loading: () => const StatusBadge(
          tone: Tone.neutral,
          icon: Icons.sync,
          label: 'Vérification du serveur…',
        ),
        data: (info) => StatusBadge(
          tone: Tone.success,
          icon: Icons.cloud_done_outlined,
          label: 'Serveur joignable. ${info.aiProviderLabel}',
        ),
        error: (_, _) => Notice(
          tone: Tone.attention,
          icon: Icons.cloud_off,
          message: 'Serveur injoignable pour le moment. Vos rappels et votre carnet fonctionnent.',
          actions: [
            OutlinedButton(
              onPressed: () => ref.invalidate(backendHealthProvider),
              child: const Text('Vérifier à nouveau'),
            ),
          ],
        ),
      ),
    );
  }
}

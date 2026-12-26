import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../app_info.dart';
import '../core/core_controller.dart';
import '../core/updates.dart';
import '../l10n/app_localizations.dart';
import '../platform.dart';
import 'nova.dart';
import 'widgets.dart';

/// NOVA VPN's introduction, versions, update check, source link, and data
/// folder. The informational cards are visual only; connection and account
/// behavior stays in [CoreController] and the core.
class AboutPage extends StatefulWidget {
  const AboutPage({super.key, required this.core});

  final CoreController core;

  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage> {
  bool _checking = false;
  String? _result;
  Release? _release;

  @override
  void initState() {
    super.initState();
    _release = Updates.available.value;
  }

  Future<void> _check() async {
    final l = AppLocalizations.of(context);
    if (githubRepo.isEmpty) {
      setState(() => _result = l.repoNotSet);
      return;
    }
    setState(() {
      _checking = true;
      _result = null;
      _release = null;
    });
    try {
      final release = await checkForUpdate(
        check: UpdateCheck.manual,
        proxy: updateProxy(widget.core.status),
        onAnnouncements: Updates.receiveAnnouncements,
      );
      Updates.found(release, check: UpdateCheck.manual);
      if (!mounted) return;
      setState(() {
        _release = release;
        _result = release == null
            ? l.upToDate
            : release.mandatory
            ? l.updateRequired(release.version)
            : l.updateAvailable(release.version);
      });
    } on Exception catch (e) {
      // No connection, a timeout, or a refused handshake: say so in words,
      // not as the exception's text.
      if (mounted) {
        setState(
          () => _result = isNetworkError(e)
              ? l.updateCheckNoNetwork
              : l.updateCheckFailed('$e'),
        );
      }
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final status = widget.core.status;
    // Link to NOVA's source without changing the signed update feed in
    // app_info.dart.
    const github = 'https://github.com/amirabbasbakhtiary282-cmd/Nova-VPN';
    return ListView(
      padding: pagePadding(context),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1080),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PageTitle(l.navAbout),
                const SizedBox(height: 20),
                _AboutHero(l: l),
                const SizedBox(height: 16),
                _AboutSection(
                  key: const Key('about-intro'),
                  title: l.aboutIntroTitle,
                  icon: Icons.auto_awesome_rounded,
                  child: Text(
                    l.aboutIntroBody,
                    style: _aboutBodyStyle(context),
                  ),
                ),
                const SizedBox(height: 16),
                _AboutSection(
                  key: const Key('about-features'),
                  title: l.aboutFeaturesTitle,
                  icon: Icons.grid_view_rounded,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      const gap = 12.0;
                      final available = constraints.hasBoundedWidth
                          ? constraints.maxWidth
                          : 640.0;
                      final width = available >= 700
                          ? (available - gap) / 2
                          : available;
                      return Wrap(
                        spacing: gap,
                        runSpacing: gap,
                        children: [
                          _AboutFeature(
                            icon: Icons.touch_app_rounded,
                            text: l.aboutFeatureSimple,
                            width: width,
                            color: NovaColors.electricBlue,
                          ),
                          _AboutFeature(
                            icon: Icons.sync_rounded,
                            text: l.aboutFeatureReliable,
                            width: width,
                            color: NovaColors.iceCyan,
                          ),
                          _AboutFeature(
                            icon: Icons.brightness_auto_rounded,
                            text: l.aboutFeatureThemes,
                            width: width,
                            color: NovaColors.violet,
                          ),
                          _AboutFeature(
                            icon: Icons.tune_rounded,
                            text: l.aboutFeatureControls,
                            width: width,
                            color: NovaColors.electricBlue,
                          ),
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                _AboutSection(
                  key: const Key('about-technology'),
                  title: l.aboutTechnologyTitle,
                  icon: Icons.memory_rounded,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l.aboutTechnologyBody,
                        style: _aboutBodyStyle(context),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final name in _openSourceNames)
                            Pill(name, color: Theme.of(context).colorScheme.primary),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        l.aboutOpenSourceBody,
                        style: _aboutBodyStyle(context),
                      ),
                      const SizedBox(height: 14),
                      _AboutDetail(
                        label: l.aboutLicenseLabel,
                        value: 'GPL-3.0',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _AboutSection(
                  key: const Key('about-privacy'),
                  title: l.aboutPrivacyTitle,
                  icon: Icons.privacy_tip_outlined,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l.aboutPrivacyBody,
                        style: _aboutBodyStyle(context),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary
                              .withValues(
                                alpha: Theme.of(context).brightness ==
                                        Brightness.dark
                                    ? 0.08
                                    : 0.05,
                              ),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Theme.of(context).colorScheme.primary
                                .withValues(alpha: 0.18),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.visibility_outlined,
                              size: 20,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                l.aboutPrivacyNote,
                                style: _aboutBodyStyle(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _AboutSection(
                  key: const Key('about-developer'),
                  title: l.aboutDeveloperTitle,
                  icon: Icons.person_outline_rounded,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _AboutDetail(
                        label: l.aboutDeveloperLabel,
                        value: 'AmirAbbas Bakhtiary',
                      ),
                      const Divider(height: 24),
                      _AboutDetail(
                        label: l.appVersionLabel,
                        value: appVersion,
                      ),
                      const Divider(height: 24),
                      _AboutDetail(
                        label: l.coreVersionLabel,
                        value: status?.version ?? '—',
                      ),
                      const SizedBox(height: 20),
                      _AboutAction(
                        title: l.checkUpdates,
                        buttonLabel: _checking
                            ? l.checkingUpdates
                            : l.checkUpdates,
                        icon: Icons.update_rounded,
                        loading: _checking,
                        onPressed: _checking ? null : _check,
                      ),
                      if (_result != null) ...[
                        const SizedBox(height: 10),
                        Text(_result!, style: _aboutMutedStyle(context)),
                      ],
                      if (_release case final release?) ...[
                        const SizedBox(height: 12),
                        _UpdateAction(core: widget.core, release: release),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _AboutSection(
                  key: const Key('about-project-links'),
                  title: l.sourceCode,
                  icon: Icons.code_rounded,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _AboutAction(
                        title: l.sourceCode,
                        subtitle: github,
                        subtitleLtr: true,
                        buttonLabel: 'GitHub',
                        icon: Icons.open_in_new_rounded,
                        onPressed: () => openLink(context, github),
                      ),
                      if (Platform.isAndroid) ...[
                        const Divider(height: 24),
                        _AboutAction(
                          title: l.webDashboard,
                          subtitle: l.webDashboardHint,
                          buttonLabel: l.webDashboardOpen,
                          icon: Icons.open_in_new_rounded,
                          onPressed: () => runShowingErrors(
                            context,
                            () async =>
                                openUrl('${await widget.core.dashboardLink()}'),
                          ),
                        ),
                      ],
                      // The data folder is not exposed on a phone, where it
                      // is the app's private storage.
                      if (!Platform.isAndroid &&
                          status != null &&
                          status.dataDir.isNotEmpty) ...[
                        const Divider(height: 24),
                        _AboutAction(
                          title: l.dataFolder,
                          subtitle: status.dataDir,
                          subtitleLtr: true,
                          buttonLabel: l.openFolder,
                          icon: Icons.folder_open_rounded,
                          onPressed: () =>
                              runShowingErrors(context, widget.core.openFolder),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// The NOVA hero: the supplied mark, the independent brand, and a restrained
/// blue/violet glass wash that works in both light and dark themes.
class _AboutHero extends StatelessWidget {
  const _AboutHero({required this.l});

  final AppLocalizations l;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    return GlassPanel(
      padding: const EdgeInsets.all(22),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              theme.colorScheme.primary.withValues(
                alpha: dark ? 0.16 : 0.07,
              ),
              NovaColors.violet.withValues(alpha: dark ? 0.10 : 0.05),
            ],
          ),
        ),
        child: Column(
          children: [
            const AppLogo(size: 84),
            const SizedBox(height: 16),
            Text(
              l.appTitle,
              textAlign: TextAlign.center,
              textDirection: TextDirection.ltr,
              style: theme.textTheme.headlineMedium?.copyWith(
                color: theme.colorScheme.onSurface,
                fontFamily: 'Inter',
                fontWeight: FontWeight.w700,
                letterSpacing: -0.8,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l.aboutTagline,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleSmall?.copyWith(
                color: _aboutAccent(context, NovaColors.iceCyan),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              l.unofficialNote,
              textAlign: TextAlign.center,
              style: _aboutMutedStyle(context),
            ),
          ],
        ),
      ),
    );
  }
}

/// A titled glass card used for each short About section.
class _AboutSection extends StatelessWidget {
  const _AboutSection({
    super.key,
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GlassPanel(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  size: 19,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

/// One concise feature card. The parent chooses one or two columns according
/// to the available width, so long translations never force a fixed grid.
class _AboutFeature extends StatelessWidget {
  const _AboutFeature({
    required this.icon,
    required this.text,
    required this.width,
    required this.color,
  });

  final IconData icon;
  final String text;
  final double width;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = _aboutAccent(context, color);
    return SizedBox(
      width: width,
      child: GlassPanel(
        padding: const EdgeInsets.all(14),
        radius: 14,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.13),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(icon, size: 18, color: accent),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                style: theme.textTheme.bodyMedium?.copyWith(
                  height: 1.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A label/value row which stacks on a narrow phone instead of squeezing
/// translated labels and Latin versions or names into one line.
class _AboutDetail extends StatelessWidget {
  const _AboutDetail({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final labelText = Text(
          label,
          style: theme.textTheme.titleSmall,
        );
        final valueText = Text(
          value,
          textAlign: TextAlign.end,
          textDirection: TextDirection.ltr,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        );
        if (constraints.maxWidth < 380) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [labelText, const SizedBox(height: 4), valueText],
          );
        }
        return Row(
          children: [
            Expanded(child: labelText),
            const SizedBox(width: 12),
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: valueText,
              ),
            ),
          ],
        );
      },
    );
  }
}

/// An existing About action with a responsive text/button layout. It keeps
/// update, source, dashboard, and folder controls available on every screen.
class _AboutAction extends StatelessWidget {
  const _AboutAction({
    required this.title,
    required this.buttonLabel,
    required this.onPressed,
    this.subtitle,
    this.subtitleLtr = false,
    this.icon = Icons.open_in_new_rounded,
    this.loading = false,
  });

  final String title;
  final String? subtitle;
  final bool subtitleLtr;
  final String buttonLabel;
  final IconData icon;
  final bool loading;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: theme.textTheme.titleSmall),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(
            subtitle!,
            textDirection: subtitleLtr ? TextDirection.ltr : null,
            style: _aboutMutedStyle(context),
          ),
        ],
      ],
    );
    final button = OutlinedButton.icon(
      onPressed: loading ? null : onPressed,
      icon: loading
          ? const SizedBox.square(
              dimension: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Icon(icon, size: 18),
      label: Text(buttonLabel),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 560) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              content,
              const SizedBox(height: 12),
              SizedBox(width: double.infinity, child: button),
            ],
          );
        }
        return Row(
          children: [
            Expanded(child: content),
            const SizedBox(width: 12),
            button,
          ],
        );
      },
    );
  }
}

/// The found version's button: Update where the app installs it itself
/// (Windows), with the download's progress, why it failed, and Try again;
/// else Download.
class _UpdateAction extends StatelessWidget {
  const _UpdateAction({required this.core, required this.release});

  final CoreController core;
  final Release release;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([core, Updates.failure]),
    builder: (context, _) {
      final l = AppLocalizations.of(context);
      final muted = Theme.of(context).textTheme.bodySmall
          ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant);
      final update = core.status?.update;
      Widget button(String label, IconData icon, VoidCallback? onPressed) =>
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onPressed,
              icon: Icon(icon, size: 18),
              label: Text(label),
            ),
          );
      if (update == null) {
        return release.url.isEmpty
            ? const SizedBox.shrink()
            : button(
                l.download,
                Icons.download_rounded,
                () => openDownload(context, release),
              );
      }
      final mine = update.version == release.version;
      if (mine && (update.downloading || update.installing)) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              update.downloading
                  ? l.updateDownloading(release.version)
                  : l.updateInstalling(release.version),
              style: muted,
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: update.downloading ? update.progress : null,
            ),
          ],
        );
      }
      final failure =
          Updates.failure.value ??
          (mine && update.failed ? update.error : null);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (failure != null) ...[
            Tooltip(
              message: failure,
              child: Text(l.updateFailed(release.version), style: muted),
            ),
            const SizedBox(height: 8),
          ],
          button(
            failure != null ? l.tryAgain : l.updateNow,
            failure != null
                ? Icons.refresh_rounded
                : Icons.system_update_alt_rounded,
            () => Updates.update(release),
          ),
        ],
      );
    },
  );
}

const _openSourceNames = [
  'Flutter',
  'Go',
  'quic-go',
  'uTLS',
  'sing-tun',
  'gVisor',
  'Aether',
  'hev-socks5-tunnel',
  'Inter',
  'Vazirmatn',
  'flag-icons',
];

TextStyle? _aboutBodyStyle(BuildContext context) {
  final theme = Theme.of(context);
  return theme.textTheme.bodyMedium?.copyWith(
    color: theme.colorScheme.onSurfaceVariant,
    height: 1.65,
  );
}

TextStyle? _aboutMutedStyle(BuildContext context) {
  final theme = Theme.of(context);
  return theme.textTheme.bodySmall?.copyWith(
    color: theme.colorScheme.onSurfaceVariant,
    height: 1.45,
  );
}

/// NOVA accents need a darker ink on a light glass surface.
Color _aboutAccent(BuildContext context, Color color) =>
    Theme.of(context).brightness == Brightness.dark
    ? color
    : Color.lerp(color, Colors.black, 0.35)!;

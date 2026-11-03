import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../models/game.dart';
import '../providers/game_provider.dart';
import '../providers/statistics_provider.dart';
import '../services/haptic_service.dart';
import '../services/ticket_parser.dart';
import '../services/ticket_scan_service.dart';
import '../theme/design_tokens.dart';
import '../widgets/design/loto_widgets.dart';
import 'main_navigation_screen.dart';
import '../widgets/design/loto_snack_bar.dart';

enum _Stage { intro, reading, review }

/// Imports the bets of a lottery receipt from a photo: the QR code gives the
/// product and contest, the printed text gives the numbers. Everything read
/// is shown on editable grids for the user to confirm before saving.
class TicketImportScreen extends StatefulWidget {
  const TicketImportScreen({super.key});

  @override
  State<TicketImportScreen> createState() => _TicketImportScreenState();
}

class _TicketImportScreenState extends State<TicketImportScreen> {
  final _scanner = TicketScanService();
  _Stage _stage = _Stage.intro;
  TicketQrData? _qr;
  bool _qrFound = false;
  bool _numbersRead = false;
  List<Set<int>> _bets = [];
  bool _saving = false;

  Future<void> _pick(ImageSource source) async {
    HapticService.lightImpact();
    final photo = await ImagePicker().pickImage(
      source: source,
      maxWidth: 2400,
      imageQuality: 95,
    );
    if (photo == null || !mounted) return;

    setState(() => _stage = _Stage.reading);
    TicketScanResult result;
    try {
      result = await _scanner.scan(photo.path);
    } catch (e) {
      debugPrint('Falha ao ler recibo: $e');
      result = const TicketScanResult();
    }
    if (!mounted) return;
    setState(() {
      _qr = result.qr;
      _qrFound = result.qr != null;
      _numbersRead = result.bets.isNotEmpty;
      // Nothing read: start with one empty grid so the user can fill it in.
      _bets = result.bets.isEmpty ? [<int>{}] : [for (final b in result.bets) b.toSet()];
      _stage = _Stage.review;
    });
  }

  void _toggle(int bet, int n) {
    HapticService.selectionClick();
    setState(() {
      final numbers = _bets[bet];
      if (!numbers.remove(n) && numbers.length < 20) numbers.add(n);
    });
  }

  bool get _allValid =>
      _bets.isNotEmpty && _bets.every((b) => b.length >= 15 && b.length <= 20);

  Future<void> _save() async {
    if (!_allValid || _saving) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final stats = context.read<StatisticsProvider>();
    final games = context.read<GameProvider>();
    HapticService.mediumImpact();
    setState(() => _saving = true);

    // Check right away when the receipt's contest has been drawn.
    final contest = _qr?.firstContest;
    final result = contest == null ? null : await stats.fetchResult(contest);
    if (!mounted) return;

    final added = games.addTicketGames(
      [for (final b in _bets) Game(numbers: b.toList()..sort())],
      result: result,
    );
    messenger.showSnackBar(LotoSnackBar(
      content: Text(added == 0
          ? l10n.ticketNothingNew
          : result != null
              ? l10n.ticketSavedChecked(added, result.number)
              : l10n.ticketSaved(added)),
    ));
    MainNavigationScreen.showTab(context, MainNavigationScreen.gamesTab);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = LotoSurface.of(context);
    return Scaffold(
      backgroundColor: s.pageBg,
      body: SafeArea(
        child: Column(
          children: [
            LotoTopBar(
              eyebrow: l10n.ticketEyebrow,
              title: l10n.ticketTitle,
              left: LotoIconButton(
                icon: Icons.chevron_left,
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onTap: () => Navigator.of(context).maybePop(),
              ),
            ),
            Expanded(
              child: switch (_stage) {
                _Stage.intro => _Intro(onPick: _pick),
                _Stage.reading => const _Reading(),
                _Stage.review => _review(context, l10n, s),
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _review(BuildContext context, AppLocalizations l10n, LotoSurface s) {
    final qr = _qr;
    if (qr != null && !qr.isLotofacil) {
      return _Message(
        icon: Icons.block,
        text: l10n.ticketNotLotofacil,
        action: l10n.ticketReadAnother,
        onAction: () => setState(() => _stage = _Stage.intro),
      );
    }

    final contestLabel = qr?.firstContest == null
        ? l10n.ticketNoQr
        : qr!.lastContest != null && qr.lastContest != qr.firstContest
            ? l10n.ticketContestRange(qr.firstContest!, qr.lastContest!)
            : l10n.ticketContest(qr.firstContest!);

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            children: [
              Row(
                children: [
                  Icon(_qrFound ? Icons.qr_code_2 : Icons.qr_code_scanner,
                      size: 18, color: s.textPrimary),
                  const SizedBox(width: 8),
                  Expanded(child: Eyebrow(contestLabel, size: 10)),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                _numbersRead ? l10n.ticketReviewHint : l10n.ticketNoNumbers,
                style: LotoTokens.sans(size: 13, color: s.textMuted),
              ),
              const SizedBox(height: 16),
              for (var i = 0; i < _bets.length; i++) ...[
                _BetCard(
                  label: l10n.ticketGameLabel(String.fromCharCode(65 + i)),
                  numbers: _bets[i],
                  onToggle: (n) => _toggle(i, n),
                  onRemove: _bets.length > 1 ? () => setState(() => _bets.removeAt(i)) : null,
                ),
                const SizedBox(height: 12),
              ],
              if (_bets.length < 10)
                OutlinedButton.icon(
                  onPressed: () => setState(() => _bets.add(<int>{})),
                  icon: const Icon(Icons.add),
                  label: Text(l10n.ticketAddGame),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            children: [
              if (!_allValid)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    l10n.ticketInvalidCount,
                    textAlign: TextAlign.center,
                    style: LotoTokens.sans(size: 12, color: LotoTokens.coral),
                  ),
                ),
              Opacity(
                opacity: _allValid && !_saving ? 1 : 0.5,
                child: ChunkyButton(
                  onTap: _allValid && !_saving ? _save : null,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
                  child: Center(
                    child: _saving
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2.5, color: LotoTokens.ink),
                          )
                        : FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              l10n.ticketSave(_bets.length),
                              maxLines: 1,
                              style: LotoTokens.sans(size: 17, weight: FontWeight.w800, color: LotoTokens.ink),
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Intro extends StatelessWidget {
  final void Function(ImageSource) onPick;
  const _Intro({required this.onPick});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = LotoSurface.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      children: [
        Container(
          width: 88,
          height: 88,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: s.softTint,
            shape: BoxShape.circle,
            border: Border.all(color: s.cardBorder, width: 1.5),
          ),
          child: Icon(Icons.receipt_long, size: 40, color: s.textPrimary),
        ),
        const SizedBox(height: 20),
        DisplayText(l10n.ticketIntroTitle, size: 28),
        const SizedBox(height: 12),
        Text(
          l10n.ticketIntroBody,
          style: LotoTokens.sans(size: 14, color: s.textMuted, height: 1.45),
        ),
        const SizedBox(height: 28),
        ChunkyButton(
          onTap: () => onPick(ImageSource.camera),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.photo_camera, color: LotoTokens.ink),
                  const SizedBox(width: 10),
                  Text(
                    l10n.ticketTakePhoto,
                    maxLines: 1,
                    style: LotoTokens.sans(size: 17, weight: FontWeight.w800, color: LotoTokens.ink),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => onPick(ImageSource.gallery),
          icon: const Icon(Icons.photo_library_outlined),
          label: Text(l10n.ticketFromGallery),
        ),
      ],
    );
  }
}

class _Reading extends StatelessWidget {
  const _Reading();

  @override
  Widget build(BuildContext context) {
    final s = LotoSurface.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(
            AppLocalizations.of(context).ticketReading,
            style: LotoTokens.sans(size: 15, weight: FontWeight.w700, color: s.textPrimary),
          ),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  final IconData icon;
  final String text;
  final String action;
  final VoidCallback onAction;
  const _Message({required this.icon, required this.text, required this.action, required this.onAction});

  @override
  Widget build(BuildContext context) {
    final s = LotoSurface.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: LotoTokens.coral),
            const SizedBox(height: 16),
            Text(
              text,
              textAlign: TextAlign.center,
              style: LotoTokens.sans(size: 16, weight: FontWeight.w700, color: s.textPrimary),
            ),
            const SizedBox(height: 16),
            OutlinedButton(onPressed: onAction, child: Text(action)),
          ],
        ),
      ),
    );
  }
}

class _BetCard extends StatelessWidget {
  final String label;
  final Set<int> numbers;
  final ValueChanged<int> onToggle;
  final VoidCallback? onRemove;
  const _BetCard({required this.label, required this.numbers, required this.onToggle, this.onRemove});

  @override
  Widget build(BuildContext context) {
    final s = LotoSurface.of(context);
    final valid = numbers.length >= 15 && numbers.length <= 20;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: s.surface,
        borderRadius: BorderRadius.circular(LotoTokens.rMd),
        border: Border.all(color: s.cardBorder, width: 1.5),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: Eyebrow(label, size: 10)),
              Text(
                '${numbers.length}/15–20',
                style: LotoTokens.mono(size: 13, color: valid ? LotoTokens.green : LotoTokens.coral),
              ),
              if (onRemove != null) ...[
                const SizedBox(width: 4),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: Icon(Icons.close, size: 18, color: s.textMuted),
                  onPressed: onRemove,
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          NumGrid5x5(
            builder: (n) => [
              GestureDetector(
                onTap: () => onToggle(n),
                child: Ball(
                  n: n,
                  variant: numbers.contains(n) ? BallVariant.lime : BallVariant.ghost,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

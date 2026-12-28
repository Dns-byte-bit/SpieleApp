import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/words.dart';
import '../game/game.dart';
import '../game/game_mode.dart';
import '../services/premium_service.dart';
import '../services/settings_service.dart';
import '../ui/prop.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import 'play_screen.dart';
import 'premium_upgrade_screen.dart';
import 'wavelength_screen.dart';

const teamNames = ['Die Lauten', 'Die Schlauen', 'Die Schnellen', 'Die Wilden'];

/// Modus und Teams auf einem Bildschirm. Alles ist startklar voreingestellt.
class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key, this.mode});

  /// Ohne Angabe der zuletzt gespielte Modus.
  final GameMode? mode;

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  static const _lastModeKey = 'last_mode';

  late GameSettings _settings;
  late final PageController _pages;
  final List<Team> _teams = [Team(teamNames[0], 0), Team(teamNames[1], 1)];

  GameMode get _mode => _settings.mode;

  @override
  void initState() {
    super.initState();
    _settings = GameSettings(mode: widget.mode ?? GameMode.pantomime, seconds: SettingsService().timerSeconds);
    _pages = PageController(initialPage: _mode.index);
    if (widget.mode == null) _restoreMode();
  }

  Future<void> _restoreMode() async {
    final prefs = await SharedPreferences.getInstance();
    final last = GameMode.values.asNameMap()[prefs.getString(_lastModeKey)];
    if (last == null || !mounted || _mode != GameMode.pantomime) return;
    setState(() => _settings = _settings.copyWith(mode: last));
    if (_pages.hasClients) _pages.jumpToPage(last.index);
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _goTo(int page) {
    if (page < 0 || page >= GameMode.values.length) return;
    _pages.animateToPage(page, duration: const Duration(milliseconds: 260), curve: Curves.easeOutCubic);
  }

  void _addTeam() {
    final color = [0, 1, 2, 3].firstWhere((i) => _teams.every((t) => t.colorIndex != i));
    setState(() => _teams.add(Team(teamNames[color], color)));
  }

  Future<void> _rename(Team team) async {
    final name = await showPantoSheet<String>(context, (_) => _RenameSheet(team.name));
    if (name != null && name.trim().isNotEmpty) setState(() => team.name = name.trim());
  }

  Future<void> _adjust() async {
    final next = await showPantoSheet<GameSettings>(context, (_) => _OptionsSheet(_settings));
    if (next != null && mounted) setState(() => _settings = next);
  }

  Future<void> _start() async {
    SharedPreferences.getInstance().then((p) => p.setString(_lastModeKey, _mode.name));
    final game = Game(teams: [for (final t in _teams) Team(t.name, t.colorIndex)], settings: _settings);
    Navigator.push(
      context,
      pantoRoute(_mode == GameMode.wavelength ? WavelengthScreen(game: game) : PlayScreen(game: game)),
    );
  }

  String get _summary {
    final n = _settings.categories.length;
    return [
      if (_mode.usesTimer) '${_settings.seconds} s',
      _settings.rounds == 1 ? '1 Runde' : '${_settings.rounds} Runden',
      if (_mode.usesCategories) n == 1 ? _settings.categories.first : '$n Kategorien',
    ].join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final fg = _mode.on;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _mode.dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        body: Stage(
          color: _mode.color,
          child: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: Stack(
                    children: [
                      PageView.builder(
                        controller: _pages,
                        clipBehavior: Clip.none,
                        onPageChanged: (i) => setState(() => _settings = _settings.copyWith(mode: GameMode.values[i])),
                        itemCount: GameMode.values.length,
                        itemBuilder: (_, i) => _ModePage(GameMode.values[i]),
                      ),
                      Positioned(
                        left: 10,
                        right: 10,
                        top: 4,
                        child: Row(
                          children: [
                            RoundIcon(
                              Icons.arrow_back_rounded,
                              label: 'Zurück',
                              color: fg,
                              onPressed: () => Navigator.pop(context),
                            ),
                            const Spacer(),
                            RoundIcon(
                              Icons.chevron_left_rounded,
                              label: 'Voriger Modus',
                              color: fg,
                              onPressed: _mode.index == 0 ? null : () => _goTo(_mode.index - 1),
                            ),
                            RoundIcon(
                              Icons.chevron_right_rounded,
                              label: 'Nächster Modus',
                              color: fg,
                              onPressed: _mode.index == GameMode.values.length - 1
                                  ? null
                                  : () => _goTo(_mode.index + 1),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(22, 18, 22, 18),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _teamGrid(fg),
                        const SizedBox(height: 6),
                        _optionsRow(fg),
                        const SizedBox(height: 12),
                        PillButton(label: 'Los geht’s', height: 76, fontSize: 25, onPressed: _start),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _teamGrid(Color fg) {
    final cells = [
      for (final t in _teams) _teamCell(t, fg),
      if (_teams.length < 4)
        Material(
          type: MaterialType.transparency,
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: _addTeam,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add_rounded, color: fg),
                const SizedBox(width: 4),
                Text(
                  'Team',
                  style: pantoText(fontSize: 19, fontWeight: FontWeight.w700, color: fg),
                ),
              ],
            ),
          ),
        ),
    ];
    return Column(
      children: [
        for (var i = 0; i < cells.length; i += 2)
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : 8),
            child: SizedBox(
              height: 56,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: cells[i]),
                  if (i + 1 < cells.length) ...[const SizedBox(width: 8), Expanded(child: cells[i + 1])],
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _teamCell(Team t, Color fg) => Material(
    color: const Color(0x29000000),
    shape: const StadiumBorder(),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () => _rename(t),
      child: Row(
        children: [
          const SizedBox(width: 13),
          TeamDot(t, size: 16),
          const SizedBox(width: 7),
          Expanded(
            child: Semantics(
              button: true,
              hint: 'Namen ändern',
              child: Text(
                t.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: pantoText(fontSize: 17, fontWeight: FontWeight.w700, color: fg, height: 1.05),
              ),
            ),
          ),
          if (_teams.length > 2)
            IconButton(
              tooltip: '${t.name} entfernen',
              onPressed: () => setState(() => _teams.remove(t)),
              icon: Icon(Icons.close_rounded, color: fg, size: 20),
            )
          else
            const SizedBox(width: 6),
        ],
      ),
    ),
  );

  Widget _optionsRow(Color fg) => Material(
    type: MaterialType.transparency,
    child: InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: _adjust,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  _summary,
                  maxLines: 2,
                  style: pantoText(fontSize: 18, fontWeight: FontWeight.w700, color: fg, height: 1.15),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Ändern',
                style: pantoText(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: fg,
                ).copyWith(decoration: TextDecoration.underline, decorationColor: fg, decorationThickness: 1.6),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _ModePage extends StatelessWidget {
  const _ModePage(this.mode);

  final GameMode mode;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 40, 24, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (_, box) => Center(
                  child: Toy(child: Prop(mode.name, size: box.biggest.shortestSide.clamp(0, 380))),
                ),
              ),
            ),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                mode.label,
                style: pantoText(fontSize: 54, fontWeight: FontWeight.w900, color: mode.on, height: 1),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              mode.tagline,
              style: pantoText(fontSize: 19, fontWeight: FontWeight.w700, color: mode.on),
            ),
          ],
        ),
      ),
    ),
  );
}

class _RenameSheet extends StatefulWidget {
  const _RenameSheet(this.name);

  final String name;

  @override
  State<_RenameSheet> createState() => _RenameSheetState();
}

class _RenameSheetState extends State<_RenameSheet> {
  late final _c = TextEditingController(text: widget.name)
    ..selection = TextSelection(baseOffset: 0, extentOffset: widget.name.length);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _done() => Navigator.pop(context, _c.text);

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        'Wie heißt ihr?',
        style: pantoText(fontSize: 28, fontWeight: FontWeight.w900, color: PantoColors.ink),
      ),
      const SizedBox(height: 16),
      TextField(
        controller: _c,
        autofocus: true,
        maxLength: 18,
        textCapitalization: TextCapitalization.sentences,
        onSubmitted: (_) => _done(),
        style: pantoText(fontSize: 20, fontWeight: FontWeight.w700, color: PantoColors.ink),
        decoration: InputDecoration(
          labelText: 'Teamname',
          filled: true,
          fillColor: PantoColors.mist,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
        ),
      ),
      const SizedBox(height: 8),
      PillButton.ink(label: 'Fertig', onPressed: _done),
    ],
  );
}

class _OptionsSheet extends StatefulWidget {
  const _OptionsSheet(this.settings);

  final GameSettings settings;

  @override
  State<_OptionsSheet> createState() => _OptionsSheetState();
}

class _OptionsSheetState extends State<_OptionsSheet> {
  late GameSettings _s = widget.settings;

  void _toggleCategory(String c) {
    if (!PremiumService().isCategoryAvailable(c)) {
      Navigator.push(context, pantoRoute(const PremiumUpgradeScreen())).then((_) {
        if (mounted) setState(() {});
      });
      return;
    }
    final next = {..._s.categories};
    if (!next.remove(c)) next.add(c);
    if (next.isEmpty) return; // mindestens eine Kategorie
    setState(() => _s = _s.copyWith(categories: next));
  }

  Widget _group(String title, List<Widget> chips) => Padding(
    padding: const EdgeInsets.only(bottom: 22),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: pantoText(fontSize: 20, fontWeight: FontWeight.w700, color: PantoColors.ink),
        ),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8, children: chips),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (_s.mode.usesTimer)
        _group('Zeit pro Zug', [
          for (final s in const [30, 60, 90, 120])
            PickChip(
              label: '$s s',
              selected: _s.seconds == s,
              onTap: () => setState(() => _s = _s.copyWith(seconds: s)),
            ),
        ]),
      _group('Runden', [
        for (final r in const [1, 2, 3, 5])
          PickChip(
            label: '$r',
            selected: _s.rounds == r,
            onTap: () => setState(() => _s = _s.copyWith(rounds: r)),
          ),
      ]),
      if (_s.mode.usesCategories)
        _group('Kategorien', [
          for (final c in categoryWords.keys)
            PickChip(
              label: c,
              selected: _s.categories.contains(c),
              icon: PremiumService().isCategoryAvailable(c) ? null : Icons.lock_rounded,
              onTap: () => _toggleCategory(c),
            ),
        ]),
      if (_s.mode.allowsChallenges)
        Padding(
          padding: const EdgeInsets.only(bottom: 22),
          child: SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            value: _s.challenges,
            activeThumbColor: Colors.white,
            activeTrackColor: PantoColors.ink,
            hoverColor: Colors.transparent,
            onChanged: (v) => setState(() => _s = _s.copyWith(challenges: v)),
            title: Text(
              'Challenge-Karten',
              style: pantoText(fontSize: 20, fontWeight: FontWeight.w700, color: PantoColors.ink),
            ),
            subtitle: Text(
              'Zu jeder Pantomime eine Zusatzaufgabe',
              style: pantoText(fontSize: 15, color: PantoColors.muted),
            ),
          ),
        ),
      PillButton.ink(label: 'Übernehmen', onPressed: () => Navigator.pop(context, _s)),
    ],
  );
}

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/words.dart';
import '../game/game.dart';
import '../game/game_mode.dart';
import '../services/premium_service.dart';
import '../services/settings_service.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import 'home_screen.dart';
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
    final fg = _mode.dark ? Colors.white : PantoColors.ink;
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        color: _mode.color,
        child: CustomPaint(
          painter: const SpotlightPainter(center: Alignment(0, -.6)),
          child: Column(
            children: [
              Expanded(
                child: SafeArea(
                  bottom: false,
                  child: Stack(
                    children: [
                      PageView.builder(
                        controller: _pages,
                        onPageChanged: (i) => setState(() => _settings = _settings.copyWith(mode: GameMode.values[i])),
                        itemCount: GameMode.values.length,
                        itemBuilder: (_, i) => _ModePage(GameMode.values[i]),
                      ),
                      Positioned(
                        left: 12,
                        top: 8,
                        child: RoundIcon(
                          Icons.arrow_back_rounded,
                          label: 'Zurück',
                          color: fg,
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                      Align(
                        alignment: const Alignment(0, -.1),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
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
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: PantoColors.paper,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
                ),
                child: SafeArea(
                  top: false,
                  child: Center(
                    heightFactor: 1,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 560),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 22, 24, 16),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _teamGrid(),
                            const SizedBox(height: 10),
                            _optionsRow(),
                            const SizedBox(height: 16),
                            ChunkyButton(label: 'Los geht’s', height: 72, fontSize: 28, onPressed: _start),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _teamGrid() {
    final cells = [
      for (final t in _teams) _teamCell(t),
      if (_teams.length < 4)
        Material(
          color: PantoColors.mist,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: _addTeam,
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.add_rounded, color: PantoColors.ink),
                  const SizedBox(width: 4),
                  Text(
                    'Team',
                    style: pantoText(fontWeight: FontWeight.w700, color: PantoColors.ink),
                  ),
                ],
              ),
            ),
          ),
        ),
    ];
    return Column(
      children: [
        for (var i = 0; i < cells.length; i += 2)
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : 10),
            child: SizedBox(
              height: 60,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: cells[i]),
                  if (i + 1 < cells.length) ...[const SizedBox(width: 10), Expanded(child: cells[i + 1])],
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _teamCell(Team t) => Material(
    color: PantoColors.teams[t.colorIndex],
    borderRadius: BorderRadius.circular(18),
    child: InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => _rename(t),
      child: Row(
        children: [
          const SizedBox(width: 14),
          Expanded(
            child: Semantics(
              button: true,
              hint: 'Namen ändern',
              child: Text(
                t.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: pantoText(fontWeight: FontWeight.w700, color: Colors.white, height: 1.1),
              ),
            ),
          ),
          if (_teams.length > 2)
            IconButton(
              tooltip: '${t.name} entfernen',
              onPressed: () => setState(() => _teams.remove(t)),
              icon: const Icon(Icons.close_rounded, color: Colors.white, size: 20),
            )
          else
            const Padding(
              padding: EdgeInsets.only(left: 6, right: 14),
              child: Icon(Icons.edit_rounded, color: Colors.white, size: 18),
            ),
        ],
      ),
    ),
  );

  Widget _optionsRow() => InkWell(
    borderRadius: BorderRadius.circular(14),
    onTap: _adjust,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Row(
        children: [
          const Icon(Icons.tune_rounded, color: PantoColors.ink, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Text(_summary, maxLines: 2, style: pantoText(fontSize: 16, color: PantoColors.ink)),
          ),
          Text(
            'Ändern',
            style: pantoText(fontSize: 16, fontWeight: FontWeight.w700, color: PantoColors.cobalt),
          ),
        ],
      ),
    ),
  );
}

class _ModePage extends StatelessWidget {
  const _ModePage(this.mode);

  final GameMode mode;

  @override
  Widget build(BuildContext context) {
    final fg = mode.dark ? Colors.white : PantoColors.ink;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: LayoutBuilder(builder: (_, box) => ModeEmblem(mode, size: box.biggest.shortestSide.clamp(0, 340))),
            ),
          ),
          const SizedBox(height: 8),
          FittedBox(
            child: Text(
              mode.label,
              style: pantoText(fontSize: 44, fontWeight: FontWeight.w900, color: fg, height: 1, letterSpacing: -1),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            mode.tagline,
            textAlign: TextAlign.center,
            style: pantoText(fontSize: 18, color: fg),
          ),
        ],
      ),
    );
  }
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
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
        ),
      ),
      const SizedBox(height: 8),
      ChunkyButton(label: 'Fertig', onPressed: _done),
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
            activeTrackColor: PantoColors.cobalt,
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
      ChunkyButton(label: 'Übernehmen', onPressed: () => Navigator.pop(context, _s)),
    ],
  );
}

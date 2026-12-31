import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/words.dart';
import '../game/game.dart';
import '../game/game_mode.dart';
import '../game/hush_game.dart';
import '../game/pokerface_game.dart';
import '../services/own_words.dart';
import '../services/player_names.dart';
import '../services/settings_service.dart';
import '../ui/head.dart';
import '../ui/prop.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import 'hush_screen.dart';
import 'look_sheet.dart';
import 'pokerface_screen.dart';
import 'play_screen.dart';
import 'wavelength_screen.dart';

const teamNames = ['Die Lauten', 'Die Schlauen', 'Die Schnellen', 'Die Wilden'];

/// Modus und Teams auf einem Bildschirm. Alles ist startklar voreingestellt.
class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key, this.mode = GameMode.mix});

  final GameMode mode;

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  late GameSettings _settings;
  final List<Team> _teams = [Team(teamNames[0], 0), Team(teamNames[1], 1)];

  GameMode get _mode => _settings.mode;

  @override
  void initState() {
    super.initState();
    _settings = GameSettings(mode: widget.mode, seconds: SettingsService().timerSeconds);
  }

  void _addTeam() {
    final color = [0, 1, 2, 3].firstWhere((i) => _teams.every((t) => t.colorIndex != i));
    setState(() => _teams.add(Team(teamNames[color], color)));
  }

  Future<void> _rename(Team team) async {
    final name = await showPantoSheet<String>(context, (_) => _RenameSheet(team.name));
    if (name != null && name.trim().isNotEmpty) setState(() => team.name = name.trim());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_solo) Head.precache(context);
  }

  Future<void> _adjust() async {
    final next = await showPantoSheet<GameSettings>(context, (_) => _OptionsSheet(_settings));
    if (next != null && mounted) setState(() => _settings = next);
  }

  Future<void> _editWords() async {
    await showPantoSheet<void>(context, (_) => _ownWordsSheet());
    if (mounted) setState(() {});
  }

  Future<void> _editPlayers() async {
    await showPantoSheet<void>(context, (_) => _playersSheet(_min));
    if (mounted) setState(() {});
  }

  bool get _solo => _mode.solo;

  int get _min => _mode == GameMode.hush ? HushGame.minPlayers : PokerfaceGame.minPlayers;

  void _startSolo() {
    final names = PlayerNames().names;
    final looks = {for (final n in names) n: PlayerNames().lookOf(n)};
    Navigator.push(
      context,
      pantoRoute(
        _mode == GameMode.hush
            ? HushScreen(
                game: HushGame(names: names, looks: looks),
              )
            : PokerfaceScreen(
                game: PokerfaceGame(names: names, looks: looks),
              ),
      ),
    );
  }

  String get _ownWords {
    final n = OwnWords().words.length;
    return [
      switch (n) {
        0 => 'Eigene Wörter',
        1 => '1 eigenes Wort',
        _ => '$n eigene Wörter',
      },
      if (n > 0 && !OwnWords().active) 'aus',
    ].join(', ');
  }

  Future<void> _start() async {
    final game = Game(
      teams: [for (final t in _teams) Team(t.name, t.colorIndex)],
      settings: _settings.copyWith(ownWords: OwnWords().inGame),
    );
    Navigator.push(context, pantoRoute(_mode.usesMap ? PlayScreen(game: game) : WavelengthScreen(game: game)));
  }

  String get _summary {
    if (!_mode.usesMap) return '${_settings.rounds} Runden';
    final c = _settings.categories;
    return [
      '${_settings.seconds} s',
      '${_settings.fields} Felder',
      switch (c.length) {
        0 => 'alle Themen',
        1 => c.first,
        final n => '$n Themen',
      },
    ].join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final fg = _mode.on, names = PlayerNames().names;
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
                      Positioned.fill(child: _ModePage(_mode)),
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
                        if (_solo && names.isNotEmpty)
                          _row(fg, names.join(', '), 'Ändern', _editPlayers, content: _heads(names))
                        else if (!_solo) ...[
                          _teamGrid(fg),
                          const SizedBox(height: 6),
                        ],
                        if (_mode.usesMap)
                          _row(fg, _ownWords, OwnWords().words.isEmpty ? 'Hinzufügen' : 'Bearbeiten', _editWords),
                        if (!_solo) _row(fg, _summary, 'Ändern', _adjust),
                        const SizedBox(height: 12),
                        if (_solo && names.length < _min)
                          PillButton(
                            label: names.isEmpty ? 'Wer spielt mit?' : 'Mindestens $_min Leute',
                            height: 76,
                            fontSize: 25,
                            onPressed: _editPlayers,
                          )
                        else
                          PillButton(
                            label: 'Los geht’s',
                            height: 76,
                            fontSize: 25,
                            onPressed: _solo ? _startSolo : _start,
                          ),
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

  /// Alle Köpfe in einer Reihe. Je mehr es sind, desto enger rücken sie.
  Widget _heads(List<String> names) => Semantics(
    label: names.join(', '),
    child: SizedBox(
      height: 56,
      child: LayoutBuilder(
        builder: (context, box) {
          final step = names.length < 2 ? 0.0 : ((box.maxWidth - 52) / (names.length - 1)).clamp(0.0, 46.0);
          return Stack(
            children: [
              for (final (i, n) in names.indexed)
                Positioned(left: i * step, top: 2, child: Head(PlayerNames().lookOf(n), size: 52)),
            ],
          );
        },
      ),
    ),
  );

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

  Widget _row(Color fg, String text, String action, VoidCallback onTap, {Widget? content}) => Material(
    type: MaterialType.transparency,
    child: InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Row(
            children: [
              Expanded(
                child:
                    content ??
                    Text(
                      text,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: pantoText(fontSize: 18, fontWeight: FontWeight.w700, color: fg, height: 1.15),
                    ),
              ),
              const SizedBox(width: 12),
              Text(
                action,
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
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(Icons.groups_rounded, size: 24, color: mode.on),
                const SizedBox(width: 8),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(mode.people, style: pantoText(fontSize: 17, color: mode.on)),
                  ),
                ),
              ],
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

/// Bogen mit Eingabefeld und den Einträgen darunter. Antippen entfernt, wenn
/// [entries] nichts anderes vorgibt.
class _ListSheet extends StatefulWidget {
  const _ListSheet({
    required this.title,
    required this.hint,
    required this.example,
    required this.full,
    required this.max,
    required this.items,
    required this.add,
    required this.remove,
    this.footer,
    this.filledHint,
    this.entries,
  });

  final String title;
  final String hint;
  final String example;

  /// Steht statt [hint] da, sobald es Einträge gibt.
  final String? filledHint;

  /// Steht statt [hint] da, wenn [max] erreicht ist.
  final String full;
  final int max;
  final List<String> Function() items;
  final void Function(String) add;
  final void Function(String) remove;
  final Widget Function(StateSetter)? footer;

  /// Zeigt die Einträge auf eigene Art statt als Liste zum Entfernen.
  final Widget Function(BuildContext context, VoidCallback refresh)? entries;

  @override
  State<_ListSheet> createState() => _ListSheetState();
}

/// Freunde, Insider, Orte: Wörter, die nur diese Gruppe kennt.
Widget _ownWordsSheet() => _ListSheet(
  title: 'Eigene Wörter',
  hint: 'Freunde, Lehrer, Insider: alles, was nur ihr kennt.',
  example: 'Zum Beispiel Oma Erika',
  full: 'Mehr als ${OwnWords.maxWords} Wörter gehen nicht.',
  max: OwnWords.maxWords,
  items: () => OwnWords().words,
  add: OwnWords().add,
  remove: OwnWords().remove,
  footer: (setState) => SwitchListTile.adaptive(
    contentPadding: EdgeInsets.zero,
    value: OwnWords().active,
    activeThumbColor: Colors.white,
    activeTrackColor: PantoColors.ink,
    hoverColor: Colors.transparent,
    onChanged: (v) => setState(() {
      OwnWords().setActive(v);
    }),
    title: Text(
      'Im Spiel dabei',
      style: pantoText(fontSize: 20, fontWeight: FontWeight.w700, color: PantoColors.ink),
    ),
  ),
);

Widget _playersSheet(int min) => _ListSheet(
  title: 'Wer spielt mit?',
  hint: '$min bis ${PokerfaceGame.maxPlayers} Leute, so wie ihr sitzt.',
  filledHint: 'Tipp auf einen Kopf und gestalte ihn.',
  example: 'Name',
  full: 'Mehr als ${PokerfaceGame.maxPlayers} Leute gehen nicht.',
  max: PokerfaceGame.maxPlayers,
  items: () => PlayerNames().names,
  add: PlayerNames().add,
  remove: PlayerNames().remove,
  entries: (context, refresh) => HeadGrid(
    people: [for (final n in PlayerNames().names) (n, PlayerNames().lookOf(n))],
    color: PantoColors.ink,
    hint: 'Kopf ändern',
    onTap: (i) async {
      final name = PlayerNames().names[i];
      FocusScope.of(context).unfocus();
      await showPantoSheet<void>(context, (_) => LookSheet(name));
      refresh();
    },
  ),
);

class _ListSheetState extends State<_ListSheet> {
  final _c = TextEditingController();
  final _focus = FocusNode();

  @override
  void dispose() {
    _c.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _add() {
    widget.add(_c.text);
    _c.clear();
    _focus.requestFocus();
    setState(() {});
  }

  void _done() {
    // Ein Wort, das noch im Feld steht, soll nicht verloren gehen.
    widget.add(_c.text);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.items(), full = items.length >= widget.max;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.title,
          style: pantoText(fontSize: 28, fontWeight: FontWeight.w900, color: PantoColors.ink),
        ),
        const SizedBox(height: 4),
        Text(
          full ? widget.full : (items.isEmpty ? null : widget.filledHint) ?? widget.hint,
          style: pantoText(color: PantoColors.muted),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _c,
          focusNode: _focus,
          autofocus: items.isEmpty,
          enabled: !full,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          onChanged: (_) => setState(() {}),
          onEditingComplete: _add,
          style: pantoText(fontSize: 20, fontWeight: FontWeight.w700, color: PantoColors.ink),
          decoration: InputDecoration(
            hintText: widget.example,
            hintStyle: pantoText(fontSize: 20, color: PantoColors.muted),
            filled: true,
            fillColor: PantoColors.mist,
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
            suffixIcon: Padding(
              padding: const EdgeInsets.only(right: 6),
              child: IconButton(
                tooltip: 'Hinzufügen',
                onPressed: _c.text.trim().isEmpty ? null : _add,
                icon: const Icon(Icons.add_circle_rounded, size: 34),
                color: PantoColors.ink,
              ),
            ),
          ),
        ),
        if (items.isNotEmpty) ...[
          const SizedBox(height: 16),
          if (widget.entries case final entries?)
            entries(context, () {
              if (mounted) setState(() {});
            })
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final w in items)
                  Semantics(
                    button: true,
                    label: '$w entfernen',
                    excludeSemantics: true,
                    child: Material(
                      color: PantoColors.mist,
                      borderRadius: BorderRadius.circular(24),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(24),
                        onTap: () => setState(() {
                          widget.remove(w);
                        }),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  w,
                                  style: pantoText(fontWeight: FontWeight.w700, color: PantoColors.ink),
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Icon(Icons.close_rounded, size: 20, color: PantoColors.muted),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          if (widget.footer case final footer?) ...[const SizedBox(height: 8), footer(setState)],
        ],
        const SizedBox(height: 16),
        PillButton.ink(label: 'Fertig', onPressed: _done),
      ],
    );
  }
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
    final next = {..._s.categories};
    if (!next.remove(c)) next.add(c);
    final all = next.length == categoryWords.length;
    setState(() => _s = _s.copyWith(categories: all ? const {} : next));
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
      if (!_s.mode.usesMap)
        _group('Runden', [
          for (final (name, r) in const [('Kurz', 3), ('Mittel', 5), ('Lang', 8)])
            PickChip(
              label: '$name, $r Runden',
              selected: _s.rounds == r,
              onTap: () => setState(() => _s = _s.copyWith(rounds: r)),
            ),
        ]),
      if (_s.mode.usesMap) ...[
        _group('Zeit pro Zug', [
          for (final s in const [30, 60, 90, 120])
            PickChip(
              label: '$s s',
              selected: _s.seconds == s,
              onTap: () => setState(() => _s = _s.copyWith(seconds: s)),
            ),
        ]),
        _group('Strecke', [
          for (final (name, f) in const [('Kurz', 12), ('Mittel', 20), ('Lang', 30)])
            PickChip(
              label: '$name, $f Felder',
              selected: _s.fields == f,
              onTap: () => setState(() => _s = _s.copyWith(fields: f)),
            ),
        ]),
        _group('Themen', [
          PickChip(
            label: 'Alle',
            selected: _s.categories.isEmpty,
            onTap: () => setState(() => _s = _s.copyWith(categories: const {})),
          ),
          for (final c in categoryWords.keys)
            PickChip(label: c, selected: _s.categories.contains(c), onTap: () => _toggleCategory(c)),
        ]),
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
              'Extra-Aufgaben',
              style: pantoText(fontSize: 20, fontWeight: FontWeight.w700, color: PantoColors.ink),
            ),
            subtitle: Text(
              'Zum Beispiel: Pantomime in Zeitlupe',
              style: pantoText(fontSize: 15, color: PantoColors.muted),
            ),
          ),
        ),
      ],
      PillButton.ink(label: 'Übernehmen', onPressed: () => Navigator.pop(context, _s)),
    ],
  );
}

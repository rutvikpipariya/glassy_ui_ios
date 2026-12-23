import 'package:flutter/gestures.dart';
import 'package:glassy_ui_ios/glassy_ui_ios.dart';
import 'package:material_ui/material_ui.dart';

/// A small travel app that uses the layout widgets together: tab scaffold,
/// app bar, accessory, menu on a card, and a sheet with Flutter content.
class ShowcasePage extends StatefulWidget {
  const ShowcasePage({super.key, this.demo});

  /// Plays one interaction for recordings: `scroll`, `menu` or `sheet`.
  final String? demo;

  @override
  State<ShowcasePage> createState() => _ShowcasePageState();
}

class _ShowcasePageState extends State<ShowcasePage> {
  static const _trips = [
    ('Lisbon', '12 to 18 May', Color(0xFF2F5D8C)),
    ('Kyoto', '3 to 14 October', Color(0xFF3F7F78)),
    ('Reykjavik', '20 to 26 February', Color(0xFF55668C)),
    ('Cape Town', '8 to 19 March', Color(0xFF4C7A9C)),
    ('Oslo', '1 to 5 June', Color(0xFF47756B)),
  ];

  final _tab = ValueNotifier(0);

  @override
  void initState() {
    super.initState();
    if (widget.demo != null) _play(widget.demo!);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  Future<void> _play(String demo) async {
    await Future<void>.delayed(const Duration(seconds: 3));
    while (mounted) {
      switch (demo) {
        case 'scroll':
          await _drag(const Offset(200, 600), -360);
          await Future<void>.delayed(const Duration(milliseconds: 1400));
          await _drag(const Offset(200, 300), 380);
        case 'menu':
          await _drag(const Offset(200, 330), 0, holdMs: 700);
          return;
        case 'sheet':
          _plan();
          return;
      }
      await Future<void>.delayed(const Duration(milliseconds: 1600));
    }
  }

  /// Sends a finger drag through Flutter's real gesture handling.
  Future<void> _drag(Offset from, double dy, {int holdMs = 0}) async {
    const steps = 36;
    final binding = GestureBinding.instance;
    final clock = Stopwatch()..start();
    binding.handlePointerEvent(PointerDownEvent(pointer: 77, position: from));
    await Future<void>.delayed(Duration(milliseconds: holdMs));
    for (var i = 1; i <= steps && dy != 0; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 16));
      final delta = Offset(0, dy / steps);
      binding.handlePointerEvent(
        PointerMoveEvent(
          pointer: 77,
          timeStamp: clock.elapsed,
          position: from + delta * i.toDouble(),
          delta: delta,
        ),
      );
    }
    binding.handlePointerEvent(
      PointerUpEvent(
        pointer: 77,
        timeStamp: clock.elapsed,
        position: from + Offset(0, dy),
      ),
    );
  }

  Future<void> _plan() async {
    final saved = await GlassSheet.show<bool>(
      context: context,
      builder: (context) => const _PlanForm(),
    );
    if (saved == true && mounted) {
      await NativeToast.success('Trip saved', context: context);
    }
  }

  void _message(String text) => NativeToast.info(text, context: context);

  @override
  Widget build(BuildContext context) {
    return GlassTheme(
      style: NativeStyle(
        tintColor: Theme.of(context).brightness == .dark
            ? const Color(0xFF9CC5F5)
            : const Color(0xFF2F6FB5),
      ),
      child: GlassTabScaffold(
        controller: _tab,
        tabs: const [
          NativeItem.symbol(
            'Trips',
            'suitcase',
            selectedSymbol: 'suitcase.fill',
          ),
          NativeItem.symbol('Map', 'map', selectedSymbol: 'map.fill'),
          NativeItem.symbol('Saved', 'heart', selectedSymbol: 'heart.fill'),
        ],
        pages: [
          _tripsPage(context),
          const _Placeholder('Your trips on a map'),
          const _Placeholder('Places you saved'),
        ],
        action: const NativeItem.symbol('Search', 'magnifyingglass'),
        onAction: () => _message('Search'),
        accessory: const Row(
          children: [
            Icon(Icons.flight_takeoff, size: 20),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'Lisbon, gate B12',
                style: TextStyle(fontWeight: .w600),
              ),
            ),
            Text('14:20'),
          ],
        ),
        onAccessoryTap: () => _message('Boarding at 13:50'),
      ),
    );
  }

  Widget _tripsPage(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(
        title: const Text('Trips', style: TextStyle(fontWeight: .w600)),
        actions: [
          GlassIconButton(
            icon: const NativeImage.symbol('plus'),
            semanticLabel: 'Plan a trip',
            onPressed: _plan,
          ),
        ],
      ),
      body: Builder(
        builder: (context) => ListView.separated(
          padding: MediaQuery.paddingOf(context) + const .all(16),
          itemCount: _trips.length,
          separatorBuilder: (_, _) => const SizedBox(height: 16),
          itemBuilder: (context, i) {
            final (city, dates, color) = _trips[i];
            return GlassMenuAnchor(
              items: const [
                NativeItem.symbol('Share', 'square.and.arrow.up'),
                NativeItem.symbol('Edit dates', 'calendar'),
                NativeItem.symbol('Delete', 'trash', role: .destructive),
              ],
              onTap: () => _message('$city, $dates'),
              onSelected: _message,
              child: _TripCard(city: city, dates: dates, color: color),
            );
          },
        ),
      ),
    );
  }
}

class _TripCard extends StatelessWidget {
  const _TripCard({
    required this.city,
    required this.dates,
    required this.color,
  });

  final String city;
  final String dates;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: .circular(28),
      child: CustomPaint(
        painter: _Landscape(color),
        child: SizedBox(
          height: 210,
          width: .infinity,
          child: Padding(
            padding: const .all(20),
            child: Column(
              mainAxisAlignment: .end,
              crossAxisAlignment: .start,
              children: [
                Text(
                  city,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: .w700,
                  ),
                ),
                Text(
                  dates,
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Hills in shades of one color, so the page needs no image files.
class _Landscape extends CustomPainter {
  const _Landscape(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    Color shade(double toWhite) => .lerp(color, Colors.white, toWhite)!;
    canvas.drawRect(Offset.zero & size, Paint()..color = shade(0.62));
    canvas.drawCircle(
      Offset(size.width * 0.74, size.height * 0.3),
      26,
      Paint()..color = shade(0.88),
    );
    for (final (top, shift, tone) in [
      (0.42, 0.0, 0.42),
      (0.56, 0.5, 0.2),
      (0.7, 0.2, 0.0),
    ]) {
      final y = size.height * top;
      final w = size.width;
      final path = Path()
        ..moveTo(0, y + 20 * shift)
        ..cubicTo(
          w * 0.25,
          y - 46,
          w * (0.35 + shift * 0.3),
          y + 40,
          w * 0.62,
          y,
        )
        ..cubicTo(w * 0.8, y - 28, w * 0.9, y + 6, w, y - 12)
        ..lineTo(w, size.height)
        ..lineTo(0, size.height)
        ..close();
      canvas.drawPath(path, Paint()..color = shade(tone));
    }
  }

  @override
  bool shouldRepaint(_Landscape old) => old.color != color;
}

class _PlanForm extends StatefulWidget {
  const _PlanForm();

  @override
  State<_PlanForm> createState() => _PlanFormState();
}

class _PlanFormState extends State<_PlanForm> {
  int _length = 1;
  bool _flexible = true;
  bool _saving = false;

  Future<void> _save() async {
    setState(() => _saving = true);
    await Future<void>.delayed(const Duration(seconds: 1));
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: .min,
      crossAxisAlignment: .stretch,
      children: [
        Text(
          'Plan a trip',
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: .w700),
        ),
        const SizedBox(height: 16),
        GlassSegmentedControl(
          items: NativeItem.texts(['Weekend', 'One week', 'Longer']),
          selectedIndex: _length,
          onChanged: (i) => setState(() => _length = i),
        ),
        const SizedBox(height: 8),
        GlassSwitch(
          label: 'My dates are flexible',
          value: _flexible,
          onChanged: (v) => setState(() => _flexible = v),
        ),
        const SizedBox(height: 12),
        GlassButton(
          label: 'Save trip',
          prominent: true,
          loading: _saving,
          onPressed: _save,
        ),
      ],
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder(this.text);

  final String text;

  @override
  Widget build(BuildContext context) =>
      Scaffold(body: Center(child: Text(text)));
}

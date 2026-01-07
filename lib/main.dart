// ElectroToolbox - All-in-one electronics utility app
// File: lib/main.dart
// Usage:
// 1. Create a new Flutter project: `flutter create electro_toolbox`
// 2. Replace lib/main.dart with this file.
// 3. Add these dependencies to pubspec.yaml (under dependencies):
//    intl: ^0.18.1
// 4. flutter pub get
// 5. flutter run

import 'dart:math';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

void main() {
  runApp(ElectroToolboxApp());
}

class ElectroToolboxApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ElectroToolbox',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: SplashScreen(), // <-- Show splash first
    );
  }
}

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(seconds: 2), () {
      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (_) => HomePage()));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.indigo,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.electrical_services, color: Colors.white, size: 80),
            SizedBox(height: 24),
            Text(
              'ElectroToolbox',
              style: TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
            SizedBox(height: 12),
            Text(
              'All-in-one electronics utility',
              style: TextStyle(color: Colors.white70, fontSize: 18),
            ),
          ],
        ),
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  final List<_ToolItem> tools = [
    _ToolItem(
      'Ohm\'s Law',
      Icons.flash_on,
      OhmsLawPage(),
      'Calculate V, I, R, P',
    ),
    _ToolItem(
      'Resistor Color Code',
      Icons.color_lens,
      ResistorColorPage(),
      'Decode resistor bands',
    ),
    _ToolItem(
      'Capacitor Code Helper',
      Icons.memory,
      CapacitorCodePage(),
      'Interpret capacitor codes',
    ),
    _ToolItem(
      'Component Pinouts',
      Icons.developer_board,
      PinoutsPage(),
      'View common pinouts',
    ),
    _ToolItem(
      '555 Timer Calculator',
      Icons.timer,
      Timer555Page(),
      'Astable circuit calculator',
    ),
    _ToolItem(
      'Wire Gauge Converter',
      Icons.wifi_tethering,
      WireGaugePage(),
      'AWG ↔ mm² converter',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('ElectroToolbox')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: ListView.separated(
          itemCount: tools.length,
          separatorBuilder: (_, __) => SizedBox(height: 12),
          itemBuilder: (context, i) {
            final t = tools[i];
            return Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                leading: Icon(t.icon, size: 40, color: Colors.indigo),
                title: Text(
                  t.title,
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(t.description),
                trailing: Icon(Icons.arrow_forward_ios),
                onTap: () => Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (_) => t.page)),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ToolItem {
  final String title;
  final IconData icon;
  final Widget page;
  final String description;
  _ToolItem(this.title, this.icon, this.page, this.description);
}

// -------------------- 1) Ohm's Law --------------------
class OhmsLawPage extends StatefulWidget {
  @override
  _OhmsLawPageState createState() => _OhmsLawPageState();
}

class _OhmsLawPageState extends State<OhmsLawPage> {
  final _vCtl = TextEditingController();
  final _iCtl = TextEditingController();
  final _rCtl = TextEditingController();
  final _pCtl = TextEditingController();

  String _result = '';

  void _calculate() {
    double? v = _parse(_vCtl.text);
    double? i = _parse(_iCtl.text);
    double? r = _parse(_rCtl.text);
    double? p = _parse(_pCtl.text);

    // Clear previous
    String res = '';

    // Determine which two provided
    final provided = [
      v != null,
      i != null,
      r != null,
      p != null,
    ].where((x) => x).length;
    if (provided < 2) {
      setState(
        () => _result = 'Please provide at least two values among V, I, R, P.',
      );
      return;
    }

    try {
      // Solve systematically
      if (v != null && i != null) {
        r = v / i;
        p = v * i;
      } else if (v != null && r != null) {
        i = v / r;
        p = v * i;
      } else if (v != null && p != null) {
        i = p / v;
        r = v / i;
      } else if (i != null && r != null) {
        v = i * r;
        p = v * i;
      } else if (i != null && p != null) {
        v = p / i;
        r = v / i;
      } else if (r != null && p != null) {
        i = sqrt(p / r);
        v = i * r;
      }

      res =
          'V = ${_fmt(v)} V\nI = ${_fmt(i)} A\nR = ${_fmt(r)} Ω\nP = ${_fmt(p)} W';
    } catch (e) {
      res = 'Calculation error: ${e.toString()}';
    }

    setState(() => _result = res);
  }

  double? _parse(String s) {
    if (s.trim().isEmpty) return null;
    // allow k, m, M, u, n suffixes
    try {
      final lower = s.trim();
      final unit = lower.replaceAll(RegExp(r'[0-9+\-\.\s]'), '');
      final num = double.parse(lower.replaceAll(RegExp(r'[a-zA-Z\s]'), ''));
      if (unit.contains('k')) return num * 1e3;
      if (unit.contains('M')) return num * 1e6;
      if (unit.contains('m')) return num * 1e-3;
      if (unit.contains('u')) return num * 1e-6;
      if (unit.contains('n')) return num * 1e-9;
      return num;
    } catch (e) {
      return null;
    }
  }

  String _fmt(double? v) {
    if (v == null) return '—';
    if (v.abs() >= 1e6) return (v / 1e6).toStringAsFixed(3) + 'M';
    if (v.abs() >= 1e3) return (v / 1e3).toStringAsFixed(3) + 'k';
    if (v.abs() >= 1) return v.toStringAsFixed(3);
    if (v.abs() >= 1e-3) return (v * 1e3).toStringAsFixed(3) + 'm';
    if (v.abs() >= 1e-6) return (v * 1e6).toStringAsFixed(3) + 'u';
    return (v * 1e9).toStringAsFixed(3) + 'n';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Ohm's Law Calculator"),
        actions: [Icon(Icons.flash_on)],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.indigo.shade50, Colors.white],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(
                      'Enter any two values (V, I, R, P)',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'You can use suffixes: k, M, m, u, n.',
                      style: TextStyle(color: Colors.grey[700]),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 16),
            _buildField('Voltage (V)', _vCtl, Icons.bolt),
            SizedBox(height: 12),
            _buildField('Current (I) - amps', _iCtl, Icons.electric_bolt),
            SizedBox(height: 12),
            _buildField(
              'Resistance (R) - ohms',
              _rCtl,
              Icons.settings_input_component,
            ),
            SizedBox(height: 12),
            _buildField('Power (P) - watts', _pCtl, Icons.power),
            SizedBox(height: 20),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                minimumSize: Size(double.infinity, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: _calculate,
              icon: Icon(Icons.calculate),
              label: Text('Calculate'),
            ),
            SizedBox(height: 20),
            Card(
              color: Colors.indigo.shade50,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text(_result, style: TextStyle(fontSize: 18)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField(String label, TextEditingController ctl, IconData icon) {
    return TextField(
      controller: ctl,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      keyboardType: TextInputType.text,
    );
  }
}

// -------------------- 2) Resistor Color Code --------------------
class ResistorColorPage extends StatefulWidget {
  @override
  _ResistorColorPageState createState() => _ResistorColorPageState();
}

class _ResistorColorPageState extends State<ResistorColorPage> {
  // We'll do 4-band resistor support (band1, band2, multiplier, tolerance)
  final colors = [
    'black',
    'brown',
    'red',
    'orange',
    'yellow',
    'green',
    'blue',
    'violet',
    'grey',
    'white',
  ];
  final colorVals = {
    'black': 0,
    'brown': 1,
    'red': 2,
    'orange': 3,
    'yellow': 4,
    'green': 5,
    'blue': 6,
    'violet': 7,
    'grey': 8,
    'white': 9,
  };
  final multiplier = {
    'black': 1,
    'brown': 10,
    'red': 100,
    'orange': 1000,
    'yellow': 10000,
    'green': 100000,
    'blue': 1000000,
    'violet': 10000000,
    'grey': 100000000,
    'white': 1000000000,
    'gold': 0.1,
    'silver': 0.01,
  };
  final tolerances = {
    'brown': '±1%',
    'red': '±2%',
    'gold': '±5%',
    'silver': '±10%',
    'none': '±20%',
  };

  String band1 = 'brown', band2 = 'black', band3 = 'red', tol = 'gold';
  String _result = '';

  void _calc() {
    final a = colorVals[band1]!;
    final b = colorVals[band2]!;
    final mult = multiplier[band3] ?? 1;
    final value = (a * 10 + b) * mult;
    String display;
    if (value >= 1e6)
      display = (value / 1e6).toStringAsFixed(3) + ' MΩ';
    else if (value >= 1e3)
      display = (value / 1e3).toStringAsFixed(3) + ' kΩ';
    else
      display = value.toStringAsFixed(3) + ' Ω';
    final tolStr = tolerances[tol] ?? '±?';
    setState(() {
      _result = '$display  $tolStr';
    });
  }

  void _reverseMode(String input) {
    // try parse input like 4.7k, 10M, 100
    try {
      final s = input.trim().toLowerCase();
      double factor = 1;
      String numstr = s;
      if (s.endsWith('meg') || s.endsWith('m')) {
        if (s.endsWith('meg'))
          numstr = s.substring(0, s.length - 3);
        else
          numstr = s.substring(0, s.length - 1);
        factor = 1e6;
      } else if (s.endsWith('k')) {
        numstr = s.substring(0, s.length - 1);
        factor = 1e3;
      } else if (s.endsWith('ohm') || s.endsWith('Ω') || s.endsWith('r')) {
        // ignore suffixes
        numstr = numstr.replaceAll(RegExp(r'ohm|Ω|r'), '');
      }
      final num = double.parse(numstr);
      final value = num * factor;
      // find two digits and multiplier
      final digits = value.round();
      String dv = digits.toString();
      if (dv.length < 2) dv = dv.padLeft(2, '0');
      final d1 = int.parse(dv[dv.length - 2]);
      final d2 = int.parse(dv[dv.length - 1]);
      int zeros = dv.length - 2;
      String multColor = 'black';
      // map zeros to color
      final zeroToColor = {
        0: 'black',
        1: 'brown',
        2: 'red',
        3: 'orange',
        4: 'yellow',
        5: 'green',
        6: 'blue',
        7: 'violet',
        8: 'grey',
        9: 'white',
      };
      if (zeros >= 0 && zeros <= 9) multColor = zeroToColor[zeros]!;
      setState(() {
        band1 = _colorFromDigit(d1);
        band2 = _colorFromDigit(d2);
        band3 = multColor;
        _result = 'Bands: $band1, $band2, $band3 (approx)';
      });
    } catch (e) {
      setState(() => _result = 'Cannot parse value.');
    }
  }

  String _colorFromDigit(int d) {
    final map = {
      0: 'black',
      1: 'brown',
      2: 'red',
      3: 'orange',
      4: 'yellow',
      5: 'green',
      6: 'blue',
      7: 'violet',
      8: 'grey',
      9: 'white',
    };
    return map[d] ?? 'black';
  }

  @override
  void initState() {
    super.initState();
    _calc();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Resistor Color Code'),
        actions: [Icon(Icons.color_lens)],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.orange.shade50, Colors.white],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Select bands (4-band resistor).',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
            SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _colorDropdown(
                    'Band 1',
                    band1,
                    (v) => setState(() => band1 = v),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: _colorDropdown(
                    'Band 2',
                    band2,
                    (v) => setState(() => band2 = v),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _multDropdown()),
                SizedBox(width: 12),
                Expanded(child: _tolDropdown()),
              ],
            ),
            SizedBox(height: 20),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                minimumSize: Size(double.infinity, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: _calc,
              icon: Icon(Icons.calculate),
              label: Text('Calculate Value'),
            ),
            SizedBox(height: 20),
            Card(
              color: Colors.orange.shade50,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text(_result, style: TextStyle(fontSize: 18)),
              ),
            ),
            Divider(height: 32),
            Card(
              elevation: 1,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Reverse mode:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Enter a value (e.g., 4.7k, 10M, 220) to get suggested bands',
                    ),
                    SizedBox(height: 8),
                    _ReverseInput(onSubmitted: _reverseMode),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _colorDropdown(
    String label,
    String value,
    ValueChanged<String> onChanged,
  ) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.white,
      ),
      items: colors
          .map(
            (c) => DropdownMenuItem(
              value: c,
              child: Row(
                children: [
                  Container(
                    width: 18,
                    height: 18,
                    margin: EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      color: _colorSwatch(c),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: Colors.grey.shade400),
                    ),
                  ),
                  Text(c[0].toUpperCase() + c.substring(1)),
                ],
              ),
            ),
          )
          .toList(),
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
    );
  }

  Widget _multDropdown() {
    final multKeys = multiplier.keys.toList();
    return DropdownButtonFormField<String>(
      value: band3,
      decoration: InputDecoration(
        labelText: 'Multiplier',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.white,
      ),
      items: multKeys
          .map(
            (c) => DropdownMenuItem(
              value: c,
              child: Row(
                children: [
                  Container(
                    width: 18,
                    height: 18,
                    margin: EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      color: _colorSwatch(c),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: Colors.grey.shade400),
                    ),
                  ),
                  Text(c[0].toUpperCase() + c.substring(1)),
                ],
              ),
            ),
          )
          .toList(),
      onChanged: (v) => setState(() => band3 = v!),
    );
  }

  Widget _tolDropdown() {
    final tolKeys = tolerances.keys.toList();
    return DropdownButtonFormField<String>(
      value: tol,
      decoration: InputDecoration(
        labelText: 'Tolerance',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.white,
      ),
      items: tolKeys
          .map(
            (c) => DropdownMenuItem(
              value: c,
              child: Row(
                children: [
                  Container(
                    width: 18,
                    height: 18,
                    margin: EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      color: _colorSwatch(c),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: Colors.grey.shade400),
                    ),
                  ),
                  Text(c[0].toUpperCase() + c.substring(1)),
                ],
              ),
            ),
          )
          .toList(),
      onChanged: (v) => setState(() => tol = v!),
    );
  }

  Color _colorSwatch(String color) {
    switch (color) {
      case 'black':
        return Colors.black;
      case 'brown':
        return Color(0xFF8B4513);
      case 'red':
        return Colors.red;
      case 'orange':
        return Colors.orange;
      case 'yellow':
        return Colors.yellow;
      case 'green':
        return Colors.green;
      case 'blue':
        return Colors.blue;
      case 'violet':
        return Colors.purple;
      case 'grey':
        return Colors.grey;
      case 'white':
        return Colors.white;
      case 'gold':
        return Color(0xFFD4AF37);
      case 'silver':
        return Color(0xFFC0C0C0);
      default:
        return Colors.transparent;
    }
  }

  Widget _ReverseInput({required ValueChanged<String> onSubmitted}) {
    final _reverseCtl = TextEditingController();
    return TextField(
      controller: _reverseCtl,
      decoration: InputDecoration(
        hintText: 'e.g., 4.7k',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.white,
        prefixIcon: Icon(Icons.undo),
      ),
      onSubmitted: onSubmitted,
    );
  }
}

// -------------------- 3) Capacitor Code Helper --------------------
class CapacitorCodePage extends StatefulWidget {
  @override
  _CapacitorCodePageState createState() => _CapacitorCodePageState();
}

class _CapacitorCodePageState extends State<CapacitorCodePage> {
  final _ctl = TextEditingController();
  String _out = '';

  void _interpret() {
    final s = _ctl.text.trim();
    if (s.isEmpty)
      return setState(
        () => _out = 'Enter a capacitor code, e.g., 104, 1uF, 100n',
      );
    // Handle common formats: numeric code like 104 meaning 10 * 10^4 pF = 100000pF = 100nF
    // Many capacitor codes: 104 = 10 * 10^4 pF? Wait common is: 104 = 10 * 10^4 pF? Actually capacitor codes often mean two significant digits and multiplier in pF: '104' => 10 * 10^4 pF = 100000 pF = 100 nF
    try {
      if (RegExp(r'^\d+\$').hasMatch(s)) {
        // numeric code
        final digits = s.split('').map(int.parse).toList();
        if (digits.length >= 3) {
          final a = digits[0] * 10 + digits[1];
          final pow = digits.sublist(2).join();
          final multiplier = pow.length == 1
              ? int.parse(pow)
              : int.parse(pow); // treat as exponent
          final valuePf = a * powInt(10, multiplier);
          final valueF = valuePf * 1e-12;
          setState(() => _out = _formatCap(valueF));
          return;
        }
      }
      // Handle human-friendly: 100n, 4.7u, 0.01u, 47p
      final lower = s.toLowerCase();
      if (lower.endsWith('pf')) {
        final num = double.parse(lower.replaceAll('pf', ''));
        setState(() => _out = _formatCap(num * 1e-12));
        return;
      }
      if (lower.endsWith('n') || lower.endsWith('nf')) {
        final num = double.parse(
          lower.replaceAll('nf', '').replaceAll('n', ''),
        );
        setState(() => _out = _formatCap(num * 1e-9));
        return;
      }
      if (lower.endsWith('u') || lower.endsWith('uf')) {
        final num = double.parse(
          lower.replaceAll('uf', '').replaceAll('u', ''),
        );
        setState(() => _out = _formatCap(num * 1e-6));
        return;
      }
      setState(
        () => _out =
            'Could not interpret code. Examples: 104 -> 100nF, 4.7u -> 4.7µF, 47p -> 47pF',
      );
    } catch (e) {
      setState(() => _out = 'Error: ${e.toString()}');
    }
  }

  int powInt(int base, int exp) {
    return List.filled(exp, base).fold(1, (p, e) => p * e);
  }

  String _formatCap(double f) {
    if (f >= 1) return '${f.toStringAsFixed(6)} F';
    if (f >= 1e-3) return '${(f * 1e3).toStringAsFixed(3)} mF';
    if (f >= 1e-6) return '${(f * 1e6).toStringAsFixed(3)} µF';
    if (f >= 1e-9) return '${(f * 1e9).toStringAsFixed(3)} nF';
    return '${(f * 1e12).toStringAsFixed(3)} pF';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Capacitor Code Helper'),
        actions: [Icon(Icons.memory)],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue.shade50, Colors.white],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Enter capacitor code (e.g., 104, 4.7u, 100n, 47p)',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
            SizedBox(height: 16),
            TextField(
              controller: _ctl,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                hintText: 'e.g., 104',
                prefixIcon: Icon(Icons.memory),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            SizedBox(height: 16),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                minimumSize: Size(double.infinity, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: _interpret,
              icon: Icon(Icons.calculate),
              label: Text('Interpret'),
            ),
            SizedBox(height: 20),
            Card(
              color: Colors.blue.shade50,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text(_out, style: TextStyle(fontSize: 18)),
              ),
            ),
            SizedBox(height: 20),
            Card(
              elevation: 1,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  'Common tolerances: ±5% (J), ±10% (K), ±20% (M). Voltage ratings vary; check component marking.',
                  style: TextStyle(color: Colors.grey[700]),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// -------------------- 4) Component Pinouts --------------------
class PinoutsPage extends StatelessWidget {
  // small local database of common components
  final Map<String, Map<String, String>> pinouts = {
    'NE555 (DIP)': {
      '1': 'GND',
      '2': 'TRIG',
      '3': 'OUT',
      '4': 'RESET',
      '5': 'CTRL',
      '6': 'THRS',
      '7': 'DISCH',
      '8': 'VCC',
    },
    'ATmega328P (DIP)': {
      '1': 'PC6 (RESET)',
      '2': 'PD0 (RX)',
      '3': 'PD1 (TX)',
      '4': 'PD2',
      '5': 'PD3',
      '6': 'PD4',
      '7': 'VCC',
      '8': 'GND',
      '9': 'PB6',
      '10': 'PB7',
      '11': 'PD5',
      '12': 'PD6',
      '13': 'PD7',
      '14': 'PB0',
      '15': 'PB1',
      '16': 'PB2',
      '17': 'PB3',
      '18': 'PB4',
      '19': 'PB5',
      '20': 'AVCC',
    },
    'BC547 (TO-92)': {
      '1': 'C (Collector)',
      '2': 'B (Base)',
      '3': 'E (Emitter)',
    },
    '2N2222 (TO-92)': {'1': 'E', '2': 'B', '3': 'C'},
    'Arduino Uno (Headers)': {
      'D0-D13': 'Digital I/O',
      'A0-A5': 'Analog inputs',
      'SCL': 'A5',
      'SDA': 'A4',
    },
  };

  @override
  Widget build(BuildContext context) {
    final keys = pinouts.keys.toList();
    return Scaffold(
      appBar: AppBar(
        title: Text('Component Pinouts'),
        actions: [Icon(Icons.developer_board)],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.green.shade50, Colors.white],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: keys.length,
          itemBuilder: (context, i) {
            final k = keys[i];
            final map = pinouts[k]!;
            return Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: ExpansionTile(
                title: Text(k, style: TextStyle(fontWeight: FontWeight.bold)),
                children: map.entries
                    .map(
                      (e) => ListTile(
                        leading: Icon(Icons.pin),
                        title: Text('Pin ${e.key}'),
                        subtitle: Text(e.value),
                      ),
                    )
                    .toList(),
              ),
            );
          },
        ),
      ),
    );
  }
}

// -------------------- 5) 555 Timer Calculator --------------------
class Timer555Page extends StatefulWidget {
  @override
  _Timer555PageState createState() => _Timer555PageState();
}

class _Timer555PageState extends State<Timer555Page> {
  final _r1 = TextEditingController(text: '10000');
  final _r2 = TextEditingController(text: '10000');
  final _c = TextEditingController(text: '0.000001');

  String _out = '';

  void _calcAstable() {
    // standard astable: tHigh = 0.693*(R1+R2)*C, tLow = 0.693*R2*C
    try {
      final r1 = double.parse(_r1.text);
      final r2 = double.parse(_r2.text);
      final c = double.parse(_c.text);
      final th = 0.693 * (r1 + r2) * c;
      final tl = 0.693 * r2 * c;
      final period = th + tl;
      final freq = 1 / period;
      final duty = th / period * 100;
      setState(() {
        _out =
            'tHigh: ${_fmtTime(th)}\ntLow: ${_fmtTime(tl)}\nPeriod: ${_fmtTime(period)}\nFrequency: ${_fmtFreq(freq)}\nDuty cycle: ${duty.toStringAsFixed(2)}%';
      });
    } catch (e) {
      setState(() => _out = 'Error: ${e.toString()}');
    }
  }

  String _fmtTime(double s) {
    if (s >= 1) return s.toStringAsFixed(6) + ' s';
    if (s >= 1e-3) return (s * 1e3).toStringAsFixed(3) + ' ms';
    if (s >= 1e-6) return (s * 1e6).toStringAsFixed(3) + ' µs';
    return (s * 1e9).toStringAsFixed(3) + ' ns';
  }

  String _fmtFreq(double f) {
    if (f >= 1e6) return (f / 1e6).toStringAsFixed(3) + ' MHz';
    if (f >= 1e3) return (f / 1e3).toStringAsFixed(3) + ' kHz';
    return f.toStringAsFixed(3) + ' Hz';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('555 Timer Calculator (Astable)'),
        actions: [Icon(Icons.timer)],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.purple.shade50, Colors.white],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Enter R1, R2 in ohms and C in farads. Example: R=10000, C=0.000001 (1uF).',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
            SizedBox(height: 16),
            _buildField('R1 (Ω)', _r1, Icons.settings_input_component),
            SizedBox(height: 12),
            _buildField('R2 (Ω)', _r2, Icons.settings_input_component),
            SizedBox(height: 12),
            _buildField('C (F)', _c, Icons.memory),
            SizedBox(height: 20),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                minimumSize: Size(double.infinity, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: _calcAstable,
              icon: Icon(Icons.calculate),
              label: Text('Calculate Astable'),
            ),
            SizedBox(height: 20),
            Card(
              color: Colors.purple.shade50,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text(_out, style: TextStyle(fontSize: 18)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField(String label, TextEditingController ctl, IconData icon) {
    return TextField(
      controller: ctl,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      keyboardType: TextInputType.numberWithOptions(decimal: true),
    );
  }
}

// -------------------- 6) Wire Gauge Converter --------------------
class WireGaugePage extends StatefulWidget {
  @override
  _WireGaugePageState createState() => _WireGaugePageState();
}

class _WireGaugePageState extends State<WireGaugePage> {
  final List<Map<String, dynamic>> awgTable = [
    // simplified table: AWG, diameter mm, area mm2, ampacity (approx)
    {'awg': 0, 'dia_mm': 8.251, 'area': 67.4, 'amp': 320},
    {'awg': 2, 'dia_mm': 6.544, 'area': 33.6, 'amp': 150},
    {'awg': 4, 'dia_mm': 5.189, 'area': 21.2, 'amp': 85},
    {'awg': 6, 'dia_mm': 4.115, 'area': 13.3, 'amp': 65},
    {'awg': 8, 'dia_mm': 3.264, 'area': 8.36, 'amp': 40},
    {'awg': 10, 'dia_mm': 2.588, 'area': 5.26, 'amp': 30},
    {'awg': 12, 'dia_mm': 2.053, 'area': 3.31, 'amp': 20},
    {'awg': 14, 'dia_mm': 1.628, 'area': 2.08, 'amp': 15},
    {'awg': 16, 'dia_mm': 1.291, 'area': 1.31, 'amp': 10},
    {'awg': 18, 'dia_mm': 1.024, 'area': 0.823, 'amp': 7},
    {'awg': 20, 'dia_mm': 0.812, 'area': 0.518, 'amp': 5},
    {'awg': 22, 'dia_mm': 0.644, 'area': 0.326, 'amp': 3},
    {'awg': 24, 'dia_mm': 0.511, 'area': 0.205, 'amp': 2},
  ];

  final _inputCtl = TextEditingController();
  String _mode = 'awg-to-mm2';
  String _out = '';

  void _convert() {
    final s = _inputCtl.text.trim();
    if (s.isEmpty)
      return setState(() => _out = 'Enter AWG number or area in mm²');
    try {
      if (_mode == 'awg-to-mm2') {
        final n = int.parse(s);
        final row = awgTable.firstWhere((r) => r['awg'] == n, orElse: () => {});
        if (row.isEmpty) return setState(() => _out = 'AWG not in table');
        setState(
          () => _out =
              'AWG $n → dia ${row['dia_mm']} mm, area ${row['area']} mm², ampacity ~${row['amp']} A',
        );
      } else {
        final area = double.parse(s);
        // find closest
        Map<String, dynamic> best = awgTable[0];
        double bestDiff = (best['area'] - area).abs();
        for (var r in awgTable) {
          final diff = (r['area'] - area).abs();
          if (diff < bestDiff) {
            bestDiff = diff;
            best = r;
          }
        }
        setState(
          () => _out =
              'Closest AWG: ${best['awg']} (area ${best['area']} mm², ampacity ~${best['amp']} A)',
        );
      }
    } catch (e) {
      setState(() => _out = 'Error: ${e.toString()}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Wire Gauge Converter'),
        actions: [Icon(Icons.wifi_tethering)],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.teal.shade50, Colors.white],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Convert between AWG and mm². Select mode and enter value.',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
            SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _mode,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
              items: [
                DropdownMenuItem(value: 'awg-to-mm2', child: Text('AWG → mm²')),
                DropdownMenuItem(value: 'mm2-to-awg', child: Text('mm² → AWG')),
              ],
              onChanged: (v) => setState(() => _mode = v!),
            ),
            SizedBox(height: 12),
            TextField(
              controller: _inputCtl,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                hintText: _mode == 'awg-to-mm2' ? 'e.g., 12' : 'e.g., 2.5',
                prefixIcon: Icon(Icons.straighten),
                filled: true,
                fillColor: Colors.white,
              ),
              keyboardType: TextInputType.text,
            ),
            SizedBox(height: 20),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                minimumSize: Size(double.infinity, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: _convert,
              icon: Icon(Icons.calculate),
              label: Text('Convert'),
            ),
            SizedBox(height: 20),
            Card(
              color: Colors.teal.shade50,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text(_out, style: TextStyle(fontSize: 18)),
              ),
            ),
            SizedBox(height: 20),
            Card(
              elevation: 1,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  'Note: ampacity depends on insulation, bundling, temperature. Use as rough guide.',
                  style: TextStyle(color: Colors.grey[700]),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// End of file

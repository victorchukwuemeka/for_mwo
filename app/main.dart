import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

const api = String.fromEnvironment('API_URL');
const sample = [
  {'home': 'Lagos City', 'away': 'Abuja United', 'kickoff': 'Sat 4:00 PM',
   'pick': 'Home win', 'confidence': 68, 'reason': 'Strong home form'},
];

void main() => runApp(MaterialApp(
    title: 'Match Picks',
    theme: ThemeData(colorSchemeSeed: Colors.green),
    home: const Home()));

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  late Future<List<dynamic>> matches = load();

  Future<List<dynamic>> load() async {
    if (api.isEmpty) return sample;
    final res = await http
        .get(Uri.parse('$api/matches'))
        .timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) throw Exception('Server error');
    return jsonDecode(res.body);
  }

  Future<void> refresh() async {
    final next = load();
    setState(() { matches = next; });
    await next;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Match Picks (sample data)')),
        body: FutureBuilder<List<dynamic>>(
          future: matches,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snap.hasError) {
              return Center(
                  child: FilledButton(
                      onPressed: refresh, child: const Text('Retry')));
            }
            return RefreshIndicator(
              onRefresh: refresh,
              child: ListView(children: [
                for (final m in snap.data!)
                  Card(
                    child: ListTile(
                      title: Text('${m['home']} vs ${m['away']}'),
                      subtitle: Text(m['kickoff']),
                      trailing: Text('${m['confidence']}%'),
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => Detail(m))),
                    ),
                  ),
              ]),
            );
          },
        ),
      );
}

class Detail extends StatelessWidget {
  const Detail(this.m, {super.key});
  final dynamic m;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text('${m['home']} vs ${m['away']}')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          Text(m['pick'], style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text('Confidence: ${m['confidence']}%'),
          const SizedBox(height: 8),
          Text(m['reason']),
        ]),
      );
}

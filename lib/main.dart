
import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(const PartyTimeApp());
}

class PartyTimeApp extends StatelessWidget {
  const PartyTimeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PARTY TIME',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(
        useMaterial3: true,
        colorSchemeSeed: Colors.deepPurple,
      ),
      home: const PartyHome(),
    );
  }
}

class PartyHome extends StatefulWidget {
  const PartyHome({super.key});

  @override
  State<PartyHome> createState() => _PartyHomeState();
}

class _PartyHomeState extends State<PartyHome> {
  int page = 1;
  int points = 5000;
  int round = 0;
  int? winner;
  bool spinning = false;

  final selected = <int>{};

  final foods = [
    '🥕', '🥒', '🍖', '🍢', '🍅',
    '🌽', '🍗', '🐟', '🥩', '🍤'
  ];

  final names = [
    'Carrot', 'Cucumber', 'Meat', 'Kebab', 'Tomato',
    'Corn', 'Chicken', 'Fish', 'Steak', 'Shrimp'
  ];

  Future<void> spin() async {
    if (spinning || selected.isEmpty || points < 100) return;

    setState(() {
      spinning = true;
      winner = null;
      points -= 100;
    });

    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    final result = Random.secure().nextInt(10);

    setState(() {
      winner = result;
      round++;
      if (selected.contains(result)) {
        points += 200;
      }
      spinning = false;
    });
  }

  Widget gameScreen() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const Text(
            '👑 GADY LUCKY SPIN',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.amber,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            width: 260,
            height: 260,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const RadialGradient(
                colors: [
                  Color(0xFF7323B5),
                  Color(0xFF170B32),
                ],
              ),
              border: Border.all(
                color: Colors.amber,
                width: 6,
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                ...List.generate(10, (i) {
                  final angle = (i * 36 - 90) * pi / 180;
                  return Transform.translate(
                    offset: Offset(
                      96 * cos(angle),
                      96 * sin(angle),
                    ),
                    child: Text(
                      foods[i],
                      style: const TextStyle(fontSize: 27),
                    ),
                  );
                }),
                CircleAvatar(
                  radius: 35,
                  backgroundColor: Colors.amber,
                  child: Text(
                    winner == null ? 'SPIN' : foods[winner!],
                    style: const TextStyle(
                      fontSize: 23,
                      color: Colors.black,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text('🎮 Demo Points: $points'),
          Text('Selected: ${selected.length}/6'),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 3,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemCount: 10,
            itemBuilder: (context, i) {
              final active = selected.contains(i);
              return OutlinedButton(
                style: OutlinedButton.styleFrom(
                  backgroundColor:
                      active ? Colors.deepPurple : null,
                  side: BorderSide(
                    color: active
                        ? Colors.amber
                        : Colors.white24,
                  ),
                ),
                onPressed: spinning
                    ? null
                    : () {
                        setState(() {
                          if (active) {
                            selected.remove(i);
                          } else if (selected.length < 6) {
                            selected.add(i);
                          }
                        });
                      },
                child: Text('${foods[i]} ${names[i]}'),
              );
            },
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: FilledButton(
              onPressed:
                  spinning || selected.isEmpty ? null : spin,
              child: Text(
                spinning ? 'SPINNING...' : '🎡 SPIN',
              ),
            ),
          ),
          if (winner != null)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Result: ${foods[winner!]} '
                '${selected.contains(winner) ? "WIN!" : "Try again"}',
              ),
            ),
          const Text(
            'Demo points only. No real-money transactions.',
            style: TextStyle(
              color: Colors.white54,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('👑 PARTY TIME'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: IndexedStack(
          index: page,
          children: [
            const Center(
              child: Text('🎙️ Voice Rooms - Coming Soon'),
            ),
            gameScreen(),
            const Center(
              child: Text('💎 Wallet - Coming Soon'),
            ),
            const Center(
              child: Text('👤 Profile & Owner - Coming Soon'),
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: page,
        onDestinationSelected: (i) {
          setState(() => page = i);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.mic),
            label: 'Rooms',
          ),
          NavigationDestination(
            icon: Icon(Icons.casino),
            label: 'Gady',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet),
            label: 'Wallet',
          ),
          NavigationDestination(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}


import 'dart:math';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:url_launcher/url_launcher.dart';

const gold = Color(0xffffc947),
    violet = Color(0xff9b60ff),
    dark = Color(0xff100c23);

const firebaseKey = String.fromEnvironment('FIREBASE_API_KEY');
const firebaseAppId = String.fromEnvironment('FIREBASE_APP_ID');
const firebaseSenderId = String.fromEnvironment('FIREBASE_SENDER_ID');
const firebaseProjectId = String.fromEnvironment('FIREBASE_PROJECT_ID');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if ([firebaseKey, firebaseAppId, firebaseSenderId, firebaseProjectId]
      .every((e) => e.isNotEmpty)) {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: firebaseKey,
        appId: firebaseAppId,
        messagingSenderId: firebaseSenderId,
        projectId: firebaseProjectId,
      ),
    );
  }
  runApp(const PartyApp());
}

class PartyApp extends StatelessWidget {
  const PartyApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'PARTY TIME',
        debugShowCheckedModeBanner: false,
        theme: ThemeData.dark(useMaterial3: true).copyWith(
          scaffoldBackgroundColor: dark,
          colorScheme: ColorScheme.fromSeed(
            seedColor: violet,
            brightness: Brightness.dark,
          ),
        ),
        home: Firebase.apps.isEmpty
            ? const SetupPage()
            : const AuthGate(),
      );
}

class SetupPage extends StatelessWidget {
  const SetupPage({super.key});

  @override
  Widget build(BuildContext context) => const Scaffold(
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(30),
            child: Text(
              'PARTY TIME • Online setup required\n\n'
              'Add your own Firebase Android project configuration '
              'using --dart-define values. See README.md.\n\n'
              'No online accounts or balances are active until configured.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) => StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const LoginPage();
          return const PartyShell();
        },
      );
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final email = TextEditingController();
  final pass = TextEditingController();
  bool busy = false;

  Future<void> login(bool register) async {
    setState(() => busy = true);
    try {
      if (register) {
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: email.text.trim(),
          password: pass.text,
        );
      } else {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email.text.trim(),
          password: pass.text,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e')),
        );
      }
    }
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 390),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.diamond, color: gold, size: 72),
                  const Text(
                    'PARTY TIME',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: gold,
                    ),
                  ),
                  const SizedBox(height: 22),
                  TextField(
                    controller: email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'Email'),
                  ),
                  TextField(
                    controller: pass,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Password (6+ characters)',
                    ),
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: busy ? null : () => login(false),
                    child: const Text('Sign in'),
                  ),
                  TextButton(
                    onPressed: busy ? null : () => login(true),
                    child: const Text('Create account'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

  @override
  void dispose() {
    email.dispose();
    pass.dispose();
    super.dispose();
  }
}

class PartyShell extends StatefulWidget {
  const PartyShell({super.key});

  @override
  State<PartyShell> createState() => _PartyShellState();
}

class _PartyShellState extends State<PartyShell> {
  int tab = 0;
  final titles = [
    'Voice Rooms',
    'Gady Game',
    'Gifts',
    'Wallet',
    'Profile',
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          backgroundColor: dark,
          title: Text(
            '✦ PARTY TIME • ${titles[tab]}',
            style: const TextStyle(
              color: gold,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ),
        body: IndexedStack(
          index: tab,
          children: const [
            RoomsPage(),
            GamePage(),
            GiftsPage(),
            WalletPage(),
            ProfilePage(),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: (v) => setState(() => tab = v),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.mic), label: 'Rooms'),
            NavigationDestination(icon: Icon(Icons.casino), label: 'Gady'),
            NavigationDestination(
              icon: Icon(Icons.card_giftcard),
              label: 'Gifts',
            ),
            NavigationDestination(
              icon: Icon(Icons.diamond),
              label: 'Wallet',
            ),
            NavigationDestination(icon: Icon(Icons.person), label: 'Me'),
          ],
        ),
      );
}

Widget glossy({required Widget child}) => Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xff5b318e),
            Color(0xff21143f),
            Color(0xff0d0b1d),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: gold.withValues(alpha: .45)),
        boxShadow: [
          BoxShadow(
            color: violet.withValues(alpha: .15),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );

class RoomsPage extends StatelessWidget {
  const RoomsPage({super.key});

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(18),
        children: [
          glossy(
            child: const Column(
              children: [
                Icon(Icons.graphic_eq, size: 60, color: gold),
                Text(
                  'ROYAL VOICE CLUB',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: gold,
                  ),
                ),
                SizedBox(height: 10),
                Text('20 premium microphone seats • visual preview'),
              ],
            ),
          ),
          const SizedBox(height: 20),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
            ),
            itemCount: 20,
            itemBuilder: (c, i) => glossy(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.mic_none, color: gold),
                  Text(
                    '${i + 1}',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Live voice requires a voice provider and is not connected yet.',
            textAlign: TextAlign.center,
          ),
        ],
      );
}

class Balance extends StatelessWidget {
  const Balance({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('wallets')
          .doc(uid)
          .snapshots(),
      builder: (c, s) {
        final d = s.data?.data() ?? {};
        return glossy(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Column(
                children: [
                  const Text('💛 YELLOW'),
                  Text(
                    '${d['yellow'] ?? 0}',
                    style: const TextStyle(
                      fontSize: 24,
                      color: gold,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Column(
                children: [
                  const Text('🖤 BLACK'),
                  Text(
                    '${d['black'] ?? 0}',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class GamePage extends StatefulWidget {
  const GamePage({super.key});

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  final foods = [
    '🥕', '🥒', '🍖', '🍢', '🍅',
    '🌽', '🍗', '🐟', '🥩', '🍤',
  ];

  final names = [
    'Carrot', 'Cucumber', 'Meat', 'Kebab', 'Tomato',
    'Corn', 'Chicken', 'Fish', 'Steak', 'Shrimp',
  ];

  int selected = 0, stake = 10;
  String currency = 'yellow', result = '';
  bool spinning = false;

  Future<void> play() async {
    setState(() => spinning = true);
    try {
      final r = await FirebaseFunctions.instance
          .httpsCallable('playGady')
          .call({
        'food': selected,
        'amount': stake,
        'currency': currency,
      });

      if (mounted) {
        setState(() => result =
            'Result: ${names[(r.data['winningFood'] as num).toInt()]}'
            ' • Yellow reward: ${r.data['reward']}');
      }
    } catch (e) {
      if (mounted) setState(() => result = 'Could not play: $e');
    } finally {
      if (mounted) setState(() => spinning = false);
    }
  }

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Balance(),
          const SizedBox(height: 16),
          glossy(
            child: Column(
              children: [
                const Text(
                  '✦ GADY SPIN ✦',
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    color: gold,
                  ),
                ),
                const SizedBox(height: 12),
                AnimatedRotation(
                  turns: spinning ? 5.0 : 0.0,
                  duration: const Duration(seconds: 2),
                  child: Container(
                    width: 180,
                    height: 180,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const RadialGradient(
                        colors: [
                          gold,
                          Color(0xffb25cff),
                          dark,
                        ],
                      ),
                      border: Border.all(color: gold, width: 5),
                    ),
                    child: const Icon(
                      Icons.casino,
                      size: 85,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Free virtual diamonds only • prizes always Yellow',
                ),
                Text(result, textAlign: TextAlign.center),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(
              10,
              (i) => ChoiceChip(
                label: Text('${foods[i]} ${names[i]}'),
                selected: selected == i,
                onSelected: (_) => setState(() => selected = i),
              ),
            ),
          ),
          const SizedBox(height: 15),
          const Text('Play using'),
          SegementChoice(
            value: currency,
            onChange: (v) => setState(() => currency = v),
          ),
          Row(
            children: [
              const Text('Amount'),
              Expanded(
                child: Slider(
                  value: stake.toDouble(),
                  min: 10,
                  max: 100,
                  divisions: 9,
                  label: '$stake',
                  onChanged: (v) => setState(() => stake = v.toInt()),
                ),
              ),
            ],
          ),
          FilledButton(
            onPressed: spinning ? null : play,
            child: Text(
              spinning
                  ? 'Spinning...'
                  : 'PLAY • $stake ${currency.toUpperCase()}',
            ),
          ),
        ],
      );
}

class SegementChoice extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChange;

  const SegementChoice({
    super.key,
    required this.value,
    required this.onChange,
  });

  @override
  Widget build(BuildContext context) =>
      Segemented(value: value, onChange: onChange);
}

class Segemented extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChange;

  const Segemented({
    super.key,
    required this.value,
    required this.onChange,
  });

  @override
  Widget build(BuildContext context) => SegmentedButton<String>(
        segments: const [
          ButtonSegment(
            value: 'yellow',
            label: Text('💛 Yellow'),
          ),
          ButtonSegment(
            value: 'black',
            label: Text('🖤 Black'),
          ),
        ],
        selected: {value},
        onSelectionChanged: (s) => onChange(s.first),
      );
}

class GiftsPage extends StatefulWidget {
  const GiftsPage({super.key});

  @override
  State<GiftsPage> createState() => _GiftsPageState();
}

class _GiftsPageState extends State<GiftsPage> {
  final recipient = TextEditingController();
  String message = '';

  Future<void> send(String gift) async {
    try {
      final r = await FirebaseFunctions.instance
          .httpsCallable('sendGift')
          .call({
        'recipientUid': recipient.text.trim(),
        'gift': gift,
      });

      if (mounted) {
        setState(() => message =
            'Gift sent • recipient received '
            '${r.data['received']} Black Diamonds');
      }
    } catch (e) {
      if (mounted) setState(() => message = '$e');
    }
  }

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Balance(),
          const SizedBox(height: 16),
          TextField(
            controller: recipient,
            decoration: const InputDecoration(
              labelText: 'Recipient user ID',
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Gifts cost Black Diamonds • receiver gets 30% back in Black',
          ),
          ...['Rose', 'Crown', 'Royal Car', 'Dragon'].map(
            (g) => Padding(
              padding: const EdgeInsets.only(top: 12),
              child: glossy(
                child: ListTile(
                  leading: Text(
                    {
                      'Rose': '🌹',
                      'Crown': '👑',
                      'Royal Car': '🏎️',
                      'Dragon': '🐉',
                    }[g]!,
                    style: const TextStyle(fontSize: 35),
                  ),
                  title: Text(g),
                  subtitle: Text(
                    '${{
                      'Rose': 100,
                      'Crown': 500,
                      'Royal Car': 1000,
                      'Dragon': 5000,
                    }[g]} Black',
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.send, color: gold),
                    onPressed: () => send(g),
                  ),
                ),
              ),
            ),
          ),
          Text(message),
        ],
      );

  @override
  void dispose() {
    recipient.dispose();
    super.dispose();
  }
}

class WalletPage extends StatefulWidget {
  const WalletPage({super.key});

  @override
  State<WalletPage> createState() => _WalletPageState();
}

class _WalletPageState extends State<WalletPage> {
  final note = TextEditingController();
  String message = '';

  Future<void> request() async {
    try {
      await FirebaseFirestore.instance.collection('requests').add({
        'uid': FirebaseAuth.instance.currentUser!.uid,
        'message': note.text,
        'createdAt': FieldValue.serverTimestamp(),
        'status': 'open',
      });
      if (mounted) setState(() => message = 'Request submitted');
    } catch (e) {
      if (mounted) setState(() => message = '$e');
    }
  }

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Balance(),
          const SizedBox(height: 18),
          glossy(
            child: Column(
              children: [
                const Text(
                  'REQUEST FREE DIAMONDS',
                  style: TextStyle(
                    color: gold,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: note,
                  decoration: const InputDecoration(
                    labelText: 'Message to owner',
                  ),
                ),
                FilledButton(
                  onPressed: request,
                  child: const Text('Message Owner'),
                ),
                TextButton(
                  onPressed: () => launchUrl(
                    Uri.parse(
                      'https://wa.me/966591617564?text=Hello%2C%20I%20want%20to%20request%20free%20diamonds%20for%20PARTY%20TIME.',
                    ),
                  ),
                  child: const Text('Contact Owner on WhatsApp'),
                ),
                Text(message),
              ],
            ),
          ),
        ],
      );

  @override
  void dispose() {
    note.dispose();
    super.dispose();
  }
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser!;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        glossy(
          child: Column(
            children: [
              const CircleAvatar(
                radius: 40,
                child: Icon(Icons.person, size: 50),
              ),
              const SizedBox(height: 12),
              Text(user.email ?? 'User'),
              SelectableText('User ID: ${user.uid}'),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => FirebaseAuth.instance.signOut(),
                child: const Text('Sign out'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        FutureBuilder<IdTokenResult>(
          future: user.getIdTokenResult(),
          builder: (c, s) => s.data?.claims?['admin'] == true
              ? const OwnerPanel()
              : const Text(
                  'Owner dashboard appears for verified admin accounts only.',
                ),
        ),
      ],
    );
  }
}

class OwnerPanel extends StatefulWidget {
  const OwnerPanel({super.key});

  @override
  State<OwnerPanel> createState() => _OwnerPanelState();
}

class _OwnerPanelState extends State<OwnerPanel> {
  final uid = TextEditingController();
  int amount = 100;
  String currency = 'yellow', status = '';

  Future<void> grant() async {
    try {
      await FirebaseFunctions.instance
          .httpsCallable('grantDiamonds')
          .call({
        'recipientUid': uid.text.trim(),
        'currency': currency,
        'amount': amount,
      });
      if (mounted) setState(() => status = 'Grant completed');
    } catch (e) {
      if (mounted) setState(() => status = '$e');
    }
  }

  @override
  Widget build(BuildContext context) => glossy(
        child: Column(
          children: [
            const Text(
              '👑 OWNER DASHBOARD',
              style: TextStyle(color: gold, fontSize: 22),
            ),
            TextField(
              controller: uid,
              decoration: const InputDecoration(labelText: 'User ID'),
            ),
            Segemented(
              value: currency,
              onChange: (v) => setState(() => currency = v),
            ),
            Row(
              children: [
                const Text('Amount'),
                Expanded(
                  child: Slider(
                    value: amount.toDouble(),
                    min: 100,
                    max: 10000,
                    divisions: 99,
                    onChanged: (v) =>
                        setState(() => amount = v.toInt()),
                  ),
                ),
              ],
            ),
            Text('$amount'),
            FilledButton(
              onPressed: grant,
              child: const Text('Grant free diamonds'),
            ),
            Text(status),
          ],
        ),
      );

  @override
  void dispose() {
    uid.dispose();
    super.dispose();
  }
}

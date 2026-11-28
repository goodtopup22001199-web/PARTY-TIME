import 'package:flutter/material.dart';

void main() => runApp(const PartyTimeApp());

const bg = Color(0xFF10091F);
const panel = Color(0xFF28113D);
const purple = Color(0xFFBE35F6);
const gold = Color(0xFFFFC247);
const muted = Color(0xFFBCA8CC);

class PartyTimeApp extends StatelessWidget {
  const PartyTimeApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'PARTY TIME', debugShowCheckedModeBanner: false,
    theme: ThemeData(brightness: Brightness.dark, scaffoldBackgroundColor: bg,
      colorScheme: ColorScheme.fromSeed(seedColor: purple, brightness: Brightness.dark),
      useMaterial3: true), home: const LoginPage());
}

class NeonPage extends StatelessWidget {
  final String title;
  final Widget child;
  final bool back;
  const NeonPage({super.key, required this.title, required this.child, this.back = true});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(backgroundColor: bg, centerTitle: true,
      automaticallyImplyLeading: back,
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w900, color: gold, letterSpacing: 1))),
    body: Container(decoration: const BoxDecoration(gradient: LinearGradient(
      begin: Alignment.topCenter, end: Alignment.bottomCenter,
      colors: [Color(0xFF240B3B), bg, Color(0xFF1B0730)])),
      child: SafeArea(child: child)));
}

Widget glowCard({required Widget child, EdgeInsets padding = const EdgeInsets.all(15)}) =>
  Container(padding: padding, decoration: BoxDecoration(
    gradient: const LinearGradient(colors: [Color(0xFF43145E), Color(0xFF230D39)]),
    borderRadius: BorderRadius.circular(20), border: Border.all(color: purple.withOpacity(.65), width: 1.2),
    boxShadow: [BoxShadow(color: purple.withOpacity(.16), blurRadius: 16)]), child: child);

Widget actionButton(String label, VoidCallback onTap, {IconData? icon}) =>
  SizedBox(width: double.infinity, height: 51, child: ElevatedButton.icon(
    onPressed: onTap, icon: Icon(icon ?? Icons.auto_awesome, color: bg),
    label: Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
    style: ElevatedButton.styleFrom(backgroundColor: gold, foregroundColor: bg,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)))));

void go(BuildContext context, Widget page) => Navigator.push(context, MaterialPageRoute(builder: (_) => page));

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}
class _LoginPageState extends State<LoginPage> {
  final email = TextEditingController();
  final password = TextEditingController();
  @override
  void dispose() { email.dispose(); password.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => NeonPage(title: 'PARTY TIME', back: false,
    child: ListView(padding: const EdgeInsets.all(25), children: [
      const SizedBox(height: 12), ClipRRect(borderRadius: BorderRadius.circular(30),
        child: Image.asset('assets/logo.png', height: 220, fit: BoxFit.contain)),
      const SizedBox(height: 24), const Center(child: Text('WELCOME TO THE PARTY',
        style: TextStyle(color: gold, fontSize: 19, fontWeight: FontWeight.bold))),
      const SizedBox(height: 28), TextField(controller: email,
        decoration: const InputDecoration(prefixIcon: Icon(Icons.email_outlined), labelText: 'Email / Phone', border: OutlineInputBorder())),
      const SizedBox(height: 14), TextField(controller: password, obscureText: true,
        decoration: const InputDecoration(prefixIcon: Icon(Icons.lock_outline), labelText: 'Password', border: OutlineInputBorder())),
      const SizedBox(height: 20), actionButton('Enter Demo App', () => go(context, const HomePage()), icon: Icons.login),
      const SizedBox(height: 15), const Text('UI preview only — no account is created or authenticated.',
        textAlign: TextAlign.center, style: TextStyle(color: muted)),
    ]));
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}
class _HomePageState extends State<HomePage> {
  int tab = 0;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: IndexedStack(index: tab, children: [
      homeContent(context), const RoomsPage(embedded: true), const MessagesPage(), const ProfilePage(embedded: true)])),
    bottomNavigationBar: NavigationBar(backgroundColor: const Color(0xFF210D35),
      indicatorColor: purple.withOpacity(.35), selectedIndex: tab, onDestinationSelected: (v) => setState(() => tab = v),
      destinations: const [NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
        NavigationDestination(icon: Icon(Icons.mic), label: 'Rooms'),
        NavigationDestination(icon: Icon(Icons.chat_bubble_outline), label: 'Messages'),
        NavigationDestination(icon: Icon(Icons.person), label: 'Me')]));
}

Widget homeContent(BuildContext context) => ListView(padding: const EdgeInsets.all(17), children: [
  Row(children: [const CircleAvatar(radius: 25, backgroundColor: purple, child: Icon(Icons.person, size: 32)),
    const SizedBox(width: 10), const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
      children: [Text('Alex_king 👑', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 19)),
        Text('Welcome back!', style: TextStyle(color: muted))])),
    IconButton(onPressed: () => go(context, const WalletPage()), icon: const Icon(Icons.diamond, color: gold))]),
  const SizedBox(height: 20), glowCard(child: Row(children: [
    Image.asset('assets/logo.png', height: 82, width: 82, fit: BoxFit.cover),
    const SizedBox(width: 12), const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
      children: [Text('PARTY TIME', style: TextStyle(color: gold, fontWeight: FontWeight.w900, fontSize: 23)),
        Text('Your world of voice & fun', style: TextStyle(color: muted))]))])),
  const SizedBox(height: 20), GridView.count(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
    crossAxisCount: 4, mainAxisSpacing: 12, crossAxisSpacing: 10, childAspectRatio: .8,
    children: [
      feature(context, Icons.mic, 'Live Rooms', const RoomsPage()),
      feature(context, Icons.sports_esports, 'Games', const GamesPage()),
      feature(context, Icons.card_giftcard, 'Gifts', const GiftsPage()),
      feature(context, Icons.workspace_premium, 'VIP', const VipPage()),
      feature(context, Icons.account_balance_wallet, 'Wallet', const WalletPage()),
      feature(context, Icons.emoji_events, 'Ranking', const RankingPage()),
      feature(context, Icons.family_restroom, 'Family', const FamilyPage()),
      feature(context, Icons.admin_panel_settings, 'Owner', const OwnerPage()),
    ]),
  const SizedBox(height: 14), const Animated3DArt(asset: 'assets/dragon_tiger.jpg', height: 135), const SizedBox(height: 24), const Text('🔥 Popular Rooms', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold, color: gold)),
  const SizedBox(height: 12), ...['Party Lounge 🎤🔥', 'Music & Chill 🎶', 'Friends Club 👑'].map((name) =>
    Padding(padding: const EdgeInsets.only(bottom: 12), child: InkWell(onTap: () => go(context, VoiceRoomPage(name: name)),
      child: glowCard(child: Row(children: [const CircleAvatar(backgroundColor: purple, child: Icon(Icons.mic)),
        const SizedBox(width: 12), Expanded(child: Text(name, style: const TextStyle(fontWeight: FontWeight.bold))),
        const Text('Join  ❯', style: TextStyle(color: gold))]))))),
]);

Widget feature(BuildContext context, IconData icon, String name, Widget page) => InkWell(
  onTap: () => go(context, page), child: glowCard(padding: const EdgeInsets.all(5), child: Column(
    mainAxisAlignment: MainAxisAlignment.center, children: [Icon(icon, size: 32, color: gold),
      const SizedBox(height: 8), Text(name, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11))])));

class RoomsPage extends StatelessWidget {
  final bool embedded;
  const RoomsPage({super.key, this.embedded = false});
  @override
  Widget build(BuildContext context) {
    final body = ListView(padding: const EdgeInsets.all(16), children: [
      const Text('Explore live voice rooms', style: TextStyle(fontSize: 23, color: gold, fontWeight: FontWeight.bold)),
      const SizedBox(height: 18), ...['Party Lounge 🎤🔥', 'Music & Chill 🎶', 'Friends Club 👑', 'Night Talk 🌙', 'Royal Family 💎'].map((name) =>
        Padding(padding: const EdgeInsets.only(bottom: 13), child: InkWell(
          onTap: () => go(context, VoiceRoomPage(name: name)),
          child: glowCard(child: ListTile(leading: const Icon(Icons.headset_mic, color: gold), title: Text(name),
            subtitle: const Text('Demo room • 8 microphone seats'), trailing: const Icon(Icons.arrow_forward_ios, color: gold))))))]);
    return embedded ? body : NeonPage(title: 'LIVE ROOMS', child: body);
  }
}

class VoiceRoomPage extends StatefulWidget {
  final String name;
  const VoiceRoomPage({super.key, required this.name});
  @override
  State<VoiceRoomPage> createState() => _VoiceRoomPageState();
}
class _VoiceRoomPageState extends State<VoiceRoomPage> {
  bool muted = false;
  int seat = -1;
  final chat = TextEditingController();
  final messages = <String>['👑 Welcome to the room!', '✨ Enjoy the party!'];
  @override
  void dispose() { chat.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => NeonPage(title: widget.name, child: Column(children: [
    const SizedBox(height: 15), const CircleAvatar(radius: 38, backgroundColor: purple,
      child: Icon(Icons.workspace_premium, color: gold, size: 48)),
    const SizedBox(height: 8), const Text('Host_Queen 👑', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
    const SizedBox(height: 20), Expanded(flex: 3, child: GridView.builder(padding: const EdgeInsets.symmetric(horizontal: 25),
      itemCount: 8, gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4, crossAxisSpacing: 15, mainAxisSpacing: 18), itemBuilder: (context, i) =>
        InkWell(onTap: () => setState(() => seat = seat == i ? -1 : i), child: Column(children: [
          CircleAvatar(radius: 25, backgroundColor: seat == i ? gold : panel,
            child: Icon(seat == i ? Icons.person : Icons.add, color: seat == i ? bg : purple)),
          Text(seat == i ? 'You' : 'Seat ${i + 1}', style: const TextStyle(fontSize: 10))])))),
    const Padding(padding: EdgeInsets.all(8), child: Text('🎁  ✨  💎  👑  🔥', style: TextStyle(fontSize: 29))),
    Expanded(flex: 2, child: ListView(children: messages.map((m) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 5), child: Text(m))).toList())),
    Padding(padding: const EdgeInsets.all(12), child: Row(children: [
      Expanded(child: TextField(controller: chat, decoration: const InputDecoration(hintText: 'Say something...',
        border: OutlineInputBorder()))),
      IconButton(onPressed: () { if (chat.text.trim().isNotEmpty) setState(() {
        messages.add('You: ${chat.text.trim()}'); chat.clear(); }); }, icon: const Icon(Icons.send, color: gold)),
      IconButton(onPressed: () => go(context, const GiftsPage()), icon: const Icon(Icons.card_giftcard, color: gold)),
      IconButton(onPressed: () => setState(() => muted = !muted),
        icon: Icon(muted ? Icons.mic_off : Icons.mic, color: gold)),
    ])),
    const Padding(padding: EdgeInsets.only(bottom: 10), child: Text('Demo only: microphone and messages are local UI states.',
      style: TextStyle(color: muted, fontSize: 10))),
  ]));
}

// Animated pseudo-3D cards: layered shadows, perspective and supplied rendered artwork.
class Animated3DArt extends StatefulWidget {
  final String asset;
  final double height;
  const Animated3DArt({super.key, required this.asset, this.height = 110});
  @override
  State<Animated3DArt> createState() => _Animated3DArtState();
}
class _Animated3DArtState extends State<Animated3DArt> with SingleTickerProviderStateMixin {
  late final AnimationController controller = AnimationController(
    vsync: this, duration: const Duration(milliseconds: 2800))..repeat(reverse: true);
  @override
  void dispose() { controller.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller, builder: (context, child) {
      final t = controller.value;
      return Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()..setEntry(3, 2, .001)
          ..rotateY((t - .5) * .20)..rotateX((.5 - t) * .09),
        child: Container(height: widget.height,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(18),
            boxShadow: [BoxShadow(color: purple.withOpacity(.22 + t * .24), blurRadius: 13 + t * 12, spreadRadius: 1)]),
          child: ClipRRect(borderRadius: BorderRadius.circular(18),
            child: Image.asset(widget.asset, fit: BoxFit.cover, width: double.infinity))));
    });
}

class GiftsPage extends StatelessWidget {
  const GiftsPage({super.key});
  @override
  Widget build(BuildContext context) {
    const gifts = [('Royal Crown', '88'), ('Supercar', '1888'),
      ('Castle', '2888'), ('Love Heart', '520'), ('Phoenix', '6666'),
      ('Luxury Ship', '9999'), ('Golden Lion', '12999'), ('Diamond Ring', '19999'),
      ('Royal Throne', '29999')];
    return NeonPage(title: '3D GIFTS', child: GridView.builder(padding: const EdgeInsets.all(12),
      itemCount: gifts.length, gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3, crossAxisSpacing: 9, mainAxisSpacing: 11, childAspectRatio: .68),
      itemBuilder: (context, i) => InkWell(onTap: () => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${gifts[i].$1} is a 3D-style preview. No diamonds charged.'))),
        child: glowCard(padding: const EdgeInsets.all(5), child: Column(children: [
          Expanded(child: Animated3DArt(asset: 'assets/gift_$i.jpg', height: 120)),
          const SizedBox(height: 7), Text(gifts[i].$1, textAlign: TextAlign.center,
            maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11)),
          Text('💎 ${gifts[i].$2}', style: const TextStyle(color: gold, fontSize: 12))]))));
  }
}

class GamesPage extends StatelessWidget {
  const GamesPage({super.key});
  @override
  Widget build(BuildContext context) => NeonPage(title: 'GAMES', child: ListView(padding: const EdgeInsets.all(18),
    children: [const Animated3DArt(asset: 'assets/dragon_tiger.jpg', height: 180), const SizedBox(height: 16), const Text('🎮 Party Games', style: TextStyle(color: gold, fontSize: 26, fontWeight: FontWeight.bold)),
      const SizedBox(height: 18), ...[('🎲', 'Dice'), ('🎱', 'Pool'), ('🧩', 'Trivia'), ('🎯', 'Target Challenge'),
        ('🃏', 'Memory Cards'), ('🎡', 'Party Wheel')].map((g) => Padding(padding: const EdgeInsets.only(bottom: 13),
        child: InkWell(onTap: () => ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${g.$2} gameplay is not implemented yet.'))),
          child: glowCard(child: ListTile(leading: Text(g.$1, style: const TextStyle(fontSize: 32)),
            title: Text(g.$2), trailing: const Icon(Icons.chevron_right, color: gold))))))]));
}

class VipPage extends StatelessWidget {
  const VipPage({super.key});
  @override
  Widget build(BuildContext context) => NeonPage(title: 'VIP MEMBERSHIP', child: ListView(padding: const EdgeInsets.all(18),
    children: [for (final item in [('👑', 'VIP', 'Special badge • exclusive gifts • room effects'),
      ('💎', 'SVIP', 'Luxury gifts • priority support • room management')])
      Padding(padding: const EdgeInsets.only(bottom: 18), child: glowCard(child: Column(children: [
        Text(item.$1, style: const TextStyle(fontSize: 65)), Text(item.$2,
          style: const TextStyle(fontSize: 29, color: gold, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12), Text(item.$3, textAlign: TextAlign.center),
        const SizedBox(height: 16), actionButton('Preview ${item.$2}', () => ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Subscriptions are not connected.'))))])))]));
}

class WalletPage extends StatelessWidget {
  const WalletPage({super.key});
  @override
  Widget build(BuildContext context) => NeonPage(title: 'WALLET', child: ListView(padding: const EdgeInsets.all(18),
    children: [glowCard(child: const Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
      Column(children: [Text('🪙 Coins'), Text('10,000,000', style: TextStyle(fontSize: 22, color: gold))]),
      Column(children: [Text('💎 Diamonds'), Text('5,000', style: TextStyle(fontSize: 22, color: gold))])])),
      const SizedBox(height: 20), const Text('Demo balances — not real funds', style: TextStyle(color: muted)),
      const SizedBox(height: 20), ...['Top Up', 'Send', 'Convert', 'History'].map((label) => Padding(
        padding: const EdgeInsets.only(bottom: 12), child: actionButton(label, () => ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('$label is not connected to a payment service.'))))))]));
}

class ProfilePage extends StatelessWidget {
  final bool embedded;
  const ProfilePage({super.key, this.embedded = false});
  @override
  Widget build(BuildContext context) {
    final body = ListView(padding: const EdgeInsets.all(18), children: [
      const SizedBox(height: 18), const CircleAvatar(radius: 47, backgroundColor: purple,
        child: Icon(Icons.person, size: 62, color: gold)),
      const SizedBox(height: 10), const Center(child: Text('Alex_king 👑', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold))),
      const Center(child: Text('ID: 8901234 • Lv.36', style: TextStyle(color: muted))),
      const SizedBox(height: 18), glowCard(child: const Row(mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [Text('632\nFollowing', textAlign: TextAlign.center), Text('12.5K\nFans', textAlign: TextAlign.center),
          Text('3.8M\nCoins', textAlign: TextAlign.center)])),
      const SizedBox(height: 18), ...['My Rooms', 'My Family', 'Agency Center', 'VIP Center', 'Gift Collection', 'Settings', 'Owner Dashboard']
        .map((label) => Padding(padding: const EdgeInsets.only(bottom: 10), child: InkWell(
          onTap: () => go(context, label == 'Owner Dashboard' ? const OwnerPage() : SimplePage(title: label)),
          child: glowCard(child: Row(children: [const Icon(Icons.star, color: gold), const SizedBox(width: 12),
            Expanded(child: Text(label)), const Icon(Icons.chevron_right)]))))) ]);
    return embedded ? body : NeonPage(title: 'PROFILE', child: body);
  }
}

class MessagesPage extends StatelessWidget {
  const MessagesPage({super.key});
  @override
  Widget build(BuildContext context) => const Center(child: Text('💬\nPrivate messaging backend is not connected yet.',
    textAlign: TextAlign.center, style: TextStyle(fontSize: 18, color: muted)));
}
class RankingPage extends StatelessWidget {
  const RankingPage({super.key});
  @override
  Widget build(BuildContext context) => NeonPage(title: 'RANKING', child: ListView(children: [
    for (int i = 0; i < 8; i++) ListTile(leading: Text('${i + 1}', style: const TextStyle(color: gold, fontSize: 22)),
      title: Text('Royal Member ${i + 1}'), trailing: const Icon(Icons.emoji_events, color: gold))]));
}
class FamilyPage extends StatelessWidget {
  const FamilyPage({super.key});
  @override
  Widget build(BuildContext context) => const NeonPage(title: 'FAMILY',
    child: Center(child: Text('👑 Family management preview\nBackend setup required.', textAlign: TextAlign.center)));
}
class OwnerPage extends StatelessWidget {
  const OwnerPage({super.key});
  @override
  Widget build(BuildContext context) => NeonPage(title: 'OWNER DASHBOARD', child: ListView(padding: const EdgeInsets.all(18),
    children: [const Text('ADMIN UI PREVIEW ONLY', style: TextStyle(color: gold, fontWeight: FontWeight.bold)),
      const SizedBox(height: 12), const Text('No real admin privileges or database changes are available.'),
      const SizedBox(height: 18), ...['Users', 'Voice Rooms', 'Coins & Diamonds', 'Gifts', 'VIP Memberships', 'Events', 'Reports']
        .map((s) => Padding(padding: const EdgeInsets.only(bottom: 10),
          child: glowCard(child: ListTile(leading: const Icon(Icons.admin_panel_settings, color: gold),
            title: Text(s), trailing: const Text('Preview')))))]));
}
class SimplePage extends StatelessWidget {
  final String title;
  const SimplePage({super.key, required this.title});
  @override
  Widget build(BuildContext context) => NeonPage(title: title,
    child: Center(child: Text('$title — coming soon', style: const TextStyle(color: muted))));
}

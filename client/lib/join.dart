import 'package:material_ui/material_ui.dart';
import 'package:torchtogether_client/torchtogether_client.dart';

import 'torch_pad.dart';

final client = Client(
  const String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://localhost:8080/',
  ),
);

class JoinPage extends StatefulWidget {
  const JoinPage({super.key, required this.code});
  final String code;
  @override
  State<JoinPage> createState() => _JoinPageState();
}

class _JoinPageState extends State<JoinPage> {
  late final code = TextEditingController(text: widget.code);
  final name = TextEditingController();
  bool busy = false;
  String? error;
  @override
  void dispose() {
    name.dispose();
    code.dispose();
    super.dispose();
  }

  Future<void> join() async {
    if (busy) return;
    if (name.text.trim().isEmpty || code.text.trim().length != 6) {
      setState(() => error = 'Enter a six-character room code and your name.');
      return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final ticket = await client.room.join(
        code.text.trim().toUpperCase(),
        name.text.trim(),
      );
      if (!mounted) return;
      FocusScope.of(context).unfocus();
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => TorchPadScreen(ticket: ticket)),
      );
      if (mounted) code.clear();
    } on RoomException catch (e) {
      if (mounted) setState(() => error = e.message);
    } catch (_) {
      if (mounted) {
        setState(() => error = 'Could not reach the host. Check your Wi-Fi.');
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Container(
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/images/underwater_city.png'),
          fit: BoxFit.cover,
          colorFilter: ColorFilter.mode(Color(0x99041722), BlendMode.darken),
        ),
      ),
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'assets/images/torch_together_logo.png',
                    width: 230,
                  ),
                  const SizedBox(height: 30),
                  const Text(
                    'Join the expedition',
                    style: TextStyle(
                      fontSize: 26,
                      color: Color(0xffffdf91),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: code,
                    enabled: !busy,
                    textCapitalization: TextCapitalization.characters,
                    maxLength: 6,
                    decoration: const InputDecoration(
                      labelText: 'Room code',
                      filled: true,
                      counterText: '',
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: name,
                    enabled: !busy,
                    maxLength: 24,
                    onSubmitted: (_) => join(),
                    decoration: const InputDecoration(
                      labelText: 'Explorer name',
                      filled: true,
                    ),
                  ),
                  if (error != null)
                    Text(
                      error!,
                      style: const TextStyle(color: Color(0xffffde95)),
                    ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton(
                      onPressed: busy ? null : join,
                      child: Text(busy ? 'Joining…' : 'Join expedition'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

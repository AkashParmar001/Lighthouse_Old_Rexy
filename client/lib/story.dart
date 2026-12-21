import 'package:material_ui/material_ui.dart';

const atlas = 'assets/images/environment/luma.png';
const gold = Color(0xffffdc8d);
const relics = ['Statue', 'Books', 'Lens', 'Globe', 'Chest'];
const signals = [
  'Two hands carved in stone. One is still warm.',
  'The last ferry carried a passenger who died twelve years ago.',
  'Through the lens, the bell tower is sending a heartbeat.',
  'The globe hides a second Luma, one minute behind ours.',
  'A wedding ring turns inside the lock. Someone turns it back.',
];
const entries = [
  '''The bronze woman at Coral Court has a mason’s thumbprint on her cheek. I know it. I kissed that thumb every morning before my shift at the locks.

Inez used to say my statues made everyone look too brave. On the day the sirens sounded, she took my chisel and gave this one a trembling lower lip. Under its open hand you find two dates. Our wedding day, and tomorrow.''',
  '''The ferry ledger smells of oranges. The captain kept peels between the pages to discourage silverfish. There are 413 names on the last crossing. I checked each one when I was twenty-six. I checked them again at thirty, and every winter after.

Tonight a line of wet blue ink pushes through the paper. Passenger 414, Inez Vale. Fare paid with half a brass ring. Destination, the far side of the minute.''',
  '''Hold the lens over the wreck. The bubbles fall. A gull rises from the water tail first. High above, a woman on the bell platform taps a wrench against a pipe. Two quick strokes. A pause. Three slow ones.

That was our knock when we rented the room above the bakery. I tap it back with my knife. She drops the wrench. For twelve years I have spoken to a grave. For her I have been gone less than a minute.''',
  '''The little globe opens along the equator. Inside, two cities turn on separate gears. When Inez shut the floodgate, the observatory caught the final minute of Luma like a fly in amber. She kept the wave still long enough for the ferry to escape.

The gears are wearing thin. To bring them together, someone must release the gate from this side. The water will take the archive, the bakery, every street I can still walk in my sleep. I put my hand on the lever.''',
  '''The chest holds a cylinder of wax and the other half of my ring. I turn the crank. Her voice is very close.

“Sol, if you are listening, I know what you will try. You will swim back alone and trade places with me. I married a brilliant engineer with a terrible habit of solving everything by disappearing. Ask for help. Light both banks. Let the river see its way out.”

So I send the divers my last flare. You answer.''',
];
const prologue = '''Every winter, for twelve years, I have taken a little boat to the place where our kitchen used to be. I drop two oranges into the sea. One for me and one for Inez, who rang the evacuation bell until the tower went under.

This morning one came back peeled.

A strip of brass was tucked beneath the skin. On it, in my wife’s crooked hand, five little pictures and a warning. The city will rise into view for ninety seconds. Find the five anchors of the lost minute. Hold two lights together over each for one full second. One beam shows what was. The other shows what might still be.

My name is Sol. I have a boat, a failing lamp and a question I am afraid to ask. Will you dive with me?''';
const ending = '''Your lights meet. I pull the lever. The whole city gives a small, domestic sigh, like a kettle taken off the stove. Water rushes through the empty streets. A bell strikes thirteen.

Inez comes up beside the boat, furious that I have gone grey without her. Then she sees the date painted on the buoy. We sit until dawn with our feet in the water. She asks about her father. I tell her he lived to see the new harbor. I tell her he waited for her every Sunday. There are things even five lights cannot bring back.

“Do you still take your coffee bitter?” she asks at last.

“No,” I say. “You’ll have to get to know me again.”

She takes an orange from my coat and splits it with her thumbnail. “Good,” she says. “I loved that part.”

Years later the children below our window learn to tell time by two bells. The first rings from the new harbor. A minute later, from somewhere under the waves, the second answers.''';
const ebb = '''The current takes the boat sideways. I cut the anchor rope before it pulls you under. On the way home, nobody asks whether we will try again. You are already drawing the channels on the back of the ferry ledger.

At the jetty I hear two quick knocks against the hull. I wait. Three slow ones. This time we all knock back.''';

class JournalButton extends StatelessWidget {
  const JournalButton({
    super.key,
    this.found = const {},
    this.finished = false,
  });
  final Set<int> found;
  final bool finished;
  @override
  Widget build(BuildContext context) => FilledButton.tonalIcon(
    icon: const Icon(Icons.menu_book_rounded, size: 18),
    label: Text(finished ? 'Read the ending' : 'Map & story'),
    onPressed: () => showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: const Color(0xff06232c),
        insetPadding: const EdgeInsets.all(14),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: const Text(
                  'LUMA   /   The lost minute',
                  style: TextStyle(color: gold, fontWeight: FontWeight.bold),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                  children: [
                    if (finished)
                      chapter(
                        found.length == 5 ? 'The thirteenth bell' : 'The ebb',
                        found.length == 5 ? ending : ebb,
                      ),
                    SizedBox(
                      height: MediaQuery.sizeOf(ctx).height * .36,
                      child: InteractiveViewer(
                        maxScale: 5,
                        child: Image.asset(atlas, fit: BoxFit.contain),
                      ),
                    ),
                    const Text(
                      'Pinch or scroll to zoom  •  Coral Court, Bell Tower, Glass Garden, West Wreck and the Observatory',
                      style: TextStyle(color: gold),
                    ),
                    chapter('Sol’s log   /   The orange', prologue),
                    for (int i = 0; i < 5; i++)
                      if (found.contains(i))
                        chapter('0${i + 1}    ${relics[i]}', entries[i])
                      else
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            '0${i + 1}    ${relics[i]}   •   Still submerged',
                            style: const TextStyle(color: Colors.white54),
                          ),
                        ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  Widget chapter(String title, String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 15),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            color: gold,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          text,
          style: const TextStyle(
            fontSize: 17,
            height: 1.5,
            color: Color(0xffe2f1ec),
          ),
        ),
      ],
    ),
  );
}

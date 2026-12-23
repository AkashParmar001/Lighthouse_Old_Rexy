# Story writer • feature/story-engine

Read [shared rules](../TEAM.md). Edit chapters.json and endings.json only, with optional CREDITS.md for sources. Both JSON files are live game inputs. No code, HTML, audio files, markdown syntax or external links. Use plain English and UTF-8. Keep the files valid after every change.

## Chapter format

Keep exactly the keys bell, garden, wreck, court, gate, archives and observatory. Each value is a single object like this example for bell.

~~~json
{
  "title": "A bell without a rope",
  "body": "The rim is warm. Sol scratched his initials beside hers, then struck his own out.",
  "choices": ["Keep it ringing", "Muffle the bell"],
  "signal": "a warm bell with no rope",
  "speaker": "Pell • Bell keeper",
  "love": "He asked for my hammer. By dawn only her initials remained.",
  "past": "Each toll buys a breath below the water."
}
~~~

| Key | Maximum characters | Required meaning |
|---|---:|---|
| title | 60 | Memory heading |
| body | 750 | Discovery before the choice |
| choices | 40 each | Two distinct actions in order, empty array for observatory |
| signal | 100 | Concrete noun phrase after “I sense …” with no final period |
| speaker | 40 | Name and occupation |
| love | 400 | Witness account of Sol and Inez |
| past | 400 | Witness account of the city |

## Frozen decision meanings

| Site | First choice, index 0 | Second choice, index 1 |
|---|---|---|
| bell | Preserve ringing | Silence it |
| garden | Plant seed | Take fruit |
| wreck | Raise lantern | Keep ring |
| court | Free hands | Seal note |
| gate | Bind gears | Split gears |
| archives | Send voice | Keep recording |

- Do not reverse, reorder or redefine decisions. First accepted choice is final for the entire room. No individual inventory or personalized quest flags exist. ECHO reads these exact indices. Keep the Observatory speaker Sol because the early interaction names him.
- Write each memory so it makes sense first, third or last. Never refer to another discovery as already completed. Give one physical detail, one emotional revelation and a meaningful decision. Avoid fabricating game mechanics, fixed distances, compass bearings, mandatory order or instructions tied to a device.
- Preserve the timeline. Inez trapped Luma in a repeating minute to save the boats. Sol has returned for twelve winters. Keep returning motifs consistent with map artwork. Use the ring, orange, gears, bell or recording as evidence. Let the player infer the connection.
- Witness answers must make sense before and after either decision. The engine appends the crew's choice automatically. ECHO computes direction and distance. Do not duplicate those lines or expose the secret solution in a first encounter.
- Keep mobile paragraphs brief. Use punctuation that sounds natural aloud. Preview every new line with local narration and check the button order after scrolling. Avoid unexplained abbreviations and text that requires color vision.

## Endings and test matrix

endings.json is an ordered array of three objects. Preserve the keys choice (unique action ≤40), title (≤60), body (≤1000). Index 0 brings Inez home, 1 restores Luma and 2 grows a bridge. No extra keys. Three different memories unlock the first two. The hidden third requires first choices at garden and gate plus bell OR archives.

Test in fresh rooms. Verify two memories keep the lock closed. Verify three unrelated sites offer two endings. Verify both secret routes independently. Silence the bell, then send the archived voice to check recovery. Take the fruit or split the gears to close the secret path. Confirm both browsers see the same ending and no decision reverses a previous one.

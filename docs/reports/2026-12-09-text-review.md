# Player-facing text review (local AI)

**Suggestions for Indie to accept or ignore; local AI can be wrong; nothing has been changed.**

Date: 2026-12-09. Reviewer: qwen2.5:14b (temperature 0); second opinion from mistral-small3.2:24b on factual and answer flags, keeping only those both models flagged. Factual items are marked 'check', not corrected. Reading, unsuitable and Canon flags come from the first model alone, so treat them as lighter evidence.

## Counts

- Items reviewed: 478 in 32 batches (facts, bonus facts, photo tips, descriptions, location notes, quest clues, mini game text, non-native notes, and 42 Ranger Quiz questions rebuilt from the game logic)
- First-pass flags: 9
- Factual/answer flags dropped because the second model disagreed: 0
- Flags kept: 9
  - canon: 8
  - reading: 1

Note: the quiz is generated at run time (a fact, three animal names), so quiz items are the fact plus its marked answer; no separate question text exists in the data.

## Kept flags

| Id | Text | Category | Reason | Models |
|---|---|---|---|---|
| animal:butterfly:tip | Catch the Butterfly when it lands on a flower to rest. | canon | Suggests catching a butterfly. | qwen2.5:14b |
| animal:cane-toad:tip | The Cane Toad is easiest to photograph when it stops to rest. | canon | Implies photographing the toad in a manner that could stress or harm it. | qwen2.5:14b |
| animal:forest-wallaby:tip | Shoot the Forest Wallaby when it stops to rest or munch on plants. | canon | Implies observing a wallaby in a way that might disturb it. | qwen2.5:14b |
| animal:grey-squirrel:tip | Try shooting when the Grey Squirrel pauses while foraging on the ground. | canon | Suggests observing behavior that may disturb the squirrel. | qwen2.5:14b |
| animal:lost-puppy:tip | Capture the Lost Puppy when it sits and looks your way. | canon | Suggests capturing or taking an animal. | qwen2.5:14b |
| quest:step1 | Talk to the owner at Park Entrance. | canon | Suggests talking to an owner, which could imply interaction beyond observation. | qwen2.5:14b |
| quest:step2 | Find pawprints in Open Meadow. | canon | Involves finding pawprints, which may suggest disturbing the environment. | qwen2.5:14b |
| quest:step3 | Find the chew toy on Forest Trail. | canon | Involves finding a chew toy, which implies handling objects left by animals. | qwen2.5:14b |
| animal:giraffe:funFact | A giraffe's tongue is dark and about forty-five centimetres long, perfect for pulling leaves off thorny branches. | reading | Sentence structure and vocabulary are complex for age group. | qwen2.5:14b |

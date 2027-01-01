# Fix what the pre-flight found

Before your change goes to the checks, another engineer attacked it: they broke each acceptance line to see whether its proof fails, and used each path the plan names through the running software. This is what they found:

$INPUTS.found

Each one is a finding the checks would have returned, and each one the checks return costs a round. Fix them now, in this change.

A finding names one place, but it is usually one instance of a kind: a proof that passes with its line broken, an entry point that skips a guard, an outcome that was never handled. For each finding, find every place in your change, and every path the plan's `owners` name, where the same kind of fault can occur, and fix them together. A check that finds the same kind again where you did not look costs another round.

Where a proof did not fail when its line broke, make it one that does, or name a different proof that does and say why. Do not weaken what a test asserts to make it pass. Where a path misbehaved, fix the code, then prove the path as the plan's `proves` says.

If you think a finding is wrong, do not change the code for it: say which one, and show what you ran that shows it holds.

Run the proofs you changed and the ones that read what you changed, not the whole suite. Then commit and push to the same change, as the build policy says, and update the change's description so its `## Proof` section names the proof that now holds for each line.

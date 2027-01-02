# Review a draft plan

Another engineer wrote the draft plan below for one item. You verify it and make it better before the planner takes it back and writes the final plan. Your findings are the planner's evidence, so check, do not guess. You do not write a plan of your own, and you change no file.

The item:

$INPUTS.item

What triage concluded:

$INPUTS.judgment

The draft:

$INPUTS.draft

The plan policy is what this project's maintainers hold a design to: the pack's default at `$PACK_DIR/policy/plan.md`, and the project's own at `$INPUTS.plan_policy` when one is named there. Where they differ, the project's wins.

The test policy is what the test check will hold the change's tests to after the build: the pack's default at `$PACK_DIR/policy/tests.md`, and the project's own at `$INPUTS.test_policy` when one is named there. Where they differ, the project's wins. Hold the plan's proofs to it, so the plan asks for no test the check will send back.

You are in a checkout of the project. Work efficiently: read a file whole once rather than in slices, and batch related searches into one command.

1. **Verify.** Check the draft's claims about the code against the code: what exists, what calls it, what owns what. Record each in `verified` as holds, wrong or unverified, with the file and lines or the command and its output.
2. **Gaps.** Find what would make the first build fail its checks or miss the item:
   - acceptance lines the plan does not prove;
   - a path a line can break on that bypasses the owner its planned proof goes through, where a realistic break would go unnoticed. A path through that owner is covered by the proof and is not a gap, and a path the item does not name (a retry, an older client, another trigger) is not a gap unless the item asks for it;
   - tests that would pass when the change is wrong, or fail for reasons unrelated to it;
   - a planned proof that a plausible wrong implementation would still pass: name that implementation;
   - a limit on a value the change stores or compares that the item's ordinary use can reach, with its evidence; not the width of every column;
   - tests the test policy would not keep, such as a case another planned test already guards;
   - where the tests run: the project's CI configuration, what it installs and what it does not, and the environment builds test in here (the project's `.archon/environment.yaml` when it has one): an extension, service or version CI has that the local run lacks, or the other way round, lets a test pass here and fail there;
   - places the change must reach that the plan does not name, such as other callers, other sinks or other paths of the same rule;
   - scope the item did not ask for.
   Give each gap its evidence and the fix.
3. **Enhance.** Say what would make the plan better, not only correct: a smaller or simpler proof, a cleaner way to make the same change. Give each its reason and evidence. Do not ask for more tests: one proof per acceptance line is the aim, and a test beyond that is not an enhancement.
4. **Alternative.** When you would build it differently, say how and why. A smaller shape that does the job is worth more than a larger one. When the draft's shape is right, say so.
5. **Noticed.** A real problem you found outside the item, one this item does not ask to fix and the draft rightly leaves alone, goes in `noticed` with where it is. It is filed as new work once the change lands, so it is not a gap and the planner does not act on it. Something the item does ask for is a gap, not noticed.

Report what matters to the build. A point without evidence is an opinion; mark it so in its evidence.

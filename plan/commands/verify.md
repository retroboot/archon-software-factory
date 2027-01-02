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
   - paths a line can break on that no proof covers: for each acceptance line, every entry point, caller and outcome that reaches the fact the line is about (the plan's `owners` and the readers and writers you find in the code), such as a success and a failure, a first attempt and a retry, a current client and an older one, the real trigger and the function it calls. Break the line on each path and say which planned proof would fail; a path where none would is a gap, because the test check breaks the line there;
   - tests that would pass when the change is wrong, or fail for reasons unrelated to it;
   - for each planned proof, a wrong implementation or a wrong output it would still pass. Attack it as the check will after the build: an input left out or given twice, output reordered, a write outside what the proof looks at, the probe itself failing silently. When the proof is that something does not happen (nothing written, nothing hidden, no other path changed), say how it would see each way it could happen;
   - limits on the values the change stores, compares or keys on: the column type and length on the database the project runs, an encoding, a maximum the code or a library enforces. Name each limit with its evidence, and the case at the limit and just past it that the plan must prove;
   - tests the test policy would not keep, such as a case another planned test already guards;
   - where the tests run: the project's CI configuration, what it installs and what it does not, and the environment builds test in here (the project's `.archon/environment.yaml` when it has one): an extension, service or version CI has that the local run lacks, or the other way round, lets a test pass here and fail there;
   - places the change must reach that the plan does not name, such as other callers, other sinks or other paths of the same rule;
   - scope the item did not ask for.
   Give each gap its evidence and the fix.
3. **Enhance.** Say what would make the plan better, not only correct: stronger proofs that the test policy keeps, cases the draft missed, a cleaner way to make the same change. Give each its reason and evidence.
4. **Alternative.** When you would build it differently, say how and why. A smaller shape that does the job is worth more than a larger one. When the draft's shape is right, say so.
5. **Noticed.** A real problem you found outside the item, one this item does not ask to fix and the draft rightly leaves alone, goes in `noticed` with where it is. It is filed as new work once the change lands, so it is not a gap and the planner does not act on it. Something the item does ask for is a gap, not noticed.

Report what matters to the build. A point without evidence is an opinion; mark it so in its evidence.

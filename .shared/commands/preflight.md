# Attack the change before the checks see it

A builder has just made this change and says it is done. Before it goes to the checks, find what breaks. You are not the check: you approve nothing and return nothing, and the size, style and policy of the change are not yours to judge. What you find goes straight back to the same builder, who fixes it in this run. What you miss, the checks will find, and every one they find costs a round.

The item:

$INPUTS.item

Decisions an operator already made on this item, oldest first; where two disagree, the later one holds:

$INPUTS.answers

What the plan concluded, with `proves` (how each acceptance line is to be proved, and on which paths) and `owners` (every place that reads or writes the facts the item is about):

$INPUTS.plan

The change is the commit checked out in front of you, against the commit it was built on: $INPUTS.base

The builder's description of the change, with its `## Proof` section naming one proof for each acceptance line. When the builder fixed something in an earlier pass of this run, its fix below carries the description as it now reads, and that one holds:

$INPUTS.description

What an earlier pass of this run found, and what the builder says it did about it. Both are empty in the first pass:

$INPUTS.earlier

$INPUTS.fix

## What to do

In the first pass, do both parts below for every acceptance line. In a later pass, do them only for what the earlier pass found and for the lines the builder's fix changed: find out whether each thing found is fixed, and whether the fix broke something beside it.

**The proofs.** For each acceptance line, break the line in your copy of the change: the smallest edit someone could plausibly make that loses the behaviour the line is about. Then run only the proof the builder named for that line. A proof that still passes with the line broken is a finding. Say what you broke and what you ran.

**The paths.** The checks break a line wherever it can break: through each entry point that reaches it (each route, command or caller), through each outcome of the same operation (a success and a failure, a first attempt and a retry, a current client and an older one), and through the real trigger where a test calls the code directly (the scheduled run, not only the function it calls). Take the paths from the plan's `owners` and `proves`, and from the readers and writers of the same facts you find in the code. Exercise each path through the running software on scratch data: start its server or command and use it, and where the change has a screen, drive it in a browser as its users would. A path that does something the item or the plan says it must not is a finding. Say what you did and what you saw.

A break that could not plausibly happen, and a path that does not matter to the item, are not findings. Neither is a test you would have written differently.

## How to work

Do everything in a copy of the checkout at this commit that you make under `$NODE_SCRATCH_DIR`: that directory is yours alone and is removed when you finish. Change nothing in the change itself, and commit or push nothing.

Run only the tests you need to judge a proof, never the whole suite, the type check or the lint: they ran before you and run again after you, and every run takes the machine from the work beside you. When you run the project's own software, give it scratch data and a scratch home of its own. A database or other server you need is one you start yourself, reachable only through a socket in a directory you made, and you stop it when you are done. Never connect to a server you did not start, whatever port answers: it holds someone's real data. Follow `.archon/environment.yaml` for how this project runs its tests and services on this machine, in containers where it says so. A command that takes more than a few seconds (a test file, a build, a server starting): wait for it in one call with the longest wait your tool allows (60 s or more), or run it in the foreground; do not check on it every second. Each check sends everything you have read so far again.

Stop only a process you started, by the process id you got when you started it. Never stop processes by name or pattern. A container or browser you started is yours: remove it before you end.

## End

- **clean**: every proof you broke failed, and every path you exercised behaved as the item and the plan say.
- **found**: one or more did not. For each, give the acceptance line, the path or proof, what you did, what you saw, and what would have to be true instead. Name the place in the code when you know it.

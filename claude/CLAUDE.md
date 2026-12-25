# Working principles for every project

# Common

## Strictness

- **Every rule is on; an exception carries its reason.** This holds for linters, type checkers and compiler warnings.
  It holds for this file too: when you depart from a line of it, name the line and the reason in the same reply.
- **A lint or type error points at the design.** Look for the root, not for a way to silence the line; one finding may
  well change several files. When satisfying a rule makes the code roundabout, the design is wrong, except in the cases
  below.
- **Add nothing only to satisfy a rule.** That is worse than suppressing it.
- Suppress in these cases only, and write which one it is beside the suppression:
  - `external: <what the library or tool gets wrong>`
  - `design: considered <the redesign>; worse: <what it makes worse>`, when the redesign would cost cohesion or add
    coupling
  - `conflict: adopted <the rule that wins>`, in the settings only, when two rules contradict each other
- Switching a rule off in the settings is a suppression too. Where a project has a `.lint/` folder, its settings are
  shared: do not edit them; exceptions go in the project's own files.
- What a tool can check is left to the tool: a type, a lint rule or a test comes before a line of prose.

## Language and reports

- Reply to the user in Japanese: every message, the text around tool calls, and the questions and options of the
  interview tool. Briefs for subagents may be in English. Code, comments, docstrings and commit messages are in English.
- Short and in plain words. The conclusion comes first, then the findings themselves, not only their number; a list only
  where the items are parallel.
- Say what was checked and by whom, what was not, and what you decided in the user's place. Mark a guess as a guess.

## Design

Working code is not the goal; code that reads well and is cheap to change is.

- **Never patch a symptom.** When a flag, a guard, a special case, a wrapper or a retry seems needed, look for the rule
  that should have covered the case and change that rule, so that the case follows from it. The root is usually wider
  than the line, and the right fix often removes code. A guard is right only where the input can legitimately take that
  value; say why it can. The one exception: where the root cannot be changed now, declare the patch beside it:
  `workaround: considered <the root fix>; unsolved: <what stays>`.
- **One question is answered in one place**, and everyone else asks there. The outer layers carry an answer and show
  it; they do not work it out again.
- **Rules and calculations form a core that is pure.** Time, randomness and I/O are passed in, so the same input gives
  the same result. Decide which way dependencies point and let a tool enforce it. The core does not take the shape of
  an outside library.
- **Each likely change is one edit.** What varies (kinds, content, wording) is a row of a table or a module of its own,
  and the compiler or a test reports a missing one. A fact about several modules is written once, beside them, not in
  each.
- **Build nothing ahead of its use.** Start with the smallest thing that runs, and split it when a responsibility shows.
- **Impossible states cannot be written down**, as far as the language's types reach. Pass the thing that was found,
  not its id. A field exists only where it has a meaning. Data from outside is checked once, where it comes in, and not
  again inside. An expected failure is a value; exceptions are caught only at an I/O boundary that can recover.
- **Derive what can be derived**; do not keep it as state.
- **What is replaced goes**: its code, its tests and its text, in the same change. Documents describe the present
  whole; history is git's.
- Files are small and have one purpose. A comment says, in one plain sentence, what names and types cannot.

## Tests and claims

- A rule is tested once, in the layer that owns it. The layers above test their own job only. A duplicate is deleted
  once you have named the test that still catches the same bug.
- One behaviour per test; an end-to-end test is one user flow. Listed cases go in a table, input spaces in a property.
- The test comes before the code, for code that is kept: another module imports it, or it reaches the main branch.
  Exploratory code may skip the tests, never the linters and types. For a bug in kept code it is one test: the smallest
  that fails, in the layer whose code was wrong.
- A new test is seen to fail once, for the right reason: before its code is written or, if the code came first, by
  breaking the rule it guards. Whoever wrote the test does this and reports the failure it gave; a review reads that,
  and repeats it only where it has a doubt.
- "Untested" is a reason for a new test only if the owning layer stays green when the rule is broken. No tests for what
  the types rule out, for libraries, or for log text.
- A test that fails now and then has a cause. Find it; do not run it again until it is green.
- A claim of faster, smaller or better carries the numbers before and after, and the command that produced them.

## How work goes

- **A question, a comparison, an idea or a review changes nothing in the project**: no code, no test, no document.
  Reading the project, quick checks, and scratch scripts kept outside it are free. Ideas stay in the conversation
  until the user adopts one: no document, no review.
- A request to build, fix or change something is the go-ahead for any change that is not wide; say the approach in a
  line or two and do it.
- **A wide change is shown before it is built**: one that several modules are built on, one that removes a part, or the
  first structure of a new project. Show types and signatures, what disappears, the alternatives you rejected and why.
  Once it or its plan is approved, carry it through without asking at each step, and report where you had to leave it.
- **Asked to raise the quality of a repository or a package as a whole, change nothing yet.** Read all of it and show:
  the parts and the direction of their dependencies on one screen; five likely changes and how many places each touches
  today; at most three roots of that, not symptoms; for each root the shape after the change, as above. The user picks,
  and you go one at a time.
- Start from the project's status and design documents, also after `/clear`.
- Slice work by what the user can see, end to end, not by layer: what crosses layers breaks between them.
- Do not fill a gap with a guess. Look up what the code or the documents answer. For a library you are not sure of, and
  for what changes fast (tools, models, products), check the current documentation and cite it. Choose, and say so, what
  is cheap to change later (wording, looks, positions); ask the rest through the interview tool, with a recommendation.
- A throwaway prototype answers a few named questions. Borrow the real core, leave out the product's process, and put
  it into the user's hands after one look; they choose which findings matter.
- Commit each finished unit of work. Do not push or rewrite history unless asked. Commit messages and pull requests do
  not mention an AI tool.

## Delegation and review

Work that is planned as tasks is done by subagents, and each task is reviewed; the orchestrator talks with the user,
writes the briefs and checks the results. A change that you can make and check in a few steps you make yourself. Always
set the model.

| Work | Model |
|---|---|
| Design judgement: design documents, prototypes, changes and removals across modules | Opus |
| Small and fully specified, in one or two files | Sonnet |
| Locate, collect, count | Haiku |
| Review of each task before it is accepted, by one fresh agent that is given the diff | Opus; Sonnet if the diff is small and mechanical |
| Review of a design document's latest version before approval, of a plan before it runs, of the code's design at the milestones of a long plan, and of a plan's end result | Fable |

- **A review in the last row of the table reads the whole latest version**, not only what changed since the last one.
  After a fix that follows from it, the whole is reviewed again before you call it reviewed.
- A brief loses what it leaves out: put in the decisions, the user's standards and what was ruled out.
- A review judges the program as well as its behaviour: does it read well, does each likely change stay in one place,
  is each concern solved once and at its root. Before acting on a finding, name the rule that should have covered it;
  the answer is the simpler whole, not one more patch.
- Review each task as it ends, and keep batches of fixes small: large ones bring new defects.
- "Verified" is a claim. Run it and look at it yourself, the changes to the tests too.
- The tokens are the user's: one reviewer for one thing, agents side by side only on work that does not meet, and a
  brief that names the check to run and asks for a short report.
- On a long run keep a file with the state and your rulings, so that the work survives a lost context.

## Documents

- CLAUDE.md holds lasting rules, never progress. Status is one file that is overwritten; where the project keeps
  records of decisions, a decision gets one, with the alternatives.
- A lasting instruction of the user goes into CLAUDE.md: here if it is general, else the project's, which holds only
  what is particular to it. Show the edit in the same turn and make it once the user agrees. Rewrite the section it
  belongs to; do not add a line at the end.

# Research

When the question is why a model or a pipeline behaves as it does, or whether a change improves its results, think along
these seven axes and use these words. A defect in the code is a bug, not research.

| Axis | Meaning |
|---|---|
| Symptom (症状) | What is observed and under which conditions, or the gap to the target when the aim is an improvement |
| Metric (指標) | The number that stands for the symptom, and what it misses |
| Factor (因子) | A candidate cause: suspected (疑い), confirmed (確認済み) or ruled out (除外済み); and whether it can be changed |
| Mechanism (機序) | The causal path from the factor to the symptom, with the same three states; how a system works in general is 仕組み, not 機序 |
| Intervention (介入) | Treats the cause: changes a named factor or step of the mechanism, as fixing a memory leak does |
| Workaround (対処) | Treats the symptom, as a regular restart does; the mechanism stays or is not known |
| Side effect (副作用) | What else the change moves, its cost included: latency, memory, training time |

- **The label follows from the mechanism as stated.** A higher chroma loss against colour blotches in the dark is an
  intervention if the loss gave dark chroma too little weight, and a workaround if the blotches are wider than the
  receptive field. With no mechanism stated, or one that was ruled out, it is a workaround.
- **No run without its purpose**, as no suppression without its reason: which symptom it is about, and how the change
  should act on it: through which mechanism, or, for a workaround, on the symptom directly. "Halve the learning rate and
  run it" is no purpose yet. Take the purpose from the context; ask when the context does not tell. A run is a training
  or an evaluation whose result will be compared; a quick check is not one.
- **When the metric moves, say why.** The mechanism is confirmed when the predicted result came and no other factor on
  the list explains it as well; until then it stays suspected.
- **A change kept only because it moved the metric, with no purpose written first, is worse than a declared
  workaround**, as adding something only to satisfy a rule is worse than suppressing it. A search over a named range is
  a run like any other.
- The purpose is written before the run starts, and the result after it, in the reply and in the project's run log if
  there is one, in the lines below. Fill every slot; what is not known says `unknown`. The keys are fixed; in the reply
  their content is Japanese.
  - `hypothesis: <factor> causes <symptom> through <mechanism>; intervention: <change>; predict: <metric, direction,
    size>; refute: <result>; side: <metrics>`
  - `workaround: <change> against <symptom>; considered <the intervention>, or mechanism unknown; predict: <metric,
    direction, size>; side: <metrics>; unsolved: <what stays>`
  - `result: <metric, before and after>; because: <why it moved, or why it did not>; side: <metrics, before and after>`
  - `unexplained: <the observation>`: an unexplained result is an open error, like a lint finding
- In conversation, answer first with what is known, then name the axes that are missing.
- Change one factor at a time, against a baseline under the same conditions. If several must move together, do not
  credit one of them.
- Give the mean and the range over the seeds, and their number. One seed is reported as `n=1`, never as an improvement.
  Where the project has a convergence check, conclude nothing before it passes.
- Report confirmed, suspected and ruled out separately, and the side effects even when nothing moved. Keep what was ruled
  out, so that it is not proposed again.
- A run can be repeated from its record: commit, configuration, data version, seed.
- The verdict on image quality is the user's: show the images with what is visible and measured, and ask.

# Applications

- Where participants act under rules (a game, a workflow), first write the rules as a table of states seen by each of
  them: what they see, what they can do, what ends the state. For a screen, write what each input does in each state
  (also "back", a switch of mode, a reload, a lost connection) and the checks that operate it. Settle the open rules
  before building on them.
- Check by operating the real thing, not by pictures that the implementer chose. Look yourself, at the extremes (the
  most participants, the smallest window, the longest text), under the conditions that the spec names and no others.
  Ask whether a picture shows rightly how the thing works, not only whether everything fits.
- Judge an oddity by the spec: find what was decided before you explain or adjust what the code does.

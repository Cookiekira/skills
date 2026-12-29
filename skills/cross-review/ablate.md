# Ablate

Cut the branch diff to the smallest correct diff with an **ablation study**. For each piece the diff adds, ask: _if I delete this, what concretely breaks?_ Keep only the pieces that are **proven needed**.

Use the ticket's goal, stated in one sentence, as the **yardstick**. Every line that remains must be explained by it.

## Rules

- **Behaviour stays the same.** Every distinct observable outcome survives, such as a status, stored row, webhook result, or rendered state. UI text the diff adds is a piece to ablate like any other, not an outcome to preserve. Record unrelated bugs and wider refactors as out-of-scope findings and leave them alone.
- **Scope is the diff.** Touch only code the branch introduced or modified, plus any code that must change to remove it. [Tests](#tests) widens this for tests.
- **Validation proves a cut.** Cut in small batches and validate after each one. If a cut breaks a check, revert it: that piece is now proven needed. If no check covers a piece, trace the caller or state that reaches it, or keep the piece.

## Inventory

List each unit the diff adds and try its ablation.

| Piece | Ablation | Keep if |
| --- | --- | --- |
| Function or helper | Inline it at the call site | 2+ callers, or its name explains a non-obvious step |
| Wrapper or layer | Call the underlying thing directly | It hides a real decision or a boundary likely to change |
| Parameter, option, or config | Hardcode the one value in use | A caller passes a different value now |
| Type, interface, or generic | Use the inferred, derived, or existing type | It is exported, or inference gives a worse type |
| Branch, guard, or catch | Delete it and validate | It guards untrusted input, an external integration, or a reachable state that types, callers, a database constraint, or the owning module do not rule out |
| File or module | Merge it into its one consumer | It has several consumers or its own responsibility |
| Dependency | Use a few lines or an existing dependency | It handles hard edge cases you would get wrong |
| Duplicate logic | Reuse the repo's existing util (search first) | No equivalent exists |
| Comment | Delete it | It explains _why_: a constraint, workaround, or surprising choice |
| UI text | Delete it, or fix the label, default, or layout it explains | Without it, a user would do the wrong thing or get stuck |
| Test | Apply [Tests](#tests) | It protects an outcome no surviving test asserts |
| Line unrelated to the goal | Revert it | Never: revert every drive-by edit |

## Keep vs cut

Cut a piece that is:

- **Speculative**: built for a need no caller has, such as extra options, hooks, or generics.
- **Redundant**: it repeats what the language, framework, types, or an existing util provides.
- **Defensive against the impossible**: a check on a value that types or callers guarantee, a fallback that never runs, a catch that swallows an error.
- **Shallow**: one caller or one value, hiding no decision, such as a pass-through wrapper or a factory that builds one thing.
- **Noise**: commented-out code, comments that narrate, unused imports and exports, formatting churn.

Keep, or add, a piece that gives:

- **Robustness**: it handles a real edge case, such as empty input, concurrency, cleanup, or an error carried with context.
- **Universality**: it solves the general case. Replace a name, path, or value hardcoded from the ticket with the general rule.
- **Right-sized abstraction**: extract on the third repetition, and only when the abstraction removes more code than it adds.

Merge an abstraction that is too small, and split a function that does unrelated things. Aim for the fewest concepts a reader must hold, not the fewest lines.

## Smells

- A fix at the call site that patches the symptom instead of the cause.
- A special case, such as `if (name === "foo")`, where a general rule covers it.
- Two code paths that differ only slightly. Unify them.
- State, flags, or caches that can be derived from existing data.
- An option bag where most values never vary.
- A type copied by hand that `typeof`, `ReturnType`, or a schema can derive.

## Tests

Judge each test by the outcome it protects at a real seam: an RPC or route, a database transaction, a browser journey. This pass covers every test file the diff touches and every test of a module the diff changes, not only the tests it adds.

Cut a test that is:

- **Tautological**: it passes whatever the code does, such as asserting a mock's return value, a constant, or the shape its own setup built.
- **Implementation-bound**: it asserts call order, mock wiring, private helpers, or a snapshot of template text or layout, so a refactor that keeps behaviour breaks it.
- **Overlapping**: another test drives the same path and asserts the same outcome.
- **Over-tested**: it adds a case from an equivalence class another case already covers, or it tests code with no decision in it, such as a pass-through, a schema literal, or the framework's own behaviour.

Replace several scattered tests of one user flow with one end-to-end journey through the real seam that asserts every outcome they asserted. Keep regression tests for a named bug, boundary cases, and deterministic concurrency or race tests.

Before you cut or merge a test, find the surviving assertion that covers each outcome it asserts. Match on the asserted outcome, not on the test name. Restore any test whose outcome no surviving assertion covers.

**Ratio.** Count the test and production lines the diff adds. When test lines exceed production lines, run this pass again over the excess: each remaining test must name the outcome, boundary, or race only it protects. A small bug fix may exceed the ratio with its regression test.

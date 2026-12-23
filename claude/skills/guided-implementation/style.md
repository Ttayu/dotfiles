# Style notes for showing and reviewing code

The repository's own conventions win over these notes. When the majority style is clearly worse design, show both options and recommend one with the reason.

## All languages

- **Count the repo's majority style** instead of citing general best practice (e.g. how many headers name members `m_x` vs `x_`).
- **No rewrites without a reason.** When copying model code, keep its names, loop shapes and order; change only what has a functional reason. The diff against the model stays small, which also helps when the original is replaced later.
- **Readable top to bottom**: plain procedural flow; no one-letter names outside short loop indices; no dense one-liners; no thin helper layers or wrapper structs that exist only to look tidy.
- **Names say the role** (`memberPointer`, not `member`), in the repo's casing.
- **Comments say why**, in the repo's doc-comment format. No spec or ticket IDs. Complexity and design rationale go in the conversation, not the code; keep in code only constraints the code cannot show (an external API quirk, a file-format or hardware requirement).
- **Judge designs** by cohesion (one job per function or type) and coupling (what it depends on, whether a test can replace it), compared with the previous version or the model code.
- **Formatting** follows the surrounding files; if the repo has a formatter config, run that formatter in check mode.

For languages without a section below, use the section above plus the project's own formatter and linter in check mode.

## C and C++

- **Syntax check**: the project's own compile flags with `-fsyntax-only` (from `compile_commands.json` or the build's verbose output), or the real build target. Never guess flags.
- **Doc comments**: Doxygen `@brief` plus a short description, if the repo uses Doxygen.
- **Signatures** follow the neighbours (`const T& x` vs `T const &x`, `override`, `noexcept`).
- **Fixed-size buffers** (`char label[128]`) need a stated reason; otherwise `std::string`, or `std::array` sized by a named constant.
- **Ownership** shows in types (`std::unique_ptr` for owners, references for borrowers), and the stage's design reasoning says who owns memory and threads.

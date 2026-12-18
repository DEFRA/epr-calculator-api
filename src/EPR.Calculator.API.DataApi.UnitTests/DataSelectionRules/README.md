# Data selection rules: behaviour tests

These tests describe, in business terms, how the calculator decides which registration and packaging
files go into a run, and so whether each producer is included in the calculation, ignored, or
reported with an error. The scenarios live in two spreadsheets that can be reviewed and extended in
Excel without touching code. Each scenario appears as its own test in Test Explorer.

The rules are split into two suites, one for each question the calculator asks in turn:

1. **Which files count?** [`TestData/file-selection-scenarios.csv`](../TestData/file-selection-scenarios.csv)
   (rules 1 and 2). From everything a producer submitted, pick the one registration file and the one
   file for each half of the packaging year that count. This depends on each file's status, when it was
   created, whether it's a resubmission, the cut-off date and late submissions, and nothing else.
2. **What goes into the calculation?** [`TestData/calculator-requirements-scenarios.csv`](../TestData/calculator-requirements-scenarios.csv)
   (rules 3 to 8). Given the files that count, decide what happens to each producer. This depends on
   organisation size, a complete H1 and H2 year, packaging type, obligation and a matching registration.

Each suite only varies its own inputs, so one scenario tests one rule. For example, "a Rejected
resubmission is ignored" is shown once, as which file counts, rather than once for each thing that
could then happen to the producer. The second suite then shows what happens to a producer with no
registration that counts, whatever the reason. Each sheet only has the columns its suite needs, so the
two can't drift together again. A column the suite doesn't know, or a Status in the second sheet (other
than Cancelled), fails the run.

Both suites run the real production code: only the incoming registration and packaging data is made up.
The production code is split the same way, into two stages that `ProducerDataService` runs in turn:
`FileSelectionStage` (which files count) and `CalculationInputBuilder` (what goes into the calculation).
Each suite runs its own stage. Because the second suite skips file selection, its sheet may only have
one registration file per producer and submitter, and one packaging file per half.

A third, small sheet, [`TestData/end-to-end-scenarios.csv`](../TestData/end-to-end-scenarios.csv), has a
handful of **end-to-end** scenarios that use both together: from what was submitted, resubmissions and all,
to what goes into the calculation. They don't test any rule of their own. They show the two halves work
together: for example, that the files that count are the ones charged, and that a producer with no
registration that counts gets an error. Keep this sheet small: a new rule belongs in one of the other two.

## Suite 1: which files count

### 1. Which registration file counts

A producer can submit several registration files for a year (an original, then resubmissions),
directly or through a compliance scheme. For each producer, submitter and year, the **latest usable
file** counts. If the latest isn't usable, the next latest usable one counts instead. If none is
usable, no registration counts.

- An original can be Pending, Granted, Refused, Queried or Cancelled. A resubmission can be Pending,
  Accepted or Rejected.
- Granted, Accepted and Cancelled files are usable.
- Refused, Queried and Rejected files are never usable.
- A Pending original is only usable if it's a late submission (created after 31 December of the run year)
  and the free-rider switch is on. The switch is off by default, so a Pending original isn't usable.
- A Pending resubmission is never usable.
- A resubmission created after the run's cut-off date isn't usable. Originals aren't affected by the cut-off.
- The file's organisation size makes no difference to which file counts (see rule 3).
- Each submitter's files are separate: files from different submitters don't compete.

### 2. Which packaging file counts

Packaging data is for the year before the run year, in two halves (H1 and H2). For each producer,
submitter and half, the **latest usable file** counts, using the same rules as registrations,
including the cut-off date. A packaging file can be Uploaded, Pending, Accepted or Rejected: Accepted
files are usable, Uploaded and Rejected files never are, and Pending follows the registration rules.

- The file that counts replaces earlier files for that half *entirely*, not line by line.
- For 2024 data, H1 was submitted for one of P1, P2 or P3; P4 is H2.
- A small organisation submits a single whole-year file (P0) instead of H1 and H2. It covers both halves,
  so it competes with both H1 and H2 files. A later P0 replaces earlier H1 and H2 files. A later H1 or H2
  file replaces an earlier P0 entirely, so if the P0 had replaced the other half's file, that half is left
  with no file.
- The file's organisation size makes no difference to which file counts (see rule 3).

## Suite 2: what goes into the calculation

### 3. Large organisations only

- A producer whose registration says it's small is left out.
- Only large-organisation packaging lines are used. Small-organisation lines don't count towards a complete
  year (rule 4), so a half whose file is small leaves the year incomplete. A small H1 or H2 file isn't
  expected (a small organisation should submit P0 instead), but is handled the same way.

### 4. Complete packaging year

Packaging is only used when the producer has submitted large-organisation packaging for **both H1
and H2** through the same submitter. A whole-year (P0) file counts as neither. Otherwise none of that
submitter's packaging for the producer is used, either for the calculation or for error checks.

This is checked for the producer as a whole, counting its subsidiaries' lines too. Separately, each
obligated subsidiary must have submitted both halves itself, or it gets Missing POM Data.

### 5. Chargeable packaging

Only household (HH), public bin (PB) and CW packaging in any material, and household drinks
containers (HDC) in glass (GL), are used. Other packaging is ignored entirely: it isn't charged and
can't cause an error. It does still count towards a complete year. (The HDC glass case isn't covered
here, as these scenarios don't vary the packaging material.)

### 6. Obligation

Each producer's leaver code and joiner date decide whether it's obligated, and for how many days.
That's tested in full separately, against `myc-obligation-determination-test-cases.csv`. These
scenarios only show how the outcome flows through to the calculation, with one example of each.

- Obligated: included in the calculation.
- Not obligated, or the leaver codes conflict: excluded with an error. A producer whose registration
  was cancelled isn't obligated.
- Obligated, but with a caveat (for example, no longer trading): included, with a warning.

### 7. Errors and warnings

- An **error** keeps the producer (or subsidiary) out of the calculation. None of its packaging is charged.
- A **warning** is reported, but the producer is still charged for its packaging.
- An error is always shown on the error report if the producer submitted packaging this year. If it
  didn't, the error is only shown when the producer was invoiced earlier in the financial year.
- **Missing Registration Data**: a producer submitted a complete year of chargeable packaging, but has
  no registration that counts under the same submitter.
- **Missing POM Data**: an obligated subsidiary submitted some packaging, but not both halves of the year.

### 8. Results

- A producer and each of its subsidiaries are separate results, each with its own packaging.

Weights, materials and recyclability (RAG) ratings aren't covered: once the right files are chosen,
how their lines are totalled is out of scope here.

## Reading the spreadsheets

Each scenario starts with a row containing its name, plus any settings it needs. **Notes** explains
anything unusual. Where one rule is tested with several variations (for example, each file status),
each variation is its own scenario with the same number and the variation in brackets. Scenario
numbers start with the number of the rule they test, and run on from one sheet to the other, so each
number is unique.

The rows under the scenario name are:

- **Registration**: one registration file row.
- **Packaging**: one line of a packaging file. A Period of H1 or H2 means that half of the year before the run,
  and P0 a whole-year file for that year. Any other Period (for example `2024-P3`) is used as written.
  Lines with the same **File** are in the same file.
- **Expect**: what should happen, described below for each sheet.

Blank cells use these defaults:

- a 2026 run, so packaging is for 2025-H1 and 2025-H2
- submitted directly by the producer
- large organisations
- a packaging file named `pom-<Period>` (for example `pom-H1`), with `-resubmission` on the end for a
  resubmission. Lines for the same producer, submitter and period share a file, so a parent's and its
  subsidiaries' lines are in the same file, as in real submissions

### file-selection-scenarios.csv

Settings: **Run year**, **Cut-off**, **Late after month** (late submissions are those created after
the end of this month of the run year; default 12, i.e. December) and **Free riders** (`On` or `Off`;
default `Off`, so late Pending originals don't count).

Registration and Packaging rows say what was submitted: **Resubmission** (`Yes` or blank), **Status**,
**Created** and **Size**. Blank cells mean an original, approved (Granted for an original registration,
Accepted for a registration resubmission or any packaging file), created 15 January 2026.

An **Expect** row names a producer and submitter, and the files that count for them:
**Registration file**, **H1 file** and **H2 file**. A whole-year (P0) file that counts is the file
for both halves. Write `(none)` when no file counts. Blank means don't check.

### calculator-requirements-scenarios.csv

Every file in this sheet is one that counts, so it has no columns for dates or resubmissions. The only
**Status** allowed is `Cancelled`, on a Registration row.

Registration rows can also have a **Name** (default "Producer 101"), **Leaver code** and
**Joiner date**. Packaging rows can have a **Type**, the packaging type (rule 5, default household (HH)).

An **Expect** row says what should happen to a producer (or subsidiary):

- **Result** is `Included`, `Error` or `Not in results`.
- **Error or warning** is the complete list of errors or warnings, separated by `;`. Blank means none are expected.
- **Registration file used** is the registration file the result comes from, where a producer has more than one.
- **Packaging files used** lists the packaging files that go into the calculation for this producer (or
  subsidiary), whatever their packaging type, separated by `;`, or `(none)`. These are the files of its own lines
  that make a complete year (rules 3 and 4). For example, a producer with H1 and H2 files is `pom-H1; pom-H2` even
  if H2 has nothing chargeable, and a producer with only H1 is `(none)`.
- **Charged from** lists the packaging files with lines that are charged (rule 5), or `(none)`. It's only needed
  where packaging type matters, as it's otherwise the same as Packaging files used.
- Packaging files used and Charged from are only for an `Included` result. A producer with an error has no packaging
  in the calculation, so for any other result the sheet doesn't allow them.
- **Error shown** is `Always` or `If invoiced` (that is, only if the producer was invoiced earlier in the year).
- **Name** is the producer name shown, and **Times** is how often the producer appears (normally once).

Write `(blank)` for a name that's deliberately empty.

To show which files are charged from, the test sets each packaging line's material to its file name (just as
it sets each registration's trading name to its file name).

### end-to-end-scenarios.csv

Any column from either sheet can be used: the settings and submission columns of
file-selection-scenarios.csv, and the Registration, Packaging and Expect columns of
calculator-requirements-scenarios.csv. Expect rows are the same as in calculator-requirements-scenarios.csv.
Scenarios are numbered E.1, E.2 and so on.

## Checks that apply to every scenario

- Every producer that ends up with a file that counts (suite 1), or in the results (suite 2), must have
  an Expect row, so a scenario fails if the run produces anything unexpected.
- Scenarios whose Notes say "TO CONFIRM WITH THE BUSINESS" record what the code does today. That
  behaviour still needs to be confirmed as intended.
- Scenarios whose Notes start "Intentional:" cover behaviour that may look surprising but has been
  confirmed as intended.
- Scenarios whose Notes start "Known gap" record what the code does today, where the business has
  already said it should change. The note names the ticket that will change it.

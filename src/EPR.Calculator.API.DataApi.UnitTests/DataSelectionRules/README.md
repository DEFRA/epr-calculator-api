# Data selection rules: behaviour tests

These tests describe, in business terms, how the calculator decides which registration and packaging
files go into a run - taking submission dates, statuses and obligation into account - and so whether
each producer is included in the calculation, ignored, or reported with an error. The scenarios live in a spreadsheet,
[`TestData/data-selection-scenarios.csv`](../TestData/data-selection-scenarios.csv), which can be
reviewed and extended in Excel without touching code.

Each scenario runs the real data selection code end to end: only the incoming registration and
packaging data is made up. Each scenario appears as its own test in Test Explorer.

## The rules

Scenario numbers start with the number of the rule they test.

### 1. Which registration file counts

A producer can submit several registration files for a year (an original, then resubmissions),
directly or through a compliance scheme. For each producer, submitter and year, the **latest usable
file** counts. If the latest isn't usable, the next latest usable one counts instead.

- An original can be Pending, Granted, Refused, Queried or Cancelled. A resubmission can be Pending,
  Accepted or Rejected.
- Granted, Accepted and Cancelled files are usable.
- Refused, Queried and Rejected files are never usable.
- A Pending original is only usable if it's a late submission (created after 31 December of the run year)
  and the free-rider switch is on. The switch is off by default, so a Pending original isn't usable.
- A Pending resubmission is never usable.
- A resubmission created after the run's cut-off date isn't usable. Originals aren't affected by the cut-off.
- Only large organisations are included, based on the file that counts.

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
- A small H1 or H2 file isn't expected (a small organisation should submit P0 instead), but is handled
  the same way.
- Only large-organisation lines in the file that counts are used.

### 3. Complete packaging year

Packaging is only used when the producer has submitted large-organisation packaging for **both H1
and H2** through the same submitter. Small-organisation lines don't count, so a half whose file that
counts is small leaves the year incomplete. Otherwise none of that submitter's packaging for the producer is used,
either for the calculation or for error checks.

This is checked for the producer as a whole, counting its subsidiaries' lines too. Separately, each
obligated subsidiary must have submitted both halves itself, or it gets Missing POM Data.

### 4. Chargeable packaging

Only household (HH), public bin (PB) and CW packaging in any material, and household drinks
containers (HDC) in glass (GL), are used. Other packaging is ignored entirely: it isn't charged and
can't cause an error. It does still count towards a complete year. (The HDC glass case isn't covered
here, as these scenarios don't vary the packaging material.)

### 5. Obligation

Each producer's leaver code and joiner date decide whether it's obligated, and for how many days.
That's tested in full separately, against `myc-obligation-determination-test-cases.csv`. These
scenarios only show how the outcome flows through to the calculation, with one example of each.

- Obligated: included in the calculation.
- Not obligated, or the leaver codes conflict: excluded with an error.
- Obligated, but with a caveat (for example, no longer trading): included, with a warning.

### 6. Errors and warnings

- An **error** keeps the producer (or subsidiary) out of the calculation. None of its packaging is charged.
- A **warning** is reported, but the producer is still charged for its packaging.
- An error is always shown on the error report if the producer submitted packaging this year. If it
  didn't, the error is only shown when the producer was invoiced earlier in the financial year.
- **Missing Registration Data**: a producer submitted a complete year of chargeable packaging, but has
  no usable registration under the same submitter.
- **Missing POM Data**: an obligated subsidiary submitted some packaging, but not both halves of the year.

### 7. Results

- A producer and each of its subsidiaries are separate results, each with its own packaging.

Weights, materials and recyclability (RAG) ratings aren't covered: once the right files are chosen,
how their lines are totalled is out of scope here.

## Reading the spreadsheet

Each scenario starts with a row containing its name, plus a run year, cut-off date, "late after
month" and "free riders" (`On` or `Off`) if needed. **Notes** explains anything unusual. Where one rule is tested with several
variations (for example, each file status), each variation is its own scenario with the same number
and the variation in brackets.

The rows under the scenario name are:

- **Registration**: one registration file row. **Name** is the producer's name (default "Producer 101").
- **Packaging**: one line of a packaging file. A Period of H1 or H2 means that half of the year before the run,
  and P0 a whole-year file for that year.
  **Type** is the packaging type (rule 4). Lines with the same **File** are in the same file.
- **Expect**: what should happen to a producer (or subsidiary):
  - **Result** is `Included`, `Error` or `Not in results`.
  - **Error or warning** is the complete list of errors or warnings, separated by `;`. Blank means none are expected.
  - **Registration file used** is the registration file that should count. (**File** is only for
    Registration and Packaging rows, where it's the file's name.)
  - **Packaging files charged** lists the packaging files whose lines are charged, separated by `;`, or `(none)`.
    Each packaging line is labelled with its file name in the results, so this shows exactly which files were used.
  - **Error shown** is `Always` or `If invoiced` (that is, only if the producer was invoiced earlier in the year).
  - **Name** is the producer name shown, and **Times** is how often the producer appears (normally once).

Blank cells use these defaults:

- a 2026 run, so packaging is for 2025-H1 and 2025-H2
- late submissions are those created after December of the run year
- the free-rider switch is off, so late Pending originals don't count
- original files, created 15 January 2026
- approved files: Granted for an original registration, Accepted for a registration resubmission or any packaging file
- large organisations
- household (HH) packaging
- a packaging file named `pom-<Period>` (for example `pom-H1`), with `-resubmission` on the end for a
  resubmission. Lines for the same producer, submitter and period share a file, so a parent's and its
  subsidiaries' lines are in the same file, as in real submissions
- submitted directly by the producer

Write `(blank)` for a name that's deliberately empty.

To show which packaging files were used, the test sets each packaging line's material to its file
name (just as it sets each registration's trading name to its file name).

## Checks that apply to every scenario

- Every producer that ends up in the results must have an Expect row, so a scenario fails if the run
  produces anything unexpected.
- Scenarios whose Notes say "TO CONFIRM WITH THE BUSINESS" record what the code does today. That
  behaviour still needs to be confirmed as intended.
- Scenarios whose Notes start "Intentional:" cover behaviour that may look surprising but has been
  confirmed as intended.
- Scenarios whose Notes start "Known gap" record what the code does today, where the business has
  already said it should change. The note names the ticket that will change it.

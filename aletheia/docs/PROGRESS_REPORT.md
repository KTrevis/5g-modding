# Progress report for ByteMatch

Generate the Black and White objdiff reports locally from the ROM listings.
Git ignores both reports.

## What the report is

`progress/report.json` is the `Report` message of objdiff's
`objdiff-core/protos/report.proto` (encounter/objdiff), in protobuf JSON as
objdiff writes it:

- field names are the proto names (`total_code`, `matched_functions`);
- 64-bit integers (`total_code`, `matched_code`, `complete_code`, `size`,
  `virtual_address`) are JSON strings;
- fields at their default value are left out;
- `version` is 2 (objdiff REPORT_VERSION).

The figures come from `tools/linkstats.py`:

| measure | rule |
|---|---|
| `total_code`, `total_functions` | every non-veneer function of the region listings, sized by its instruction bytes (linkstats rule D) |
| `matched_code`, `matched_functions` | functions with an EXACT or EXACT* match record in `layout/matched/`, or in a unit whose bytes came out identical |
| `complete_code`, `complete_units` | units that linkstats counts as linked (rule L) |
| `total_units` | top-level `src/game` source files (linkstats rule U) |

There is one unit per `src/game` source file, named `<region>/<stem>`, with its
functions (`fuzzy_match_percent` 100 or 0, `metadata.virtual_address`). Code that
no unit covers is in the units `<region>/_no_unit_game` and
`<region>/_no_unit_sdk` (`auto_generated`, not counted in `total_units`). The
categories are `game` and `sdk`: a unit is `sdk` when most of its code bytes are
SDK functions. Each category is the sum of its units.

### Categories

Besides `game` and `sdk`, the report has one category per region group and
kind: `arm9`, `arm9_game`, `arm9_sdk`, `itcm` (and any other autoload block),
`overlays`, `overlays_game`, `overlays_sdk`, `twl`, `twl_game`, `twl_sdk`
(only those with units). Each unit lists all its categories in
`metadata.progress_categories`. Each category carries the code
measures of its units.

The file holds names, sizes, addresses and percentages. It holds no ROM bytes.

## Generate reports locally

From the Aletheia directory, run the command for the desired version.

    python tools/progress_report.py --version black
    python tools/progress_report.py --version white

The tool runs linkstats, writes `progress/report.json` for Black or
`progress/report_white.json` for White, and prints the headline figures.
Generate the Black report before running `tools/coveragemap.py` for per-file coverage.

- `--no-relink` uses the existing `build/linkstats/cache.json`.
- `--check` exits with status 1 if the local report is missing or outdated.
- `--out PATH` selects a different output file.

## Check the format by hand

objdiff-cli can parse a report:

    objdiff-cli report changes progress/report.json progress/report.json

A run that ends without an error and prints the measures means objdiff (and so
ByteMatch, which reads objdiff reports) accepts the file.

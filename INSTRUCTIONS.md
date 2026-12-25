# pdf-slim project handoff

## Objective

Maintain one reliable, configurable Bash command for reducing PDF file sizes
with Ghostscript. The default quality policy must prioritize preserving the
visible appearance of the source PDF. More aggressive, lossy compression must
be available only through explicit options.

The active project and primary command are named **pdf-slim**. The companion
`scan-clean.sh` command owns standalone raster-image cleanup. The former
`pdf_low` scripts have been retired and removed from the repository.

## Project location and access requirement

The project root is:

```text
/Users/stansult/dev/pdf-slim
```

Direct patch-based access to this directory was verified. The temporary
compatibility symlink at `/Users/stansult/dev/pdf_low` was resolved, checked, and
removed without affecting the project.

## Repository state

This is a standalone Git repository with a public GitHub remote:

```text
origin  https://github.com/stansult/pdf-slim.git
```

Repository page:

```text
https://github.com/stansult/pdf-slim
```

The current branch is `master`, tracking `origin/master`. The standalone
`scan-clean.sh` command was committed first; the `pdf-slim.sh` 1.2.0 integration,
raster-image-to-PDF path, tests, and documentation followed as a separate
logical phase. Policy-aware replacement history and retirement of the legacy
scripts were subsequently committed and pushed.

The implementation was developed through small logical commits. Do not rewrite
this history.

## Current files

```text
pdf-slim.sh                    Active functional consolidated script
scan-clean.sh                  Standalone raster-image scan cleanup command
README.md                      User documentation
docs/                         Focused user, safety, quality, and design docs
INSTRUCTIONS.md                This handoff
.gitignore                     Runtime/temp exclusions
tests/                         Automated suite and command doubles
```

The current `pdf-slim.sh` 1.6.4 implementation provides safe
traversal, dry-run planning, reliable
Ghostscript conversion, atomic output publication, strictly-smaller replacement,
metadata preservation, policy-aware versioned replacement history in the user
state directory, guarded image-backed scan cleanup, timestamped operational
output, successful-recovery warning handling, and bounded concurrent PDF page
cleanup. PDF cleanup automatically uses
the smaller of its page count and five workers; explicit `--jobs N` overrides
that choice. It privately records anonymous PDF scan-clean workload,
concurrency, timing, size, machine-capacity, and outcome metrics for future
policy tuning; normal output remains unchanged and verbose mode reports a
one-line summary.

`scan-clean.sh` 1.2.3 implements adaptive gentle, standard,
and strong cleanup for single-frame raster images. It accepts one image, quoted
glob, or nonrecursive directory; supports exact, automatic, and output-directory
publication; preserves image metadata and transparency where supported; and
provides atomic overwrite only through explicit `-O` / `--overwrite`. Its
operational output uses the same timestamp convention as `pdf-slim.sh`, and
`-v` / `--verbose` reports resolved settings and processing stages.

## Standalone image-cleanup decisions

The user explicitly approved these choices for `scan-clean.sh`:

1. Accept exactly one `-i PATH` / `--input PATH`; it may select one raster
   image, one quoted basic glob, or one nonrecursive directory. Do not support
   repeatable inputs or recursive traversal.
2. Default to `standard` cleanup when no mode is supplied. Accept
   `--mode gentle|standard|strong` and the explicit comparison option
   `--all-modes`.
3. Support `-o FILE` / `--output FILE` for exactly one selected image and
   `--output-dir DIR` for batches. Do not support in-place replacement.
4. When no output is named for one image, create `NAME-MODE.EXT` beside the
   source. On collision, put a shared numeric group before the mode, such as
   `NAME-2-GENTLE.EXT` through `NAME-2-STRONG.EXT`.
5. Use `-O` / `--overwrite` for explicit atomic overwriting. Without it,
   preserve existing outputs and select the next automatic group index.
6. Let an exact output extension select the raster output format. Preserve the
   source format/extension for automatic and output-directory naming.
7. Preserve supported image metadata by default; offer `--strip-metadata`.
   Auto-orient pixels and normalize the orientation tag.
8. Preserve transparency in formats that support it. For JPEG, flatten onto
   white by default and allow `--background COLOR`.
9. Use JPEG quality 95 by default and expose `--jpeg-quality 1-100`.
10. Create exactly the requested output-directory path, including missing
    parents, while refusing symlink or non-directory components. Add no extra
    nesting.
11. Broad directory/glob discovery filters by actual readable raster content,
    warns and skips non-images, and refuses symlinks, vector/document formats,
    animations, and multi-frame inputs. An explicitly named invalid input is an
    error.
12. Keep the timeout default in an easy-to-find `DEFAULT_TIMEOUT` constant,
    expose `--timeout`, support `--dry-run`, preflight the batch, publish each
    output atomically, continue after per-image failures, and return status 1 if
    any conversion fails.
13. Prefix operational output with local timestamps using the same date and
    midnight-rollover behavior as `pdf-slim.sh`. Keep help and version output
    undecorated. Timestamp only the primary line of a logical output group;
    leave explanatory and external-tool continuation lines unprefixed. Support
    `-v` / `--verbose`, with diagnostics on standard error.
14. Estimate dominant paper brightness and color independently for each image.
    When the dominant RGB channel spread exceeds 6/255, map it toward neutral
    using per-channel white-balance gains clamped to 0.95–1.05. Use bounded
    adaptive white points of estimated brightness plus 2% within 90%–96% for
    gentle, estimated brightness within 88%–94% for standard, and estimated
    brightness minus 2% within 86%–92% for strong. Retain the 8%, 12%, and 16%
    black points and apply luminance-only midtone gamma values 0.85, 0.70, and
    0.60 respectively. After tonal cleanup, measure and apply the bounded white
    balance, then neutralize bright paper through a luminance mask that blends
    from none at 70% to full at 95%; darker colored marks remain outside the
    mask. PDF cleanup applies the same analysis independently to each rendered
    page; grayscale remains a later, orthogonal PDF conversion choice.

The standalone engine was committed first. The subsequent PDF integration keeps
the public `--clean-scan [gentle|standard|strong]` interface, defaulting to
`standard` when the optional mode is omitted, and all PDF-specific inspection,
rendering, assembly, metadata, quality, grayscale, publication, replacement,
and logging behavior. Each rendered lossless PNG page is passed to
`scan-clean.sh` with the selected mode, the PDF timeout, an exact PNG output,
and `--strip-metadata`; final PDF metadata remains the responsibility of
`pdf-slim.sh`.

`pdf-slim.sh` locates the cleanup engine by preferring an executable
`scan-clean.sh` beside itself and then searching `PATH`. A missing engine is an
error only when `--clean-scan` is requested. There is no PDF `--all-modes`;
PDF cleanup continues to produce one PDF for one selected cleanup strength.

Version 1.2.0 also accepts supported raster-image input when `--clean-scan` is
selected. Exact output must be named `.pdf`; output-directory mode changes the
image extension to `.pdf` and preserves relative structure. Image input with
`--replace` is always refused. The image is cleaned to a lossless temporary PNG,
assembled into a temporary PDF, and then processed by the existing PDF quality
and optional grayscale pipeline. Recorded density at or above 150 DPI determines
physical page size; missing or lower density uses 300 DPI without resampling
pixels.

## Retired legacy files and completed history migration

The two `pdf_low` scripts were reviewed for behavior not yet represented in the
active command, then removed in commit `5bbe910`. The repository no longer has
a `legacy/` directory. Do not recreate or extend the retired scripts.

The old path-only processing history was migrated into the private version-2
history after checking existing paths, high-confidence relocations, folder
relationships, duplicate filenames, and user-reviewed mismatches. The archived
legacy log and temporary review lists were then removed. At migration
completion, the active history contained 3,731 validated records.

The live history is not a content cache. It records processing attempts against
specific file identities. A legacy path may be associated with one current path
only when relocation evidence is strong; identical bytes alone do not justify
creating history for every copy.

## Environment last observed

```text
Ghostscript:        10.07.1 at /usr/local/bin/gs
GNU timeout:        9.11 at /usr/local/bin/timeout
GNU gtimeout:       /usr/local/bin/gtimeout
realpath:           /bin/realpath
grealpath:          /usr/local/bin/grealpath
greadlink:          /usr/local/bin/greadlink
ImageMagick:        /usr/local/bin/magick
Poppler:            pdfinfo, pdfimages, pdftotext, pdfdetach, pdftocairo
shellcheck:         installed
```

Do not install dependencies without user approval. Recheck these commands in
the new thread because environment state can change.

## Agreed interface and behavior

The canonical command is:

```bash
pdf-slim.sh [options]
```

The user has approved these decisions:

1. Require exactly one of `--output FILE`, `--output-dir DIR`, or `--replace`.
   There is no implicit destructive action and no implicit default output
   directory.
2. All three output modes are mutually exclusive.
3. Match PDF extensions case-insensitively, including `.PDF`.
4. Skip symlinks with a clear warning; do not follow them.
5. Preserve relative directory structure beneath `--output-dir`.
6. Never overwrite an existing output destination silently.
7. Keep processed-file logging limited to `--replace` initially.
8. Preserve is the default quality policy; grayscale and reduced quality are
   always explicit.
9. `-o FILE` / `--output FILE` is for one-off conversion of exactly one regular
   PDF to an exact filename. It does not accept directories, multiple inputs, or
   `--recursive`; its parent directory must already exist.
10. Require `-i PATH` / `--input PATH` for every input. Repeat it for multiple
    files or directories. Positional inputs and the `--` terminator are not
    supported.
11. Quality can be selected either through the named `--quality` presets or
    through detailed `--max-dpi` / `--jpeg-recompress` controls. Reject commands
    that mix those approaches with a clear explanation. With no quality option,
    default to `preserve`; keep `--grayscale` independent.
12. Allow quoted basic glob patterns as `--input` values. Prefer an existing
    literal path when its filename contains glob metacharacters, reject
    no-match patterns, and reject accidental unquoted multi-match expansion
    before conversion or writes with a quoting hint.
13. Allow `--clean-scan [gentle|standard|strong]` for safely detected image-backed
    scans, defaulting to `standard` when the mode is omitted. Preserve page
    dimensions, source resolution, and color by default.
    Estimate each page's paper brightness and color independently and use the
    bounded white balance, adaptive white points, and midtone adjustment
    defined in the standalone-cleanup decisions so cast or gray paper can
    approach neutral white while printed text remains dark.
    With no quality arguments, re-encode changed pixels at `QFactor 0.10`;
    explicit quality controls override cleanup defaults, and `--grayscale`
    remains independent. Detect non-image content that flattening would affect
    and handle it through the explicit choices in decision 23; continue to
    refuse unsafe PDF structures that the cleanup path cannot preserve.
14. Prefix operational output with local `[HH:MM:SS]` wall-clock timestamps.
    Print `[YYYY-MM-DD]` before the first operational message and repeat the date
    after the last only when the run crosses midnight. Emit `processing:` before
    a single real conversion; when multiple files will actually be converted,
    emit `processing N of TOTAL:`. Timestamp only the primary line of a logical
    output group; leave explanatory and external-tool continuation lines
    unprefixed. Leave help, version, and blank separator lines undecorated.
    In interactive non-verbose runs, animate only the current foreground stage
    on standard error. Keep its start timestamp fixed, add integer elapsed time
    after five seconds, and add a one-decimal duration at completion only for
    stages taking at least ten seconds. Use monotonic time for durations, emit
    no terminal controls when redirected or verbose, and stop and clear the
    updater on completion, failure, or interruption.
15. Support `-v` / `--verbose`. Send resolved settings, major
    processing stages, size comparisons, and replacement-log decisions to
    standard error without changing normal output or safety behavior. Timestamp
    verbose detail directly without repeating the program name or `verbose:`;
    errors and warnings retain their program-name and severity labels.
16. Treat device, inode, size, or modification-time changes during conversion
    as source changes. When only `ctime` changes, use a SHA-256 fingerprint to
    distinguish cloud/filesystem metadata activity from changed bytes. Continue
    only for identical content; retain the same failure behavior for real
    content changes, including same-size changes with restored modification
    time. Apply the same rule to standalone `scan-clean.sh` image cleanup.
17. For PDF scan cleanup, require exactly one primary image per page. Allow at
    most one grayscale, single-component `smask` only when its PDF object and
    generation, pixel dimensions, and X/Y resolution match the primary image.
    Continue refusing standalone, multiple, mismatched, or other mask objects.
18. When PDF cleanup rendering flattens page rotation into pixels, preserve the
    visible page geometry: swap effective width and height for 90- and
    270-degree pages, and retain them for 0- and 180-degree pages.
19. PDF scan cleanup automatically uses `min(page count, 5)` workers and
    accepts explicit `--jobs N` overrides from 1 through 11. Workers operate
    on independent PDF pages; final geometry inspection and PDF assembly remain
    ordered. A page failure suppresses assembly, and interruption terminates
    active workers before removing their temporary directory.
20. Performance metrics will not initially have a disable option. Records must
    remain private and anonymous, and recording failure must never change a
    conversion or publication result. Reconsider an opt-out only if a concrete
    need appears.
21. Record every PDF `--clean-scan` attempt, including inspection and cleanup
    failures, but not ordinary PDF conversion, single-raster-image input, or
    searchable-text/vector-content prompts where the user chooses Preserve or
    Quit. Save silently in normal mode and summarize only with `--verbose`.
    Use Bash integer-second timing, `-` for unavailable TSV fields, no initial
    rotation, and at most one recording-failure warning per invocation.
22. For non-dry-run batches with more than one selected file, separate each
    file's output block with one empty line. Finish with total, succeeded,
    failed, and—when applicable—replacement-history skipped counts. If anything
    failed, add a concise filename-and-reason list. Omit the summary for a
    single file and omit the failure list when everything succeeded.
23. When an otherwise eligible image-backed PDF contains searchable text or
    visible vector content, prompt interactive users to clean and rasterize,
    preserve the content by continuing without scan cleanup while applying all
    other options, or quit. Default to Quit. Refuse safely when no interactive
    terminal is available. On Quit, stop immediately with status `2`; mention
    previously saved files in the Quit choice only when at least one output was
    actually published earlier in the invocation.
24. When zero-status Ghostscript output says that PDF errors were repaired or
    ignored, require manual review and return status `1`. In replacement mode,
    retain the byte-identical original and atomically save the converted result
    beside it as `NAME-recovered.pdf` or the next available numbered name. In
    exact-file and output-directory modes, publish at the requested destination
    but report it as created with a recovery warning. Include these cases in
    batch failure summaries and never add them to replacement history. Do not
    treat unrelated Ghostscript warnings as recovery evidence.
25. Follow the `contacts-cli` convention for command-wide active time in
    `pdf-slim.sh`: emit one timestamped `Active time: N.Ns` footer on stderr
    after operational output and before any closing date line. Apply it to
    single-file and batch runs, including dry runs, failures, and interruptions;
    omit it for help and version. Subtract time waiting for terminal input,
    including incomplete waits on interruption. Do not change stage timing,
    scan metrics, or the standalone `scan-clean.sh` output.
26. In `pdf-slim.sh`, keep live progress labels path-free. Check terminal
    width on each redraw, leave the last column unused, omit the elapsed
    suffix when necessary, and pause the animation if the base frame cannot
    fit. Normal processing headings use the shortest distinct input path
    suffix; successful output-directory results show the path relative to
    the output directory. Preserve verbose path detail, full diagnostics,
    dry-run paths, and exact-file destinations. Leave `scan-clean.sh` unchanged.
27. Preserve the embedded title when rebuilding a PDF with `--clean-scan`.
    Prefer the PDF Info title, fall back to XMP, and leave untitled inputs
    untitled. Do not expose the intermediate filename or extend the
    filesystem metadata policy to other embedded PDF metadata.

Implemented options:

- `-i PATH`, `--input PATH` — select an input PDF, directory, or quoted glob
  pattern; repeat for multiple inputs.
- `-o FILE`, `--output FILE` — publish one input PDF at an exact filename.
- `--output-dir DIR` — publish converted PDFs under a separate directory.
- `--replace` — replace an original only after a valid conversion is strictly
  smaller.
- `--recursive` — descend into supplied directories.
- `--reprocess` — bypass replacement-log checks without destroying the log or
  disabling safety checks.
- `--timeout DURATION` — per-file conversion timeout, default `1h`.
- `--dry-run` — show planned files/actions without Ghostscript or writes.
- `-v`, `--verbose` — report resolved settings, processing stages, and a
  one-line PDF scan-clean performance summary.
- `--quality MODE` — accept `preserve`, `balanced`, or `small`.
- `--max-dpi DPI` — detailed positive-integer color/grayscale DPI cap.
- `--jpeg-recompress Q` — detailed JPEG encoding with Ghostscript QFactor
  `0.0` through `1.0`.
- `--grayscale` — explicit and independent of quality mode.
- `--clean-scan [MODE]` — gentle, standard, or strong image-backed scan contrast
  cleanup; omit the mode to use standard. For otherwise eligible PDFs with
  searchable text or visible vector content, interactively choose clean and
  rasterize, preserve the content without cleanup, or Quit.
- `--jobs N` — override automatic PDF page cleanup with 1 through 11 workers;
  the default is `min(page count, 5)` and the option requires `--clean-scan`.
- `--help` — document usage, defaults, behavior, and statuses.
- `--version` — show the current command version.

Accept multiple files and directories through repeated `--input` options.
Correctly handle spaces, tabs, glob characters, and leading hyphens. Use Bash
arrays and null-delimited traversal; do not use string-based file loops, parse
`ls`, or globally change `IFS`.

When several supplied roots would map different sources to the same
destination, the implementation detects the collision and fails safely rather
than choosing or overwriting one silently.

## Completed implementation sequence and retained constraints

The stages below are complete. They remain as design and regression constraints
for future changes rather than as an unfinished implementation checklist.

### 1. Historical workspace verification — completed

The project root, Git state, remote, branch, and ordinary patch access were
verified before implementation. The two legacy scripts were hash-verified
before their later retirement. The temporary `/Users/stansult/dev/pdf_low`
compatibility symlink was resolved and removed without affecting the project.

### 2. Interface and safe traversal

Implement argument parsing, help, validation, case-insensitive PDF discovery,
null-delimited recursive/non-recursive traversal, symlink refusal, dry-run, and
safe destination mapping. Do not run Ghostscript in dry-run. Commit this layer
independently.

### 3. Reliable Ghostscript conversion

Use no `-dPDFSETTINGS` preset in the initial `preserve` mode and do not force
PDF 1.4 compatibility. Add grayscale arguments only when requested.

Detect `timeout` or `gtimeout`; never silently run without the requested
timeout. Capture stdout and stderr together and save status immediately:

```bash
output=$(command ... 2>&1)
status=$?
```

Treat all nonzero statuses as failures, identify timeout separately where
practical, print captured diagnostics, and require the result to be a nonempty
regular file. Warning-string inspection can supplement but never replace
exit-status checks.

When a successful Ghostscript run reports that input errors were repaired or
ignored, apply decision 24 rather than treating the candidate as an ordinary
success.

### 4. Safe output publication and replacement

For replacement, create the candidate in the original file's directory with a
collision-resistant `mktemp` name. Track exactly that temporary path and clean
it on failure or interruption. Never delete the original first. After complete
validation, compare byte sizes; use one same-filesystem `mv` only when the
candidate is strictly smaller. Otherwise delete only the candidate and retain
the original unchanged.

Investigate and discuss metadata preservation before promising permissions,
ownership, timestamps, extended attributes, or macOS metadata behavior.

For output-directory mode, preserve relative structure, validate before
publishing, and refuse existing destinations and mapping collisions. Exact-file
output must accept only one regular PDF and use the user-supplied destination.
Both output modes must recheck the destination immediately before atomic
publication. Never publish a partial candidate under its final name.

### 5. Correct replacement logging

Log only terminal successful outcomes: replaced, or valid conversion retained
because it was not smaller. Never log failure, timeout, invalid/empty output, or
interruption. `--reprocess` bypasses checks without erasing history.

Version 2 stores null-delimited canonical path, size, modification time,
resolved processing signature, outcome, processing time, and an optional
related artifact. It loads history once per batch and skips only a matching
file identity plus matching processing signature. Version-1 and legacy imports
use a wildcard signature to preserve their historical skip behavior; do not
treat those entries as proof of successful conversion.

The default state location is `~/Library/Application Support/pdf-slim` on
macOS and `${XDG_STATE_HOME:-$HOME/.local/state}/pdf-slim` elsewhere.
`PDF_SLIM_STATE_DIR` accepts an absolute override. State directories use mode
`700` and the log uses mode `600`.

### 6. Quality modes

The lossy presets below were finalized after interface, conversion, replacement,
output, cleanup, logging, and representative quality testing. Future changes to
their values require renewed comparison and user approval.

- `preserve` (default): no intentional image downsampling and normally no
  `-dPDFSETTINGS`; use lossless Flate image encoding.
- `balanced`: cap images above 300 DPI and use JPEG `QFactor 0.15`.
- `small`: cap images above 250 DPI and use JPEG `QFactor 0.4`.
- Detailed mode: allow either or both of `--max-dpi DPI` and
  `--jpeg-recompress Q`. With no explicit DPI cap, retain color/grayscale
  resolution. With no explicit recompression value, pass through eligible
  existing JPEGs and use `QFactor 0.15` for images that require JPEG encoding.
  Retain the 600-DPI monochrome cap.
- `--grayscale`: orthogonal explicit visible change.

Review current official Ghostscript `pdfwrite` documentation and test candidate
settings on representative local PDFs before choosing values. Discuss values
with the user before making defaults. Never claim lossy output is visually
identical.

### 7. Tests and documentation

Add automated shell tests or a documented test harness using Ghostscript test
doubles where useful. At minimum cover:

- single/multiple files and directories;
- spaces, tabs, glob characters, leading hyphens, and uppercase `.PDF`;
- non-PDF, missing input, empty directory, and recursive traversal;
- success with smaller/equal/larger output;
- nonzero exit with no output and with partial output;
- timeout and zero-status empty output;
- interruption and precise temporary cleanup;
- byte-identical original after every failure or non-smaller result;
- refusal to overwrite output or follow symlinks;
- exact-file output with both aliases, plus conflicts with directory output,
  replacement, multiple/directory inputs, recursion, and race-time destination
  creation;
- preset/detail quality conflicts, detailed value validation, independent
  QFactor and DPI propagation, and detailed grayscale conversion;
- quoted input glob expansion, no-match failure, existing literal
  metacharacter filenames, and safe rejection of unquoted multi-match usage;
- no log update after failure/timeout;
- dry-run performs no writes and launches no Ghostscript process;
- bounded adaptive paper neutralization for color-cast, gray, and already-white
  raster inputs, including mode progression, midtone darkening, and faint- and
  colored-mark retention;
- end-to-end multipage PDF paper-tone consistency through rendering, standard
  cleanup, grayscale conversion, assembly, and final PDF rendering.
- multi-file normal and verbose output separation, success/failure summaries,
  concise failure reasons, and replacement-history skipped counts.
- zero-status Ghostscript recovery diagnostics, byte-identical replacement
  sources, collision-safe review artifacts, separate-output publication,
  status `1`, batch summaries, harmless-warning exclusion, and no history
  update.

Always run the complete suite and static checks before committing executable or
test changes:

```bash
./tests/run.sh
(
  for script in pdf-slim.sh scan-clean.sh tests/*.sh; do
    /bin/bash -n "$script" || exit
  done
) && shellcheck pdf-slim.sh scan-clean.sh tests/*.sh
```

ShellCheck is installed in the last observed environment. Do not install or
upgrade dependencies without approval. Keep `README.md`, focused documents,
and both commands' usage text aligned with behavior. `tests/README.md` is the
detailed test-suite reference.

The [test-suite guide](tests/README.md#running-tests) documents the GitHub
Actions runner, Bash 3.2 check, and dependency sources. The workflow uses
read-only repository permissions and excludes subjective visual-quality and
performance comparisons.

## Deferred work

1. Design a regular version-2 history-integrity check covering the header,
   complete records, valid fields, duplicate records, permissions, and possibly
   stale paths. Decide whether it belongs in `pdf-slim.sh`, a separate command,
   or maintenance tests before implementation.
2. Keep forced PDF 1.4 compatibility or a PDF-version option deferred unless a
   concrete compatibility need appears.
3. Monitor an intermittent Dropbox/macOS File Provider publication issue before
   changing code. In one exact-output run, `pdf-slim.sh` passed its immediate
   atomic-publication checks and reported `created`, but the requested name was
   absent afterward while the valid result remained under its hidden
   `.pdf-slim.*` candidate name; the user recovered it by renaming it manually.
   Twelve controlled synthetic publications and three subsequent real
   conversions in the same Dropbox directory did not reproduce the reversal.
   The same atomic temporary-file pattern could theoretically affect
   `scan-clean.sh`. For now, do not add a fixed cloud-stability delay or change
   publication semantics. If it recurs, preserve the destination and candidate
   names, inodes, sizes, timestamps, output mode, command output, and elapsed
   time before rerunning or renaming, then reevaluate a batch-aware final
   verification pass.

## Safety constraints

- Preserve user PDFs above all else.
- Never replace an original after a failed, timed-out, interrupted, empty, or
  otherwise invalid conversion.
- Quote every pathname and option value.
- Avoid broad deletion commands, unresolved destructive paths, and `rm` followed
  by `mv` replacement sequences.
- Keep destructive behavior explicit through `--replace`.
- Treat the private state directory and active replacement history as user data;
  never rewrite or discard it casually.
- Do not create/push another remote or install dependencies without user approval.
- Present material CLI, metadata, logging-format, and quality choices to the user
  before finalizing them.

## Collaboration and change approval

A concern, observation, question, or report of confusing behavior is not by
itself authorization to change the project.

When the user raises a concern without explicitly requesting implementation:

1. Restate the concern and ask the user to confirm that it was understood
   correctly.
2. After that confirmation, propose a specific solution without changing files.
3. Wait for the user to approve the proposed solution.
4. Only then implement, test, commit, or push the approved change.

Do not combine the understanding confirmation and solution approval into one
assumed decision. If the user explicitly requests a specific change, that
request is already authorization for that stated change.

## Immediate next step

Collect representative `performance.tsv` history before reevaluating the
automatic concurrency cap. The next deferred maintenance design is the regular
version-2 replacement-history integrity check.

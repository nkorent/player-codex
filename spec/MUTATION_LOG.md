# Mutation log

Each mutant is one deliberate bug. The suite must fail on it (KILLED); a mutant the
suite passes (SURVIVED) is a behaviour no test pins down. The catalog is
`spec/mutants.lua`; rerun it with:

```sh
tools/mutate.sh --catalog spec/mutants.lua            # all mutants (~20 min)
tools/mutate.sh --catalog spec/mutants.lua G08 L06    # selected ones
tools/mutate.sh PlayerCodex/Core/Guard.lua "old" "new"  # one ad hoc mutant (plain text)
tools/mutate.sh --pattern <file> <lua-pattern> <replacement>
```

The runner copies the repo to a temp dir (without .git, .worktrees, dist), checks that
the unmutated suite passes there, applies one mutant at a time, runs busted and
restores the file. It exits 0 when every mutant is killed, 1 when any survived, 2 on
a bad patch (the `old` text no longer occurs exactly once: update the catalog entry)
or a failing baseline. Add a catalog entry for every new rule a spec relies on.

## Score

| Run | Commit | Audit mutants (G, L, U, B, D) | Harness mutants (H, F, S) and G47 |
| --- | --- | --- | --- |
| Before (independent audit, reproduced with tools/mutate.sh) | main 8aa9592 | 77 / 103 killed (75%) | not in the catalog yet |
| After TASK-024 | task/TASK-024 (audit mutants at b6b6caf; H, F, S and G47 rerun on the final code) | 103 / 103 killed (100%) | 19 / 19 killed |
| After the test-quality review | task/TASK-024 | not rerun (no production change) | 18 review mutants (M, N, Y) 18 / 18 killed; N25 is equivalent, see below |
| After TASK-018 | task/TASK-018 | G37 (its `old` text now quotes `L["(unreadable)"]`) killed | 33 locale checker mutants (K, C, A) 33 / 33 killed |
| After TASK-018's test-quality review | task/TASK-018 | not rerun (no change to the addon) | 72 locale mutants (K01-K35, C01-C36, A01) 72 / 72 killed, after the K.scan refactor too; 12 of the reviewer's 12 fresh mutants killed (none equivalent) |
| After TASK-018 (test-quality review, iteration 2) | task/TASK-018 | not rerun (no change to the addon) | 79 locale mutants (K01-K42, C01-C36, A01) 79 / 79 killed; the reviewer's 6 survivors: N1, N5, N6, N7 killed by K36-K41; N8 a defect (guard removed, K42 keeps it out); N9 equivalent (branch removed) |
| After TASK-004 | task/TASK-004 | not rerun (Guard, Locale, Util unchanged) | 104 TASK-004 mutants (CL01-CL23, NM01-NM74 without NM67, F15-F21, S03) 104 / 104 killed; F01-F14, S01-S02 rerun after the helper edits: 16 / 16 killed; NM67 equivalent (removed), see below |
| After TASK-004's test-quality review (iteration 1) | task/TASK-004 | not rerun (no change to the addon) | 123 TASK-004 mutants (CL01-CL26, NM01-NM82 without NM67, F15-F21, S03-S11) 123 / 123 killed on the final suite (1111 tests); 19 are new (CL24-CL26, NM75-NM82, S04-S11), see the section on the second review |
| After TASK-006 | task/TASK-006 | U01-U09 and the Locale entries (L01-L23, M01-M11, Y01-Y08: 44) rerun after the Util and Locale edits: 44 / 44 killed | 147 TASK-006 mutants (U10-U13, FM01-FM84, IC01-IC20, LP01-LP04, MD01-MD27, FX01-FX08) 147 / 147 killed on the final suite (1533 tests); B01-B13, H01-H02, F01-F21, S01-S11 rerun: 40 / 40 killed; review iteration 1: all 220 TASK-006 mutants (U10-U16, FM01-FM96, IC01-IC20, LP01-LP04, MD01-MD73 without MD68, FX01-FX11 without FX10) 220 / 220 killed on 1626 tests; U01-U09 and Y01-Y02 rerun after the Util.trim rewrite |
| After TASK-005 | task/TASK-005 | G01-G47, M01, M03, M05-M09, M11, N14, N18, N32, N33, N35, N38-N40, Y01, Y02, Y07, Y08 rerun after guard_spec and client_spec switched to the files before Init: 67 / 67 killed | 154 TASK-005 mutants (ST01-ST95, IN01-IN49, F22-F31) 154 / 154 killed on the final suite (1898 tests); F01-F21 and CL01-CL26 rerun after the helper and load edits: 47 / 47 killed; 23 fresh probes killed, 7 equivalents survived (not in the catalog), see below |
| After TASK-005 (validation, iteration 1) | task/TASK-005 | not rerun (no change to Guard, Locale, Util) | 179 TASK-005 mutants (ST01-ST105, IN01-IN54, F22-F41) 179 / 179 killed on the final suite (1972 tests); F01-F21 and CL01-CL26 rerun: 47 / 47 killed; the review's 11 survivors are ST96-ST101 and IN50-IN54, see below |
| After TASK-010 | task/TASK-010 | not rerun (no change to Guard, Locale, Util) | 48 TASK-010 mutants (CD01-CD48) 48 / 48 killed (CD43-CD48 are the six lock-first survivors of its test-quality review; the rule that kills them has LF01-LF06, 6 / 6 killed); suite 2055 tests green; IN01-IN54 rerun with ChatDecor in the TOC: 54 / 54 killed; 16 fresh probes killed, 4 equivalents survived (not in the catalog), see below |
| After TASK-011 | task/TASK-011 | not rerun (core unchanged) | 84 TASK-011 mutants (CH01-CH56, CH60-CH70, CH80-CH87, CH89-CH97) 84 / 84 killed (CH92-CH97, the test-quality review's, scoped: 6 / 6) (CH01-CH87 on the whole suite, 2027 tests; CH89-CH91 scoped to the chat hover, harness and hygiene specs); F22-F31, F39-F40 rerun after the helper edits: 12 / 12 killed; IN01-IN54 rerun (ChatHover now registers in every whole-TOC boot): 54 / 54 killed; 22 fresh probes killed (P14, P15, P21 after new specs), see below |
| After TASK-022 | task/TASK-022 | not rerun (no change to the addon); B01-B13 rerun after the shell.lua changes: 13 / 13 killed | 182 TASK-022 mutants (RC01-RC31, RU01-RU55, RW01-RW27, RE01-RE33, RH01-RH08, RH11-RH17, RH19-RH39) 182 / 182 killed (176 on the 1848-test suite, RH34-RH39 added by the second review round and killed in a scoped run), after the test-quality review added 44 and retired 3; 13 of 15 fresh probes killed, 2 equivalent |
| After TASK-007 | task/TASK-007 | F01-F31, F39-F41, IN01-IN54, FM85-FM96, H01-H02 rerun after the helper edits: 102 / 102 killed | 264 TASK-007 mutants (NW01-NW190, DL01-DL26, FM98-FM100, F42-F86) 264 / 264 killed (on the specs that load this task's code, see its section); 19 fresh probes: 12 killed at once, 7 survived and are killed since by new specs (NW189-NW190, DL26, F83-F86); 3 equivalents re-checked |
| After TASK-007 (validation, iteration 1) | task/TASK-007 | F42-F46, F65-F67, F70 rerun after the fake edits: 9 / 9 killed | 283 TASK-007 mutants (NW01-NW203, DL01-DL26, FM98-FM100, F42-F92) 283 / 283 killed; the review's four majors: R45, R53, N20-N23 and S17 are NW191-NW197 (unpinned, killed by new specs), the escaped-length probe was a defect (fixed test-first, NW198-NW203), F87-F92 prove the fakes' new move-at-stop and SetText cap |
| After TASK-007 (validation, iteration 2) | task/TASK-007 | F42-F92 and CH80-CH87 rerun after merging main (the UI fakes changed): 59 / 59 killed | 285 TASK-007 mutants (NW01-NW205, DL01-DL26, FM98-FM100, F42-F92) 285 / 285 killed; NW204 (B12, the raw-comment limit) and NW205 are new, killed by NC16/NC17 |
| After TASK-012 | task/TASK-012 | not rerun (core unchanged) | 59 TASK-012 mutants (UT01-UT44, UT47-UT53, UT55-UT62) 59 / 59 killed, scoped to the tooltip, ui, static, purity, globals, init and locale_keys specs; F01-F03, F07-F31, F39-F40 and CH80-CH87 rerun scoped after the fake edits: 38 / 38 killed; the plan's P1-P4 equivalent, P15 survived and became UT62 (see "Mutants added by TASK-012") |
| After TASK-009 | task/TASK-009 | F04, F06, F08, F10 rerun after the fake edits (print, SlashCmdList, fake.global): 4 / 4 killed; IN01-IN54 rerun with Slash in the TOC: 54 / 54 killed | 57 TASK-009 mutants (SL01-SL40, SL50-SL66) 57 / 57 killed (scoped to the specs that load Slash and the slash/print fakes); SL39 is an executor probe that first SURVIVED (killed by DB8); suite 2629 tests green on the branch, 2695 after merging main (TASK-012); SL25, SL37 and SL50-SL66 rerun after that merge (TASK-012 changed apis.lua): 19 / 19 killed; 20 fresh probes: 12 killed, 8 equivalent (not in the catalog) |
| After TASK-017 | task/TASK-017 | F01-F03, F08-F13, F15-F18, F20, F21, F30, F31, CH86, CH87, F72-F83, F86 rerun after the apis.lua edit (scoped to every harness and addon spec): 32 / 32 killed | 63 TASK-017 mutants (CY01-CY63) 63 / 63 killed (scoped, 420 tests; CY56-CY63 scoped to 281 and 284 tests; CY18, CY19, CY35, CY36, CY52, CY53 also on the whole suite, 2615 tests: 6 / 6); CY52/CY53 are TASK-011's W4/W5; CY55 is fresh probe P07; CY56-CY59 are P12, P14, P21 and a `~= false` variant, first logged as equivalent and pinned after review; CY60-CY63 are the review's minor survivors (T01, T04, T05, T17) |
| After TASK-008 | task/TASK-008 | not rerun (core unchanged) | 74 TASK-008 mutants (ME01-ME55, ME60-ME66, ME68-ME79) 74 / 74 killed, scoped to the menu, ui, strict_safe, static, purity, globals, init, sanity, locale_keys and tooltip specs (656-test baseline); F01-F31, F39, F40 and UT47-UT51, UT57-UT61 rerun scoped after the fake edits: 43 / 43 killed; 21 fresh probes: 18 killed, 3 equivalent (P01, P02, P05) |
| After TASK-016 | task/TASK-016 | CY01-CY63 and CD16, CD17, CD18, CD20 rerun with the Compat files in the TOC and the C_Timer check in ui.lua (scoped to the compat, chatdecor, chat hover, chattynator, harness and hygiene specs, 613 tests): 67 / 67 killed | 65 TASK-016 mutants (CA01-CA48, CA50-CA66) 65 / 65 killed (CA58-CA66, the changed-shape guards from the validation review: 9 / 9 SURVIVED without their rows, 9 / 9 KILLED with them, scoped to 648 tests; the rest scoped, 613 tests for CA01-CA50, 368-372 for CA41 and CA51-CA57 after the last edits; CA01, CA19, CA20, CA37, CA45 also on the whole suite, 2825 tests: 5 / 5); CA49 of the plan is CY42 (same mutant), not repeated; CA51-CA53 are the TASK-017 listing and executor probes P14/P18, CA54-CA57 the probes P02, P05, P07, P08 the plan had logged as equivalent; suite 2764 at the base, 2829 on the branch; 16 fresh probes: 9 killed (5 only after a new spec or assertion: CA53-CA57), 2 gone with the code they probed, 5 equivalent |
| After TASK-014 | task/TASK-014 | F11 rerun after the Settings fake rewrite (whole suite): 1 / 1 killed | 123 TASK-014 mutants (SP01-SP123; SP85-SP123 from validation iteration 1, 39 / 39 killed) 123 / 123 killed, scoped to the specs that load this task's code or fakes (baseline 732 green); SP36, SP45, SP54, SP59 rerun on the whole suite (2624 tests): 4 / 4 killed; 22 fresh probes: 13 killed at once, 5 survived and are killed since by new specs (SP80-SP84), 4 equivalent or presentational |
| After TASK-013 | task/TASK-013 | F58 re-anchored; the 72 other non-LW mutants on spec/helpers/ui.lua rerun after the fake edits (covering specs, else the whole suite): 72 / 72 killed | 100 TASK-013 mutants (LW01-LW100; LW91-LW100 the executor probes that first survived) 100 / 100 killed, scoped to the list_window, ui and strict_safe harness, globals, purity, static, sanity, note_window, init and locale_keys specs (764-test baseline) |
| After TASK-015 | task/TASK-015 | DL01-DL26 (DL07, DL08 re-anchored), ST36-ST44, ST95, ST101 and LP01-LP04 rerun after the Dialogs, Store and Locale edits: 41 / 41 killed (LP01, LP02 on the whole suite) | 87 TASK-015 mutants (CI01-CI88) 88 / 88 killed, scoped to the import, store, dialogs, purity, static, globals, sanity, locale_keys, settings, init, locale and note window specs (baseline 875 green); CI06, CI14, CI65, CI67 also on the whole suite (3218 tests). CI83 was added after TASK-013 merged (below). Validation iteration 1 added CI89-CI104 (16 mutants, 14 of them survivors of the review's fresh mutants): 16 / 16 killed, scoped to the same specs (baseline 678 green) |
| After TASK-020 | task/TASK-020 | 25 re-anchored after the Format, ui.lua, ChatHover, NoteWindow, SettingsPanel and ListWindow edits (FM72, FM75, FM79, FM80, FM85-FM88, F22, F39, CH14, NW48, NW137, SP22, SP86, SP94-SP96, LW42, LW43, LW101, LW122, LW124, LW129, LW131): 25 / 25 killed; the NW, SP, LW, CH and Truncate FM families (587) rerun on the changed specs: 587 / 587 killed (38 of them confirmed by tools/mutate.sh, LW138 with window_position_spec) | 96 TASK-020 mutants (LY01-LY96; LY66-LY73 executor probes, LY74-LY96 validation iteration 1) 96 / 96 killed, scoped to the layout, text, format, note window, chat hover, settings, list window, import and ui specs (1010 tests after iteration 1); 48 range-edge probes and 20 layout probes, see below |
| After TASK-019 | task/TASK-019 | C01-C36 (locale_check.lua edits) and SL01-SL36, SL38-SL40 (Slash's prefix; SL16, SL35 re-anchored) rerun scoped to the locale, slash, list window, init, globals, purity, static and sanity specs (589-test baseline): 75 / 75 killed; IN01-IN54 rerun scoped to init, static, globals, purity, sanity and locale_keys (280-test baseline) with the 10 translation files in init_spec's boot: 54 / 54 killed | 43 TASK-019 mutants (TR01-TR43) 43 / 43 killed, scoped to locale_keys, locale_wiring, locale_check harness, sanity, purity, slash and static (about 420 tests; TR41 with the locale, format and note window specs too, 877); TR03, TR11, TR13, TR18 and SL16, SL35 also on the whole suite (3437 tests): 6 / 6; TR37-TR41 are the French prefix, the lazy prefix and the CJK punctuation pins; TR42, TR43 are executor probes that first SURVIVED; 9 fresh probes: 6 killed, 2 pinned since (TR42, TR43), 1 content limit (PR09) |
| After TASK-019 (iteration 2) | task/TASK-019 | TASK-020's LY01-LY96 rerun with the ten real `Locales/<code>.lua` in layout_spec's profiles, scoped to layout_spec and text_spec (540 tests): 88 / 96 killed, the 8 scoped survivors (LY11-LY15 Truncate, LY52, LY53, LY56) killed on TASK-020's own scope (format, note window, chat hover, settings, list window, dialogs, import, ui harness; 1458 tests): 96 / 96 killed | TR65 (TASK-020's equivalent `layout.load` mutant, observable now) KILLED; TR01-TR65 rerun after the merge and the ruRU shortening, scoped to locale_keys, locale_wiring, locale, locale_check harness, sanity, purity, slash, static, format, note window, layout and text (1452 tests): 65 / 65 killed |
| After TASK-021 | task/TASK-021 | not rerun (no addon, helper or fake change) | 62 TASK-021 mutants (DK01-DK62; DK51-DK62 the executor probes) 62 / 62 killed, scoped to check_docs_spec and compat_glass_spec (54 green, 1 pending); 5 / 5 KILLED (3428 green, 1 pending) on the whole suite |
| After TASK-021 (validation, iteration 1) | task/TASK-021 | not rerun (no addon, helper or fake change) | 67 more TASK-021 mutants (DK63-DK129: the docs' claims against the code, the TOC and the locale table, and the new text checks of tools/check-docs.lua) 67 / 67 killed, scoped (126 green, 1 pending), 64 of them SURVIVED the suite before their check was added (DK100 and DK124 were pins, DK123 followed DK87); DK01-DK62 rerun: 62 / 62 killed; DK63, DK87, DK96, DK108, DK129 on the whole suite: 5 / 5 KILLED (3500 green, 1 pending) |
| After TASK-025 | task/TASK-025 | not rerun (Guard, Locale, Util unchanged) | 154 TASK-025 mutants (MR01-MR156 without MR81, MR99; MR134, MR135 the executor's probes, MR136-MR156 the validation's) 154 / 154 killed; 32 re-anchored (ST24, ST85, ST86, ST88, CD10, CD11, CD13, CD14, CH16, CH17, NW34, NW35, UT15-UT17, UT20, UT22, UT23, UT28, UT29, UT33, UT37, ME23, CA06, CA07, LW37, LW53, LW54, LW96, LW97, LY03, DK87) killed; 15 retired; every entry on a changed file rerun (ST, CD, CA, CH, CY, UT, ME, LW, NW, LY, FM, SP, CI, TR, DK, MD, SL on their files): 981 / 981 killed, scoped (the TOC entries on the whole suite, 4399 green) |
| After TASK-027 | task/TASK-027 | not rerun (Guard and Util unchanged) | 160 TASK-027 mutants (GR01-GR160; GR124-GR126 the executor's probes P6-P8, GR127-GR160 validation iteration 1) 160 / 160 killed, scoped; the existing entries on the files it changed rerun: static_rules.lua and layout.lua (S04-S11, LF01-LF06, TR65, LY40-LY44, LY62, LY63, LY65, LY73, LY82-LY86, LY89-LY93) 34 / 34 killed, the locale tables and Locale.lua's plurals (TR01-TR09, TR11, TR12, TR37, TR39, TR41, TR42, TR50-TR56, TR64, MR128-MR130, LP01-LP04, CI77-CI80) 34 / 34 killed; probes P2, P3 (two-hunk) killed |
| After TASK-026 | task/TASK-026 | F68 (the Escape fake's hunk) rerun with the new fakes: 1 / 1 killed | 122 TASK-026 mutants (SC01-SC122; SC119-SC122 the executor's probes, promoted) 122 / 122 killed; 21 re-anchored (SP23, SP35, SP42, SP84, SP93, SP96, SP98, SP103, SP109, SP110, SP113, SP119, LY17-LY19, LY77, LY78, LY96, TR48, DK76, DK89) killed; 13 retired; every entry on SettingsPanel.lua rerun (SP, LY, SC01-SC92, SC119-SC121): 190 / 190 killed, scoped (the whole suite 4463 green) |
| After TASK-028 | task/TASK-028 | not rerun (no shared fake edited but one `GetMouseFoci` line added to ui.lua; every catalog anchor still occurs once) | 101 TASK-028 mutants (RP01-RP101; RP92, RP93 the executor's RR-anchor rule, RP94-RP101 its probes P5, P6, P11, P13, E2a, E2b, P4, promoted) 101 / 101 killed, scoped; MR93 re-anchored and the whole `NoteTooltip.lua` family (CH64-CH70, UT15-UT17, UT20, UT22, UT23, UT28, UT29, UT33, MR90-MR94) rerun with RP91: 22 / 22 killed; 18 fresh probes: 17 killed (7 of them after a new spec, promoted), E1 equivalent |
| After TASK-029 | task/TASK-029 | not rerun (no addon, helper or fake change but the TOC version) | 38 TASK-029 mutants (RD01-RD30; RD26-RD30 the executor's probes, promoted; DK44, DK45, DK50, DK63, DK68, DK69, DK91, DK92 re-anchored) 38 / 38 killed, scoped to check_docs_spec |
| After TASK-030 | task/TASK-030 | not rerun (ui.lua gained the screen, scale and PixelUtil fakes and `W:GetEffectiveScale`; one line changed, UIParent's rect, which no entry quotes; every other anchor still occurs once) | 62 TASK-030 entries 62 / 62 killed: 54 PX mutants (PX01-PX54; PX52-PX54 the executor's probes P01, P06, P12, promoted) and 8 re-anchored (NW39, NW40, NW45, NW178, LW114-LW116, LW143); 10 more fresh probes killed at once |

| After TASK-031 | task/TASK-031 | ME16, ME17, F17, F18, F21 rerun (the menu fake's lines and profile rows changed): 5 / 5 killed | 16 TASK-031 mutants (RS01-RS16; RS15, RS16 the executor's probes P01, P06, promoted) 16 / 16 killed, scoped to the menu, ui, strict_safe, static, purity, globals, locale_wiring, layout, client, init and sanity specs; ME01, ME02, ME18, ME63 re-anchored, 4 / 4 killed; 7 fresh probes: 4 killed, 2 pinned and promoted, 1 equivalent (P02) |

The first after-run left S02 alive (the bytecode rule's local-copy tracking had no
fixture that compiles to MOV); bad/global.lua gained `alias.Show = t` and the rerun
killed it. Later commits only tidied helpers and tightened one spec.

## The 26 audit survivors

Before: SURVIVED on main (all specs green with the bug in). After: the result on
task/TASK-024, with the busted summary of the mutated run and the spec that kills it.

| Mutant | Bug | Before | After | Killed by |
| --- | --- | --- | --- | --- |
| G04 | drop CanRead on restriction result | SURVIVED | KILLED (437 successes / 1 failure / 0 errors / 0 pending) | guard_spec: restriction state fails closed when a query returns an unreadable boolean, vetting it before any use |
| G08 | deferred re-check never clears pending | SURVIVED | KILLED (436 successes / 2 failures / 0 errors / 0 pending) | guard_spec: ADDON_RESTRICTION_STATE_CHANGED re-checks again on a later frame's events |
| G19 | value fallback drops n (trailing nils) | SURVIVED | KILLED (437 successes / 1 failure / 1 error / 0 pending) | guard_spec: Safe returns trailing nil fallback values |
| G21 | busy stuck after fn-fallback failure (allocates forever) | SURVIVED | KILLED (437 successes / 1 failure / 1 error / 0 pending) | guard_spec: Safe allocates nothing again after a failure with a function fallback |
| G22 | busy stuck after value-fallback failure | SURVIVED | KILLED (436 successes / 2 failures / 2 errors / 0 pending) | guard_spec: Safe allocates nothing again after a failure with fallback values |
| G23 | re-entrant path: fallback gets no args | SURVIVED | KILLED (436 successes / 2 failures / 2 errors / 0 pending) | guard_spec: Safe replays each call's own arguments to a function fallback when re-entered |
| G24 | re-entrant path: value fallback dropped | SURVIVED | KILLED (437 successes / 1 failure / 1 error / 0 pending) | guard_spec: Safe returns the fallback values, trailing nils included, when a re-entered call fails |
| G26 | OnChange ignores active-list changes | SURVIVED | KILLED (436 successes / 1 failure / 1 error / 0 pending) | guard_spec: OnChange notifies when the active list changes while the lock stays on |
| G29 | subscriber gets internal list (no copy) | SURVIVED | KILLED (437 successes / 1 failure / 0 errors / 0 pending) | guard_spec: OnChange hands each subscriber its own copy of the active list |
| G36 | notes uncapped | SURVIVED | KILLED (437 successes / 1 failure / 0 errors / 0 pending) | guard_spec: Record keeps the first 20 distinct notes |
| G37 | error message: drop CanRead | SURVIVED | KILLED (435 successes / 3 failures / 0 errors / 0 pending) | guard_spec: Safe records a string/number/boolean secret error as the unreadable placeholder |
| G38 | DebugReport shown(): drop CanRead | SURVIVED | KILLED (437 successes / 1 failure / 0 errors / 0 pending) | guard_spec: DebugReport shows an unreadable adapter name as unknown, without raising |
| G39 | DebugReport readable(): drop CanReadAll | SURVIVED | KILLED (436 successes / 2 failures / 0 errors / 0 pending) | guard_spec: DebugReport shows unknown for unreadable client values of their real types (vetted check) |
| G41 | report clock format broken | SURVIVED | KILLED (437 successes / 1 failure / 0 errors / 0 pending) | guard_spec: DebugReport lists the client, restrictions, ... ("[00:20:34] boom" from the date fake) |
| L06 | koKR uses one/other rule | SURVIVED | KILLED (437 successes / 1 failure / 0 errors / 0 pending) | locale_spec: uses the other form in Korean even when a one form is registered |
| L22 | GetLocale error string kept as client code | SURVIVED | KILLED (437 successes / 1 failure / 0 errors / 0 pending) | locale_spec: is enUS, client code included, when GetLocale throws |
| U03 | fold: Cyrillic Џ boundary | SURVIVED | KILLED (437 successes / 1 failure / 0 errors / 0 pending) | util_spec: folds the Ѐ–Џ range, both ends included |
| U06 | fold: lowercase а–п corrupted | SURVIVED | KILLED (437 successes / 1 failure / 0 errors / 0 pending) | util_spec: passes lowercase Cyrillic, ё included, through unchanged |
| B01 | zip check: png/jpg allowed | SURVIVED | KILLED (435 successes / 3 failures / 0 errors / 0 pending) | build_spec: fails and removes the zip when it would ship UI/bg.png, UI/photo.jpg |
| B02 | zip check: ttf/otf/woff allowed | SURVIVED | KILLED (435 successes / 3 failures / 0 errors / 0 pending) | build_spec: ... Fonts/x.ttf, UI/x.otf, UI/x.woff |
| B04 | zip check: mockups allowed | SURVIVED | KILLED (437 successes / 1 failure / 0 errors / 0 pending) | build_spec: ... UI/mockup.lua |
| B06 | zip check: case-sensitive | SURVIVED | KILLED (436 successes / 2 failures / 0 errors / 0 pending) | build_spec: ... UI/Shot.PNG, UI/Page.HTML |
| B10 | pre-mkdir dist-in-addon check removed | SURVIVED | KILLED (437 successes / 1 failure / 0 errors / 0 pending) | build_spec: refuses a dist dir inside the addon (exit 2) before creating it |
| D09 | targets validated per-root while writing (partial deploy) | SURVIVED | KILLED (437 successes / 1 failure / 0 errors / 0 pending) | deploy_spec: checks every flavor before writing to any: a symlinked _retail_ target leaves _forever_ untouched |
| G44 | Guard frame leaks as a global | SURVIVED | KILLED (436 successes / 2 failures / 0 errors / 0 pending) | static_spec: pass the real addon tree (bytecode GSET); globals_spec: creates none while Guard runs a restriction cycle |
| G45 | one failing RegisterEvent aborts the rest | SURVIVED | KILLED (437 successes / 1 failure / 0 errors / 0 pending) | guard_spec: registers the other events when RegisterEvent throws for PLAYER_ENTERING_WORLD |

## Mutants added by TASK-024

These prove the fakes and rules the new specs rely on: if a fake stopped behaving like
the client, the suite would say so. G47 is the regression for the one production
defect TASK-024 found (Guard read the stack from its own handler).

| Mutant | Bug | After | Killed by |
| --- | --- | --- | --- |
| H01 | the ring check never resets between tests | KILLED (433 successes / 5 failures / 1 error / 0 pending) | guard_ring_spec: the global after_each hook ... resets in between (busted subprocess) |
| H02 | the global empty-ring hook is not installed | KILLED (437 successes / 1 failure / 0 errors / 0 pending) | guard_ring_spec: the global after_each hook fails a test that leaves an entry (busted subprocess) |
| F01 | restriction queries answer during the state-changed dispatch | KILLED (437 successes / 0 failures / 1 error / 0 pending) | ui_spec: restrictions read false during ADDON_RESTRICTION_STATE_CHANGED dispatch; guard_spec re-check specs |
| F02 | sender name filters run on an unreadable name | KILLED (437 successes / 1 failure / 0 errors / 0 pending) | ui_spec: ChatFrameUtil skips a sender name filter for an unreadable name |
| F03 | EventRegistry keeps several callbacks per owner | KILLED (437 successes / 1 failure / 0 errors / 0 pending) | ui_spec: EventRegistry keeps one callback per owner and event |
| F04 | the fake env falls through to the host Lua | KILLED (437 successes / 1 failure / 0 errors / 0 pending) | ui_spec: addon.env does not fall through to the host Lua's globals |
| F05 | type() reports a secret as userdata | KILLED (435 successes / 3 failures / 0 errors / 0 pending) | secret_spec: of kind ... reports that type inside the addon env; guard_spec typed-secret specs |
| F06 | the fake env does not log global writes | KILLED (435 successes / 3 failures / 0 errors / 0 pending) | ui_spec: addon.env global writes; globals_spec: the leak check |
| F07 | SetScript accepts any script name | KILLED (437 successes / 1 failure / 0 errors / 0 pending) | ui_spec: widgets reject a script the widget type does not have |
| F08 | StaticPopup_Show shows an undefined dialog | KILLED (437 successes / 1 failure / 0 errors / 0 pending) | ui_spec: StaticPopup_Show returns nil and shows nothing for an unknown dialog |
| F09 | message filters cannot replace the arguments | KILLED (435 successes / 3 failures / 0 errors / 0 pending) | ui_spec: ChatFrameUtil replaces the arguments when a message filter returns them |
| F10 | client code lets an addon callback's error escape | KILLED (434 successes / 1 failure / 3 errors / 0 pending) | ui_spec: ChatFrameUtil/EventRegistry/TooltipDataProcessor report a failing callback to the error handler |
| F11 | Settings category IDs are names | KILLED (436 successes / 1 failure / 1 error / 0 pending) | ui_spec: Settings numbers categories and opens a registered one by its ID |
| F12 | Menu.ModifyMenu ignores an already generated menu | KILLED (437 successes / 1 failure / 0 errors / 0 pending) | ui_spec: Menu.ModifyMenu calls a late callback at once for a menu that was already generated |
| F13 | tooltip post-calls for AllTypes never run | KILLED (437 successes / 1 failure / 0 errors / 0 pending) | ui_spec: TooltipDataProcessor runs the AllTypes post-calls, then the type's |
| F14 | CreateFrame is case-sensitive | KILLED (437 successes / 0 failures / 1 error / 0 pending) | ui_spec: widgets accept frame types in any case |
| S01 | the global rule skips nested functions | KILLED (437 successes / 1 failure / 0 errors / 0 pending) | static_spec: bad/global.lua is flagged on exactly its marked lines (writes inside functions) |
| S02 | the global rule loses a global copied to a local | KILLED (437 successes / 1 failure / 0 errors / 0 pending) | static_spec: bad/global.lua (frame.AddMessage through a local copy) |
| G47 | recorded stack starts in Guard's own handler (the defect TASK-024 fixed) | KILLED (437 successes / 1 failure / 0 errors / 0 pending) | guard_spec: records the stack from the frame that raised, not from its own handler |

## Mutants added after the test-quality review

A reviewer invented 30 mutants of its own; 17 survived (Locale plural, format and number
edges, Util.trim, some Guard guards), and a late one (Y07, Util.method) too. Each was added to
the catalog first and run against the unchanged suite (all SURVIVED, 19 of 19 including N25),
then a spec was written for it and the run repeated. The IDs are the reviewer's.

| Mutant | Bug | Before | After | Killed by |
| --- | --- | --- | --- | --- |
| M01 | Locale.number rounds x.5 down (`+ 0.45`) | SURVIVED | KILLED (467 successes / 1 failure / 0 errors / 0 pending) | locale_spec: number rounds a half up, toward positive infinity |
| M03 | BreakUpLargeNumbers returning nil prints "nil" | SURVIVED | KILLED (467 successes / 1 failure / 0 errors / 0 pending) | locale_spec: groups itself when BreakUpLargeNumbers returns nothing |
| M05 | positional detection only sees `%1$` | SURVIVED | KILLED (467 successes / 0 failures / 1 error / 0 pending) | locale_spec: takes the positional path for a translation that uses only a later position |
| M06 | plural skips the format step for exactly one extra argument | SURVIVED | KILLED (466 successes / 2 failures / 0 errors / 0 pending) | locale_spec: plural with one extra argument (English and Russian) |
| M07 | plural form fallback drops the one form | SURVIVED | KILLED (467 successes / 1 failure / 0 errors / 0 pending) | locale_spec: plural fallbacks, uses the one form when it is the only one registered |
| M08 | an empty plural translation is accepted | SURVIVED | KILLED (467 successes / 1 failure / 0 errors / 0 pending) | locale_spec: plural fallbacks, falls back to English for an empty string translation |
| M09 | register accepts a non-table | SURVIVED | KILLED (467 successes / 1 failure / 0 errors / 0 pending) | locale_spec: register ignores a registration that is not a table |
| M11 | plural does not coerce its count | SURVIVED | KILLED (467 successes / 1 failure / 0 errors / 0 pending) | locale_spec: plural fallbacks, takes a numeric string as the count |
| Y01 | trim strips leading spaces only | SURVIVED | KILLED (467 successes / 1 failure / 0 errors / 0 pending) | util_spec: trim strips leading and trailing tabs and newlines, not only spaces |
| Y02 | trim raises on a non-string that is not nil | SURVIVED | KILLED (467 successes / 0 failures / 1 error / 0 pending) | util_spec: trim is nil for a non-string, not only for nil |
| Y07 | method calls a callable table as if it were a function | SURVIVED | KILLED (467 successes / 1 failure / 0 errors / 0 pending) | util_spec: method accepts only a function as the method, not a callable table |
| Y08 | call calls a callable table as if it were a function (the same guard in Util.call) | SURVIVED | KILLED (467 successes / 1 failure / 0 errors / 0 pending) | util_spec: call accepts only a function, not a callable table |
| N14 | a non-string debugstack result is kept as the stack | SURVIVED | KILLED (466 successes / 2 failures / 0 errors / 0 pending) | guard_spec: records no stack when debugstack returns nil, a table or a number |
| N18 | the re-check is deferred by a second, not a frame | SURVIVED | KILLED (467 successes / 1 failure / 0 errors / 0 pending) | guard_spec: defers the re-check to the next frame, by a delay of 0 (the fake C_Timer.After in spec/helpers/ui.lua now records each delay: fake.timerDelays) |
| N32 | a non-boolean canaccessvalue result reads as readable | SURVIVED | KILLED (465 successes / 3 failures / 0 errors / 0 pending) | guard_spec: CanRead is false when canaccessvalue returns nil, a number or a string |
| N33 | a non-boolean issecretvalue result reads as readable | SURVIVED | KILLED (465 successes / 3 failures / 0 errors / 0 pending) | guard_spec: CanRead is false when issecretvalue returns nil, a number or a string |
| N35 | DebugReport always shows the Notes header | SURVIVED | KILLED (467 successes / 1 failure / 0 errors / 0 pending) | guard_spec: DebugReport has no Notes section without notes |
| N38 | no check that C_Timer has an After function | SURVIVED | KILLED (467 successes / 1 failure / 1 error / 0 pending) | guard_spec: stays locked when C_Timer has no After until the next refresh |
| N39 | DebugReport shows an empty adapter list as blank, not none | SURVIVED | KILLED (469 successes / 1 failure / 0 errors / 0 pending) | guard_spec: shows none when the adapter source returns an empty list |
| N40 | a non-number time() result is stamped on the error | SURVIVED | KILLED (469 successes / 1 failure / 0 errors / 0 pending) | guard_spec: stamps time 0 when time() returns something that is not a number |

### Equivalent mutant

N25 (Guard.lua restrictionState: `type(r) ~= "boolean"` -> `r == nil`) changes no
observable behaviour, so it is not in the catalog (a catalog entry must be KILLED) and no
test is added for it. It differs only for a readable result that is neither a boolean nor
nil (a number, a string): the original returns nil (unknown), the mutant returns that
value. Both consumers compare strictly: refresh locks on `on ~= false` and lists a
restriction on `on == true`, and restrictionsLine prints on/off only for `== true` and
`== false`. A non-boolean is neither, so it locks, is not listed and prints "unknown",
exactly as nil does. The run confirmed it (468 successes / 0 failures). The existing
spec "returns something other than a boolean" already pins the observable result.

## Mutants added by TASK-018

The locale key checker: the extractor `tools/locale-keys.lua` (K), the checks in
`spec/helpers/locale_check.lua` (C) and the L-discipline over the addon (A). Each was
added to the catalog and run with
`tools/mutate.sh --catalog spec/mutants.lua K01 ... C21 A01`; the killing tests were
read off a TAP run of the three locale specs with the mutant applied. Busted summaries
are successes / failures / errors (0 pending). Killed by: tool spec =
spec/tools/locale_keys_tool_spec.lua, harness = spec/harness/locale_check_spec.lua,
locale_keys_spec = spec/addon/locale_keys_spec.lua.

| Mutant | Bug | After | Killed by |
| --- | --- | --- | --- |
| K01 | ns.L is not the locale table | KILLED (598 / 4 / 0) | tool spec: scan extracts the keys of L, ns.L, ...; dotted L access reports L.name and ns.L.name |
| K02 | any obj.L is the locale table | KILLED (600 / 2 / 0) | tool spec: scan ignores another table's L ...; dotted L access does not report ... another table's L |
| K03 | a function definition's parameter list reads as a call | KILLED (598 / 4 / 0) | tool spec: function definitions (3 cases); locale_keys_spec: no user-visible literal (Locale.lua's own definitions read as dynamic keys) |
| K04 | dotted L access is not reported | KILLED (600 / 2 / 0) | tool spec: dotted L access reports L.name and ns.L.name; harness: lint reports dotted L access |
| K05 | the plural key is read from the first argument | KILLED (571 / 31 / 0) | tool spec: scan keys, dynamic keys, keys(root); harness: every plural fixture |
| K06 | a key need not be a lone literal (`L["a" .. b]`) | KILLED (601 / 1 / 0) | tool spec: scan reports a key that is not a lone string literal as dynamic |
| K07 | Locale.lua counts as a translation file | KILLED (567 / 35 / 0) | tool spec: FILES / isTranslation; harness: lint lints the Locale core; every checkLocales fixture |
| K08 | a plural and a plain key of the same text are one key | KILLED (601 / 1 / 0) | tool spec: lists each key once, plural and plain apart |
| K09 | the command succeeds on a tree with no Lua files | KILLED (601 / 1 / 0) | tool spec: command fails on a root with no Lua files |
| K10 | a long string keeps its first newline | KILLED (601 / 1 / 0) | tool spec: tokenize drops the first newline of a long string |
| K11 | a long comment's lines are not counted | KILLED (601 / 1 / 0) | tool spec: tokenize skips line and long comments, counting their lines |
| C01 | a translation may drop a conversion (missing %d) | KILLED (598 / 3 / 1) | harness: placeholders names what is wrong; translation files reports a missing %d (acceptance) |
| C02 | plain conversions may change type or order | KILLED (599 / 3 / 0) | harness: placeholders; reports a %d for a %s; reports swapped conversions |
| C03 | a positional conversion may be used twice | KILLED (600 / 2 / 0) | harness: placeholders; reports a position used twice |
| C04 | positional conversions accepted in a one-conversion plural | KILLED (601 / 1 / 0) | harness: reports positions in a one-conversion plural |
| C05 | a plural form the language does not use is accepted | KILLED (599 / 3 / 0) | harness: reports a form the language does not use; Russian with other; Korean with one |
| C06 | a missing plural form is accepted | KILLED (600 / 2 / 0) | harness: reports a missing form; Russian table with other instead of many |
| C07 | a missing key is accepted | KILLED (600 / 2 / 0) | harness: reports a missing key; a missing plural key, marked |
| C08 | an extra key is accepted | KILLED (601 / 1 / 0) | harness: reports an extra key |
| C09 | text calls (SINKS) are not linted | KILLED (577 / 25 / 0) | harness: flags text calls ...; flags a word shown by <each sink> |
| C10 | stale ALLOW entries are not reported | KILLED (600 / 2 / 0) | harness: lint reports every unused entry as stale; entry naming another file |
| C11 | an ALLOW entry applies to every file | KILLED (601 / 1 / 0) | harness: keeps the hit and reports the entry stale when the entry names another file |
| C12 | an L key with a % is accepted | KILLED (601 / 1 / 0) | harness: reports a key that does not fit its helper |
| C13 | a translation may keep the @@ context | KILLED (601 / 1 / 0) | harness: reports a copied @@ context |
| C14 | a stray % ends the scan instead of failing | KILLED (599 / 3 / 0) | harness: rejects a % that is not a conversion; reports a stray %; key misuse (stray key) |
| C15 | a TOC line for a code outside the 10 is accepted | KILLED (601 / 1 / 0) | harness: TOC reports a code that is not one of the 10 |
| C16 | the TOC needs no Notes- lines | KILLED (600 / 2 / 0) | harness: TOC lists every missing line; reports the missing Notes line of the last locale |
| C17 | a file that registers no table is not named | KILLED (601 / 1 / 0) | harness: reports a file that registers no table for its locale |
| C18 | a % in the text of an L key is accepted | KILLED (601 / 1 / 0) | harness: reports a % in the text of an L key |
| C19 | a dynamic ALLOW entry covers every kind of dynamic key | KILLED (601 / 1 / 0) | harness: reports a dynamic key, which a dynamic entry for its file lets through |
| C20 | a table registered under the client's own code (esMX) is not seen | KILLED (601 / 1 / 0) | harness: passes a Mexican Spanish table registered under the client's own code |
| C21 | a Locale.plural key with any conversion but %d is accepted | KILLED (601 / 1 / 0) | harness: reports a key that does not fit its helper (`%s notes`) |
| A01 | a user-facing literal outside L (Guard's client line through string.format) | KILLED (599 / 3 / 0) | locale_keys_spec: no user-visible literal outside L (acceptance); include Guard's strings; tool spec: the real tree's keys |

### Fresh mutants of the TASK-018 test-quality review

The first catalog was fitted to the specs: the reviewer applied 12 fresh ad-hoc mutants
(A-M below) and 11 survived. Each real survivor got a behavioural spec and a catalog
entry with a new id; each is KILLED by
`tools/mutate.sh --catalog spec/mutants.lua <id>`. No survivor was equivalent: the three
the reviewer called near-equivalent were all observable (below). Beyond the 12, the
review's advice to cover every `LC.rule` branch was followed (C25-C36) and K24-K35
were added for `K.scan`'s structure before its refactor into helpers (a first run left
six of them alive, so specs for field lifetime, table arguments and keyword
parentheses came first, then the refactor, then the whole catalog again; the refactor
was also checked against the old scanner on every `.lua` file of the repo and 20000
random token sequences: identical output).

| Review | Mutant | Bug | After | Killed by (spec file: test) |
| --- | --- | --- | --- | --- |
| A | K12 | the tokenizer reads no hex numbers | KILLED | tool spec: tokenize reads hex, decimal, fractional and exponent numbers as one token each |
| B | K13 | `..` is read as two dots | KILLED | tool spec: tokenize reads `..` and `...` as one operator; scan extracts a key that follows a concatenation (`"Hi " .. L["Save"]` lost its key: two dots before `L` are not `ns.L`) |
| (B) | K14 | `...` is read as three dots | KILLED | tool spec: tokenize reads `..` and `...` as one operator |
| C | K15 | a plural key may follow anything but a comma | KILLED | tool spec: scan reports a key that only ends in a literal as dynamic (`Locale.plural(n, p .. "%d x")`). Not redundant, as the review judged: `args == 2` only says a comma came earlier in the frame, not that the literal follows it |
| D | K16 | keys sort by raw text, not by their printed line | KILLED | tool spec: order (newline prints as `\n`; the ` [plural]` suffix); command prints the keys in the order of their printed lines |
| E | K17-K20 | table.concat / tostring / gsub / string.format is not looked through | KILLED each | tool spec: looks through string.format, tostring, table.concat and gsub alike (one literal directly in each wrapper's argument list; a literal inside `table.concat({"Hi"})` is in a table, which ends the search, so the reviewer's example could not tell) |
| F | K21 | a long string with CRLF keeps its carriage return | KILLED | tool spec: tokenize reads long strings with CRLF line ends |
| G | K23 | a literal in a call has the field the call is assigned to | KILLED | tool spec: has no field for a literal inside a call; harness: passes a word in a call that sits in a text field |
| H | C22 | `[` alone or `]` alone makes an index key | KILLED | harness: exempts a lone literal index key, but not a literal that is part of a computed index (decided: `t["some text" .. x]` is flagged as a phrase) |
| I | C23 | a single capital letter is a capitalised word | KILLED | harness: takes the shortest capitalised word for text, and one capital letter for a symbol (`"X"` passes, `"Ab"` flagged) |
| J | C24 | hits sort by line as text | KILLED | harness: orders hits by file, then line, numerically (lines 2 and 10) |
| K | C25 | `\|n` is not a separator | KILLED | harness: judges each literal after its escapes are removed (`"Hello\|nWorld"` is a phrase) |
| (K) | C26-C30 | `\|T..\|t`, `\|A..\|a`, `%%`, `\|c...`, `\|r` stay in the text | KILLED each | harness: judges each literal after its escapes are removed |
| M | K22 | a backslash-newline in a short string is not counted as a line | KILLED | tool spec: tokenize counts the line a backslash-newline continues a short string over |
| (rule) | C31-C36 | no comparison exemption; FIELDS, phrase or capitalised-word rule dropped; capitalised word in a call is text; the key of L is text | KILLED each | harness: which literals are text (flags ...; passes ...), FIELDS and SINKS tables, lint |
| (scan) | K24-K35 | call(obj.Name) name position; method argument shift and comma limit; table in a call; field lifetime (table end, `,` `;`, keyword, end of value); multiple assignment; keyword parenthesis; argument numbering | KILLED each | tool spec: string metadata (names the method ...; ends a field at ...; names no field for the later targets of a multiple assignment; does not take the parenthesis after a keyword for a call) |

K29 (a statement keyword ends a field) needs a contrived but valid input to be
observable, because the end-of-value rule usually ends the field first: a keyword that
follows a `;` inside a nested function (`{ function() (g)(); return ("Hi") end }`).

One equivalent mutant, not in the catalog: dropping `and not fr.key` from the check that
a string is the key of its helper (in `isLocaleKey`). `fr.key` is only set once the key
of that frame was read; a second literal cannot satisfy the position test (first token
after the bracket; second argument after a comma) in the same frame, so the guard never
changes a result. The same field in the closing-bracket branch (dynamic keys) is
essential and killed by K06.

TASK-018 also changed Guard's `L[UNREADABLE]` to `L["(unreadable)"]` (a key held in a
variable is invisible to the extractor), so G37 now quotes that line; rerun, it is still
killed by guard_spec (Safe records a string/number/boolean secret error as the unreadable
placeholder).

Not in the catalog (they mutate spec data, not code), each checked by hand once: deleting
the `"Map"` ALLOW entry fails locale_keys_spec with `Core/Guard.lua:51/52 "Map"`; adding an
entry for `"ChallengeMode"` fails it as stale; emptying UNUSED_PLURALS fails it with
`ENGLISH_PLURALS entry not used: %d notes`; adding `## Title-deDE` to the TOC fails it with
the 9 missing Titles and 10 missing Notes; `print("Hello there")` in Guard.Start fails it
with `Core/Guard.lua:<line> "Hello there" (shown by print)`.

### Second test-quality review of TASK-018 (iteration 2)

The reviewer applied 13 fresh ad-hoc mutants to the scan helpers and the checker: 7
died, 6 survived. Each is now killed by a behavioural spec with a new catalog id, or
the dead code behind it was removed. All of K36-K42 are KILLED by
`tools/mutate.sh --catalog spec/mutants.lua K36 ... K42`; the tool spec runs 50 tests.

| Review | Mutant | Bug | After | Killed by (tool spec) |
| --- | --- | --- | --- | --- |
| N1 | K36-K38 | CONTINUE loses `and` (K36), `or` (K37) or `not` (K38): a field is lost after the word | KILLED each | scan: keeps a field through the words that continue its expression (`label = ok and "X"`, `ok or "X"`, `not "X"`, and `text = c and "A" or "B"`) |
| N5 | K40 | a plural key at any argument from the second on (`fr.args >= 2`) | KILLED | scan: reports a literal after the key position as no key, in every helper (`Locale.plural(n, key, "%d things")` is one dynamic call; `Locale.format(a, "%s x")` is the format mirror; its position check was already killed) |
| N6 | K39 | a field after a positional table entry is lost (`fr.open ~= "("`) | KILLED | string metadata: names the field that follows a positional entry of its table (`{ 1, label = "x" }`, `{ a, b, label = "x" }`) |
| N7 | K41 | a method/call frame with no readable name before the literal has no call name | KILLED | string metadata: names the method call itself when no name can be read (`method("Hello there")`, `call("Hello there")`) |
| N8 | K42 | the `:` guard of `isLocaleTable` | removed, not dead | see below |
| N9 | (none) | the `:` branch of the name-chain loop in `isDefinition` | removed, equivalent | see below |

N8 was not dead, it was wrong. `obj:L[` and `obj:L.name` are not valid Lua, so the guard
never mattered there. But a `:` before `L` also ends a label, and `::done:: L["k"](x)` is a
valid statement whose `L` is the locale table: the guard made the scanner miss its key.
Removing the guard changes exactly that, so it is a fix, killed from now on by a spec
(scan: reads an L right after a label as the locale table) and the catalog mutant K42,
which puts the guard back. The old scanner and the new one were compared on every `.lua`
file of the repo and on 100000 random programs built from snippets (method calls,
`obj:L`, definitions with `.` and `:`, tables, fields); the only difference over a label
named `L` was the fix above (with that snippet left out: 0 differences).

N9 is equivalent. `function a:b(` without the `:` branch makes `b(` a call frame named
`b` instead of a definition, but the frame holds only parameter names and commas: no
string, no locale helper (`Locale:format` is not `Locale.format`, so `f.locale` stays
unset), nothing reads `f.name` after the closing parenthesis. The branch is removed, the
`.` branch is kept (K03 and the `Locale.format` definition spec kill it), and the same
100000-program comparison, which includes `function a:b(`, `function a.b:c(` and
`function Locale:format(`, shows 0 differences.

K01 and K02's `old` text moved with the guard's removal (`before` is gone from
`isLocaleTable`); both quote `toks[i - 1]` now and are killed again.

## Mutants added by TASK-004

Client (CL, `PlayerCodex/Core/Client.lua`), Names (NM, `PlayerCodex/Core/Names.lua`), the
client fakes (F15-F21: `spec/helpers/apis.lua`, `spec/helpers/ui.lua`) and the global-read
listing (S03, `spec/helpers/bcreads.lua`). Each was run with
`tools/mutate.sh --catalog spec/mutants.lua CL01 ... S03` (two runs: CL01-NM71 and F15-S03,
then NM72-NM74 with the F01-F14, S01-S02 re-check). The busted summary is the full suite
with the mutant applied (successes / failures / errors, 0 pending; baseline 865, and 867 for
NM72-NM74 after their corpus rows were added). The killing tests were read off a TAP run of
client_spec, names_spec, purity_spec, globals_spec, ui_spec and static_spec with the mutant
applied (the first three, then a count of the rest).

CL20-CL23 and NM62-NM74 are the fresh probes of the plan's self-review plus the ones found
while hardening the specs (`error(true)` from the client, whitespace other than space, tab
and newline, a short name with whitespace at its second byte). They were all killed and are
kept in the catalog.

| Mutant | Bug | After | Killed by |
| --- | --- | --- | --- |
| CL01 | Forever detection without the nil guard (nil == nil is Forever) | KILLED (863 / 2 / 0) | client_spec: detection is unsupported with no project constants at all; client_spec: detection is neither without WOW_PROJECT_ID |
| CL02 | Retail detection without the nil guard | KILLED (864 / 1 / 0) | client_spec: detection is unsupported with no project constants at all |
| CL03 | every client that is not Retail is Forever | KILLED (852 / 13 / 0) | client_spec: detection on classic: IS_FOREVER false, IS_RETAIL false, Supported false; client_spec: detection does not support WOW_PROJECT_CLASSIC (NFR-013); client_spec: detection does not support WOW_PROJECT_WOWLABS (NFR-013); and 10 more |
| CL04 | Forever wherever WOW_PROJECT_CAMELOT exists | KILLED (863 / 2 / 0) | client_spec: detection is Retail, not Forever, with WOW_PROJECT_CAMELOT on the Mainline project; client_spec: detection is neither without WOW_PROJECT_ID |
| CL05 | Retail is every client that is not Forever | KILLED (852 / 13 / 0) | client_spec: detection on classic: IS_FOREVER false, IS_RETAIL false, Supported false; client_spec: detection is unsupported with no project constants at all; client_spec: detection does not support WOW_PROJECT_CLASSIC (NFR-013); and 10 more |
| CL06 | Supported ignores Retail | KILLED (862 / 3 / 0) | client_spec: detection on retail: IS_FOREVER false, IS_RETAIL true, Supported true; client_spec: detection on retail_ptr: IS_FOREVER false, IS_RETAIL true, Supported true; client_spec: detection is Retail, not Forever, with WOW_PROJECT_CAMELOT on the Mainline project |
| CL07 | Supported ignores Forever | KILLED (864 / 1 / 0) | client_spec: detection on forever: IS_FOREVER true, IS_RETAIL false, Supported true |
| CL08 | every client is supported (Classic included) | KILLED (853 / 12 / 0) | client_spec: detection on classic: IS_FOREVER false, IS_RETAIL false, Supported false; client_spec: detection is unsupported with no project constants at all; client_spec: detection does not support WOW_PROJECT_CLASSIC (NFR-013); and 9 more |
| CL09 | surnames on Retail when RegionalUniqueNamesEnabled says so | KILLED (862 / 3 / 0) | client_spec: UsesSurnames is false on the 12.1.7 PTR, whose API says true, and never asks it (DR-004); client_spec: UsesSurnames is false on Retail and on Classic; client_spec wiring: acceptance, Retail with RegionalUniqueNamesEnabled true: Key("Thrall-Kazzak") is the realm form |
| CL10 | a failing or missing RegionalUniqueNamesEnabled raises | KILLED (861 / 0 / 4) | client_spec: UsesSurnames is false on Forever without the API, without error; client_spec: UsesSurnames is false on Forever when the API throws; client_spec: UsesSurnames is false on Forever when the API raises the value true; and 1 more |
| CL11 | RegionalUniqueNamesEnabled's result is compared unvetted | KILLED (864 / 1 / 0) | client_spec: UsesSurnames is false on Forever when the API returns a secret, which it vets |
| CL12 | any truthy RegionalUniqueNamesEnabled result means surnames | KILLED (863 / 2 / 0) | client_spec: UsesSurnames is false on Forever when the API returns 1; client_spec: UsesSurnames is false on Forever when the API returns "true" |
| CL13 | the player's realm is never cached | KILLED (863 / 2 / 0) | client_spec: PlayerRealm is cached once known; client_spec: PlayerRealm is nil before PLAYER_LOGIN, asked again on each call, then cached |
| CL14 | an empty realm is cached | KILLED (864 / 1 / 0) | client_spec: PlayerRealm treats an empty realm as unknown and asks again |
| CL15 | the realm is kept unvetted | KILLED (864 / 1 / 0) | client_spec: PlayerRealm never keeps an unreadable realm |
| CL16 | a failing or missing GetNormalizedRealmName raises | KILLED (862 / 0 / 3) | client_spec: PlayerRealm is nil when the client throws, and asks again; client_spec: PlayerRealm never keeps the error a failing client raised; client_spec: PlayerRealm is nil without GetNormalizedRealmName, without error |
| CL17 | a non-string realm is kept | KILLED (864 / 1 / 0) | client_spec: PlayerRealm is nil for a number or a table, and asks again |
| CL18 | the realm is asked once only (nil before PLAYER_LOGIN sticks) | KILLED (858 / 7 / 0) | client_spec: PlayerRealm is nil before PLAYER_LOGIN, asked again on each call, then cached; client_spec: PlayerRealm treats an empty realm as unknown and asks again; client_spec: PlayerRealm never keeps an unreadable realm; and 4 more |
| CL19 | a missing RegionalUniqueNamesEnabled means surnames | KILLED (864 / 1 / 0) | client_spec: UsesSurnames is false on Forever without the API, without error |
| NM01 | Forever: the hyphen does not separate | KILLED (841 / 24 / 0) | client_spec wiring: acceptance, Forever: Key("Thrall-Doomhammer") == Key("thrall doomhammer"); names_spec: Init accepts the Forever form with canRead alone; names_spec: Init clears the memo; and 21 more |
| NM02 | Forever: only the space separates (no tab or newline) | KILLED (862 / 3 / 0) | names_spec: Key, Forever form keys "Thrall\9Doomhammer" as "thrall doomhammer", hasSecondPart true; names_spec: Key, Forever form keys "Thrall\; names_spec: Key, Forever form keys "\13Thrall\13\12Doomhammer\11" as "thrall doomhammer", hasSecondPart true; and 1 more |
| NM03 | Forever: separator runs are not collapsed | KILLED (858 / 7 / 0) | names_spec: Key, Forever form keys "  Thrall   Doomhammer  " as "thrall doomhammer", hasSecondPart true; names_spec: Key, Forever form keys "Thrall - Doomhammer" as "thrall doomhammer", hasSecondPart true; names_spec: Key, Forever form keys "Thrall--Doomhammer" as "thrall doomhammer", hasSecondPart true; and 5 more |
| NM04 | Forever: not trimmed | KILLED (852 / 13 / 0) | names_spec: Key, Forever form keys "  Thrall   Doomhammer  " as "thrall doomhammer", hasSecondPart true; names_spec: Key, Forever form keys "Thrall\; names_spec: Key, Forever form keys "\13Thrall\13\12Doomhammer\11" as "thrall doomhammer", hasSecondPart true; and 11 more |
| NM05 | Forever: a blank name keys as the empty string | KILLED (861 / 4 / 0) | names_spec: Key, Forever form gives no key for blank or separator-only input; names_spec: FromChatSender gives no key for no sender; names_spec: FromLink keys the name of "player::1234" as Key does, in both forms; and 1 more |
| NM06 | Forever: every name has a surname | KILLED (849 / 16 / 0) | client_spec wiring: acceptance, Forever: Key("Thrall") has hasSecondPart == false; names_spec: Key, Forever form keys "Thrall" as "thrall", hasSecondPart false; names_spec: Key, Forever form keys "  Thrall  " as "thrall", hasSecondPart false; and 13 more |
| NM07 | Forever: hasSecondPart is a position or nil, not a boolean | KILLED (818 / 47 / 0) | client_spec wiring: acceptance, Forever: Key("Thrall-Doomhammer") == Key("thrall doomhammer"); client_spec wiring: acceptance, Forever: Key("Thrall") has hasSecondPart == false; names_spec: Init accepts the Forever form with canRead alone; and 45 more |
| NM08 | Forever: the key is the first name only | KILLED (826 / 39 / 0) | client_spec wiring: acceptance, Forever: Key("Thrall-Doomhammer") == Key("thrall doomhammer"); names_spec: Init accepts the Forever form with canRead alone; names_spec: Init leaves Names keying nothing after a failed Init; and 37 more |
| NM09 | realm form: split at the last hyphen | KILLED (855 / 10 / 0) | client_spec wiring: keys with the client's normalized realm; names_spec: Key, realm form keys "Thrall--Kazzak" as "thrall-kazzak"; names_spec: Key, realm form keys "Thrall-Kazzak-" as "thrall-kazzak"; and 7 more |
| NM10 | realm form: spaces kept in the realm | KILLED (848 / 17 / 0) | names_spec: Key, realm form keys "Thrall - " as "thrall-kazzak"; names_spec: Key, realm form keys "Thrall - Kazzak" as "thrall-kazzak"; names_spec: Key, realm form keys "Thrall-Argent Dawn" as "thrall-argentdawn"; and 15 more |
| NM11 | realm form: hyphens kept in the realm | KILLED (854 / 11 / 0) | client_spec wiring: keys with the client's normalized realm; names_spec: Key, realm form keys "Thrall--Kazzak" as "thrall-kazzak"; names_spec: Key, realm form keys "Thrall-Kazzak-" as "thrall-kazzak"; and 8 more |
| NM12 | realm form: periods kept in the realm | KILLED (859 / 6 / 0) | names_spec: Key, realm form keys "Thrall-Dr. Boom" as "thrall-drboom"; names_spec: Key, realm form keys "Thrall-Dr.Boom" as "thrall-drboom"; names_spec: Key, realm form uses the player's realm made bare; and 3 more |
| NM13 | realm form: apostrophes stripped too | KILLED (861 / 4 / 0) | names_spec: Key, realm form keys "Thrall-Mal'Ganis" as "thrall-mal'ganis"; names_spec: Key, realm form keys "Thrall-Pozzo dell'Eternità" as "thrall-pozzodell'eternità"; names_spec: exact keys only (DATA-004) keeps distinct realm-form names apart; and 1 more |
| NM14 | realm form: the name is not trimmed | KILLED (859 / 5 / 1) | names_spec: Key, realm form keys "  Thrall  " as "thrall-kazzak"; names_spec: Key, realm form keys "Thrall - " as "thrall-kazzak"; names_spec: Key, realm form keys "Thrall - Kazzak" as "thrall-kazzak"; and 3 more |
| NM15 | realm form: a name with whitespace keys | KILLED (862 / 3 / 0) | client_spec wiring: acceptance, Retail with RegionalUniqueNamesEnabled true: Key("Thrall-Kazzak") is the realm form; names_spec: Key, realm form gives no key for a blank name, a name with whitespace, nil or a non-string; names_spec: Display is nil where Key gives no key |
| NM16 | realm form: an empty name keys | KILLED (861 / 4 / 0) | names_spec: Key, realm form gives no key for a blank name, a name with whitespace, nil or a non-string; names_spec: FromChatSender gives no key for no sender; names_spec: FromLink keys the name of "player::1234" as Key does, in both forms; and 1 more |
| NM17 | realm form: a missing realm is not the player's | KILLED (834 / 31 / 0) | client_spec wiring: acceptance, Retail (realm Kazzak): Key("Thrall") == Key("thrall-kazzak"); client_spec wiring: acceptance, Retail with RegionalUniqueNamesEnabled true: Key("Thrall-Kazzak") is the realm form; client_spec wiring: uses the realm form on Forever with regional names off; and 28 more |
| NM18 | realm form: the player's realm is not made bare | KILLED (862 / 3 / 0) | names_spec: Key, realm form uses the player's realm made bare; names_spec: Key, realm form gives no key for a realm-less name while the player's realm is " - . "; names_spec: Display shows the realm-form name with the realm made bare, the player's when missing |
| NM19 | realm form: the player's realm is used unvetted | KILLED (863 / 2 / 0) | names_spec: Key, realm form never uses an unreadable player realm; names_spec: readability contract asks canRead about the player realm |
| NM20 | realm form: a non-string player realm is used | KILLED (857 / 1 / 7) | client_spec wiring: keys a realm-less name on Retail once PLAYER_LOGIN has given the realm; client_spec wiring: never keys with an unreadable realm on Retail; names_spec: Key, realm form gives no key for a realm-less name while the player's realm is nil; and 5 more |
| NM21 | realm form: a player realm that is empty once bare gives a half key | KILLED (863 / 2 / 0) | names_spec: Key, realm form gives no key for a realm-less name while the player's realm is ""; names_spec: Key, realm form gives no key for a realm-less name while the player's realm is " - . " |
| NM22 | realm form: hasSecondPart is false | KILLED (810 / 55 / 0) | client_spec wiring: acceptance, Retail (realm Kazzak): Key("Thrall") == Key("thrall-kazzak"); client_spec wiring: acceptance, Retail with RegionalUniqueNamesEnabled true: Key("Thrall-Kazzak") is the realm form; client_spec wiring: uses the realm form on Forever with regional names off; and 53 more |
| NM23 | realm form: the realm is dropped from the key | KILLED (808 / 57 / 0) | client_spec wiring: acceptance, Retail (realm Kazzak): Key("Thrall") == Key("thrall-kazzak"); client_spec wiring: acceptance, Retail with RegionalUniqueNamesEnabled true: Key("Thrall-Kazzak") is the realm form; client_spec wiring: uses the realm form on Forever with regional names off; and 55 more |
| NM24 | memo cap 511 | KILLED (862 / 3 / 0) | names_spec: memo holds 512 entries, keeps them all, and drops them all for the 513th; globals_spec: creates none while Client and Names resolve names on forever; globals_spec: creates none while Client and Names resolve names on retail |
| NM25 | memo cap 513 | KILLED (862 / 3 / 0) | names_spec: memo holds 512 entries, keeps them all, and drops them all for the 513th; globals_spec: creates none while Client and Names resolve names on forever; globals_spec: creates none while Client and Names resolve names on retail |
| NM26 | memo cleared one entry late | KILLED (862 / 3 / 0) | names_spec: memo holds 512 entries, keeps them all, and drops them all for the 513th; globals_spec: creates none while Client and Names resolve names on forever; globals_spec: creates none while Client and Names resolve names on retail |
| NM27 | memo never cleared (unbounded) | KILLED (862 / 3 / 0) | names_spec: memo holds 512 entries, keeps them all, and drops them all for the 513th; globals_spec: creates none while Client and Names resolve names on forever; globals_spec: creates none while Client and Names resolve names on retail |
| NM28 | clearing the memo keeps its entries | KILLED (860 / 5 / 0) | names_spec: Init clears the memo; names_spec: Init uses the playerRealm and canRead of the latest Init; names_spec: Key, realm form uses the player's realm made bare; and 2 more |
| NM29 | clearing the memo keeps its count | KILLED (860 / 5 / 0) | names_spec: Init leaves Names keying nothing after a failed Init; names_spec: Init clears the memo; names_spec: memo holds 512 entries, keeps them all, and drops them all for the 513th; and 2 more |
| NM30 | the memo stores nothing | KILLED (859 / 6 / 0) | names_spec: FromLink keys through the memo: a repeated link costs no work; names_spec: memo holds 512 entries, keeps them all, and drops them all for the 513th; names_spec: memo does not grow for a repeated input; and 3 more |
| NM31 | the memo count never grows | KILLED (857 / 8 / 0) | names_spec: Init clears the memo; names_spec: FromLink keys through the memo: a repeated link costs no work; names_spec: memo holds 512 entries, keeps them all, and drops them all for the 513th; and 5 more |
| NM32 | a memo hit loses hasSecondPart | KILLED (858 / 7 / 0) | names_spec: key invariants Forever keys are folded, single-spaced, hyphen-free and stable; names_spec: FromParts keys the Forever parts; names_spec: FromLink keys the name of "player:Thrall:0:0:" as Key does, in both forms; and 4 more |
| NM33 | the memo is never hit | KILLED (859 / 6 / 0) | names_spec: FromLink keys through the memo: a repeated link costs no work; names_spec: memo holds 512 entries, keeps them all, and drops them all for the 513th; names_spec: memo does not grow for a repeated input; and 3 more |
| NM34 | no readability check | KILLED (854 / 10 / 1) | client_spec wiring: refuses an unreadable sender on forever; client_spec wiring: refuses an unreadable sender on retail; names_spec: Init uses the playerRealm and canRead of the latest Init; and 8 more |
| NM35 | any type is taken for a name | KILLED (859 / 1 / 5) | names_spec: Key, Forever form gives no key for nil or a non-string, without error; names_spec: Key, realm form gives no key for a blank name, a name with whitespace, nil or a non-string; names_spec: FromParts gives no key for a blank or missing name in both forms; and 3 more |
| NM36 | used before Init (raises) | KILLED (859 / 0 / 6) | client_spec wiring: keys nothing on an unsupported client, where Init never calls Names.Init; names_spec: before Init (an unsupported client) keys nothing; names_spec: Init refuses opts without a canRead function, and then keys nothing; and 3 more |
| NM37 | an unreadable or non-string input gives nil, nil | KILLED (836 / 29 / 0) | client_spec wiring: refuses an unreadable sender on forever; client_spec wiring: refuses an unreadable sender on retail; client_spec wiring: keys nothing on an unsupported client, where Init never calls Names.Init; and 26 more |
| NM38 | a string that is no name gives nil, nil | KILLED (849 / 16 / 0) | client_spec wiring: acceptance, Retail with RegionalUniqueNamesEnabled true: Key("Thrall-Kazzak") is the realm form; client_spec wiring: keys a realm-less name on Retail once PLAYER_LOGIN has given the realm; client_spec wiring: never keys with an unreadable realm on Retail; and 13 more |
| NM39 | the key is not case-folded | KILLED (770 / 95 / 0) | client_spec wiring: acceptance, Forever: Key("Thrall-Doomhammer") == Key("thrall doomhammer"); client_spec wiring: acceptance, Forever: Key("Thrall") has hasSecondPart == false; client_spec wiring: acceptance, Retail (realm Kazzak): Key("Thrall") == Key("thrall-kazzak"); and 94 more |
| NM40 | the key is lower-cased in ASCII only | KILLED (851 / 14 / 0) | names_spec: Key, Forever form keys "ÉLUNE DUPRÉ" as "élune dupré", hasSecondPart true; names_spec: Key, Forever form keys "Élune Dupré" as "élune dupré", hasSecondPart true; names_spec: Key, Forever form keys "Ästrid Øberg" as "ästrid øberg", hasSecondPart true; and 11 more |
| NM41 | Init: any truthy surnames picks the Forever form | KILLED (864 / 1 / 0) | names_spec: Init picks the Forever form only for surnames == true |
| NM42 | Init: canRead is optional | KILLED (864 / 1 / 0) | names_spec: Init refuses opts without a canRead function, and then keys nothing |
| NM43 | Init: the realm form without a playerRealm function | KILLED (863 / 2 / 0) | names_spec: Init refuses the realm form without a playerRealm function; names_spec: Init picks the Forever form only for surnames == true |
| NM44 | Init: a failed Init keeps the previous configuration | KILLED (864 / 1 / 0) | names_spec: Init leaves Names keying nothing after a failed Init |
| NM45 | Init: the memo survives a new Init | KILLED (860 / 5 / 0) | names_spec: Init leaves Names keying nothing after a failed Init; names_spec: Init clears the memo; names_spec: Init uses the playerRealm and canRead of the latest Init; and 2 more |
| NM46 | FromParts: the second part is used unvetted | KILLED (861 / 4 / 0) | names_spec: readability contract refuses an unreadable value at FromParts("Thrall", s), vetting it, in both forms; names_spec: readability contract refuses an unreadable value at Display("Thrall", s), vetting it, in both forms; names_spec: readability contract refuses an unreadable number as the second part; and 1 more |
| NM47 | FromParts: a blank name keys the second part alone | KILLED (863 / 2 / 0) | names_spec: FromParts gives no key for a blank or missing name in both forms; names_spec: Display is nil where Key gives no key |
| NM48 | FromParts: the second part is ignored | KILLED (857 / 8 / 0) | names_spec: exact keys only (DATA-004) keeps distinct Forever names apart; names_spec: FromParts keys the Forever parts; names_spec: FromParts keys the realm parts; and 5 more |
| NM49 | FromParts: a nil second part gives no key | KILLED (857 / 8 / 0) | client_spec wiring: keys with the client's normalized realm; names_spec: FromParts keys the Forever parts; names_spec: FromParts keys the realm parts; and 5 more |
| NM50 | FromParts: a second part that is not a string is joined | KILLED (863 / 2 / 0) | names_spec: FromParts gives no key for a second part that is not a string, in both forms; names_spec: Display is nil where Key gives no key |
| NM51 | FromParts: the parts are joined with a space | KILLED (861 / 4 / 0) | names_spec: FromParts keys the realm parts; names_spec: FromParts equals Key(name .. "-" .. second) in both forms; names_spec: Display shows the realm-form name with the realm made bare, the player's when missing; and 1 more |
| NM52 | FromChatSender keys nothing | KILLED (861 / 4 / 0) | client_spec wiring: refuses an unreadable sender on forever; client_spec wiring: refuses an unreadable sender on retail; names_spec: FromChatSender keys the sender as Key does; and 1 more |
| NM53 | FromLink: the link type is not anchored (BNplayer, leading text) | KILLED (862 / 3 / 0) | names_spec: FromLink keys the name of "BNplayer:Thrall:5:0:0:" as Key does, in both forms; names_spec: FromLink keys the name of " player:Thrall" as Key does, in both forms; names_spec: FromLink keys the name of "/Hplayer:Thrall/h[Thrall]/h" as Key does, in both forms |
| NM54 | FromLink: the lineID and later fields stay in the name | KILLED (856 / 9 / 0) | names_spec: FromLink keys the name of "player:Thrall Doomhammer:1234:GUILD:" as Key does, in both forms; names_spec: FromLink keys the name of "player:Thrall-Kazzak:1234:WHISPER:THRALL-KAZZAK" as Key does, in both forms; names_spec: FromLink keys the name of "player:Thrall:0:0:" as Key does, in both forms; and 6 more |
| NM55 | FromLink: playerCommunity and playerGM links key too | KILLED (863 / 2 / 0) | names_spec: FromLink keys the name of "playerCommunity:Thrall:1:2:3:4" as Key does, in both forms; names_spec: FromLink keys the name of "playerGM:Thrall" as Key does, in both forms |
| NM56 | FromLink: the link data is used unvetted | KILLED (863 / 2 / 0) | names_spec: readability contract refuses an unreadable value at FromLink(s), vetting it, in both forms; names_spec: readability contract asks canRead about the link data itself |
| NM57 | Display folds the case | KILLED (862 / 3 / 0) | client_spec wiring: keys with the client's normalized realm; names_spec: Display shows the Forever name as Key reads it, case kept; names_spec: Display shows the realm-form name with the realm made bare, the player's when missing |
| NM58 | Display also returns hasSecondPart | KILLED (864 / 1 / 0) | names_spec: Display returns exactly one value |
| NM59 | Display without its no-name guard (raises) | KILLED (859 / 2 / 4) | names_spec: before Init (an unsupported client) keys nothing; names_spec: Init leaves Names keying nothing after a failed Init; names_spec: Display is nil where Key gives no key; and 3 more |
| NM60 | the memo state leaks as globals (NFR-003) | KILLED (859 / 6 / 0) | purity_spec: Names reads no global but Lua's own; globals_spec: creates no global but its own when every TOC file loads and the login events fire; globals_spec: creates none while Guard runs a restriction cycle, fails once and builds its report; and 3 more |
| NM61 | Names reads the client's realm itself (not pure, DR-003) | KILLED (863 / 2 / 0) | purity_spec: Names reads no global but Lua's own; purity_spec: no other addon file reads them |
| F15 | GetNormalizedRealmName answers before PLAYER_LOGIN | KILLED (862 / 3 / 0) | client_spec: PlayerRealm is nil before PLAYER_LOGIN, asked again on each call, then cached; client_spec wiring: keys a realm-less name on Retail once PLAYER_LOGIN has given the realm; ui_spec client profiles: GetNormalizedRealmName is nil before PLAYER_LOGIN and the realm after |
| F16 | GetNormalizedRealmName keeps the spaces | KILLED (856 / 9 / 0) | client_spec: PlayerRealm is the client's normalized realm; client_spec: PlayerRealm is cached once known; client_spec: PlayerRealm is nil before PLAYER_LOGIN, asked again on each call, then cached; and 6 more |
| F17 | live Retail has RegionalUniqueNamesEnabled | KILLED (864 / 1 / 0) | ui_spec client profiles: have RegionalUniqueNamesEnabled exactly where retail has it |
| F18 | Forever runs the Mainline project id | KILLED (856 / 9 / 0) | client_spec: detection on forever: IS_FOREVER true, IS_RETAIL false, Supported true; client_spec: UsesSurnames is true on Forever with regional names, asking the client once per call; client_spec: UsesSurnames is false on Forever when the API returns a secret, which it vets; and 6 more |
| F19 | PLAYER_LOGIN does not mark the login | KILLED (840 / 25 / 0) | client_spec: PlayerRealm is the client's normalized realm; client_spec: PlayerRealm is cached once known; client_spec: PlayerRealm is nil before PLAYER_LOGIN, asked again on each call, then cached; and 22 more |
| F20 | Forever has no WOW_PROJECT_CAMELOT | KILLED (858 / 7 / 0) | client_spec: detection on forever: IS_FOREVER true, IS_RETAIL false, Supported true; client_spec: UsesSurnames is true on Forever with regional names, asking the client once per call; client_spec: UsesSurnames is false on Forever when the API returns a secret, which it vets; and 4 more |
| F21 | RegionalUniqueNamesEnabled ignores fake.regionalNames | KILLED (852 / 13 / 0) | client_spec: UsesSurnames is false on Forever with regional names off; client_spec: UsesSurnames is false on Forever when the API throws; client_spec: UsesSurnames is false on Forever when the API raises the value true; and 10 more |
| S03 | the read listing skips nested functions | KILLED (863 / 2 / 0) | purity_spec: Client reads exactly the project constants and the name APIs, besides Lua's own; static_spec global reads: lists every global a file reads, nested functions included, once each, sorted |
| CL20 | anything but false from RegionalUniqueNamesEnabled means surnames | KILLED (862 / 3 / 0) | client_spec: UsesSurnames is false on Forever when the API returns 1; client_spec: UsesSurnames is false on Forever when the API returns "true"; client_spec: UsesSurnames is false on Forever when the API returns nil |
| CL21 | UsesSurnames ignores whether the call failed (error(true) means surnames) | KILLED (864 / 1 / 0) | client_spec: UsesSurnames is false on Forever when the API raises the value true |
| CL22 | PlayerRealm keeps the error message of a failing client | KILLED (862 / 3 / 0) | client_spec: PlayerRealm is nil when the client throws, and asks again; client_spec: PlayerRealm never keeps the error a failing client raised; client_spec: PlayerRealm is nil without GetNormalizedRealmName, without error |
| CL23 | UsesSurnames is nil, not false, off Forever | KILLED (863 / 2 / 0) | client_spec: UsesSurnames is false on the 12.1.7 PTR, whose API says true, and never asks it (DR-004); client_spec: UsesSurnames is false on Retail and on Classic |
| NM62 | realm form: an empty name before the hyphen does not match the split | KILLED (864 / 1 / 0) | names_spec: Key, realm form gives no key for a blank name, a name with whitespace, nil or a non-string |
| NM63 | realm form: the whole input is the name | KILLED (814 / 51 / 0) | client_spec wiring: acceptance, Retail (realm Kazzak): Key("Thrall") == Key("thrall-kazzak"); client_spec wiring: acceptance, Retail with RegionalUniqueNamesEnabled true: Key("Thrall-Kazzak") is the realm form; client_spec wiring: uses the realm form on Forever with regional names off; and 49 more |
| NM64 | realm form: the given realm is not made bare | KILLED (844 / 21 / 0) | client_spec wiring: keys with the client's normalized realm; names_spec: Key, realm form keys "Thrall - " as "thrall-kazzak"; names_spec: Key, realm form keys "Thrall - Kazzak" as "thrall-kazzak"; and 19 more |
| NM65 | FromParts: a whitespace-only name is not blank | KILLED (864 / 1 / 0) | names_spec: FromParts gives no key for a blank or missing name in both forms |
| NM66 | Display folds the input before reading it | KILLED (862 / 3 / 0) | client_spec wiring: keys with the client's normalized realm; names_spec: Display shows the Forever name as Key reads it, case kept; names_spec: Display shows the realm-form name with the realm made bare, the player's when missing |
| NM68 | realm form: whitespace from the third byte on only | KILLED (864 / 1 / 0) | names_spec: Key, realm form gives no key for a blank name, a name with whitespace, nil or a non-string |
| NM69 | the memo keeps the shown name, not the folded key | KILLED (850 / 15 / 0) | client_spec wiring: acceptance, Forever: Key("Thrall-Doomhammer") == Key("thrall doomhammer"); client_spec wiring: acceptance, Retail (realm Kazzak): Key("Thrall") == Key("thrall-kazzak"); names_spec: FromParts keys the Forever parts; and 12 more |
| NM70 | FromLink: the colon after the link type is not required | KILLED (863 / 2 / 0) | names_spec: FromLink keys the name of "playerCommunity:Thrall:1:2:3:4" as Key does, in both forms; names_spec: FromLink keys the name of "playerGM:Thrall" as Key does, in both forms |
| NM71 | Init: the realm form also takes a non-function playerRealm | KILLED (864 / 1 / 0) | names_spec: Init refuses the realm form without a playerRealm function |
| NM72 | Forever: only space, tab and newline separate (not CR, FF or VT) | KILLED (865 / 2 / 0) | names_spec: Key, Forever form keys "\13Thrall\13\12Doomhammer\11" as "thrall doomhammer", hasSecondPart true; names_spec: Display round-trips through Key over the corpora |
| NM73 | realm form: only space, tab and newline make a name invalid | KILLED (866 / 1 / 0) | names_spec: Key, realm form gives no key for a blank name, a name with whitespace, nil or a non-string |
| NM74 | realm form: only space, tab and newline are stripped from the realm | KILLED (864 / 3 / 0) | names_spec: Key, realm form keys "Thrall-Argent\13\12\11Dawn" as "thrall-argentdawn"; names_spec: key invariants realm-form keys are folded, have one hyphen, no whitespace or period, and are stable; names_spec: Display round-trips through Key over the corpora |

F01-F14, S01 and S02 were rerun because `apis.lua`, `ui.lua` and `addon.lua` changed: every
`old` text still occurs once and all 16 were killed (same specs as before).

**NM61** (Names asks `GetNormalizedRealmName` itself before `playerRealm`) changes no runtime
behaviour any spec can see: in names_spec the env has no WoW API, and in the wiring specs the
client and the injected `Client.PlayerRealm` agree. Only the static purity check on the
bytecode (`purity_spec`) sees it, which is why that check exists. Likewise **F17** (live
Retail gains `RegionalUniqueNamesEnabled`) is seen only by the harness: Client never calls the
API on Retail, so no addon spec can observe it.

### The second test-quality review (iteration 1): ordering, case, separators

The reviewer's 14 ad hoc mutants left five alive (the realm compared before vetting, a
non-string secret never vetted, an underscore as a separator, a one-letter name, a
differently cased link type). Each was written into the catalog and run against the suite
before the specs changed (all SURVIVED, bar CL26, which a spec already killed by accident),
then again after; NM82 (the memo read before the vetting) was added once the rule existed. The busted summary is the full suite (baseline 1111 after the specs were
split into one `it` per input); the killing tests were read off a TAP run.

| Mutant | Bug | Before | After | Killed by |
| --- | --- | --- | --- | --- |
| NM75 | FromLink: the link type is case-insensitive in its first letter (`^[pP]layer:`) | SURVIVED | KILLED (1110 / 1 / 0) | names_spec: FromLink keys the name of "Player:Thrall" as Key does, in both forms (`PLAYER:Thrall` was already a row but cannot tell the mutant: `^[pP]layer:` still rejects the upper-case `LAYER`) |
| NM76 | Forever: an underscore separates the parts | SURVIVED | KILLED (1107 / 4 / 0) | names_spec: Key, Forever form keys "Thrall_Doomhammer" and "Thrall_Doomhammer Jr"; Display round-trips both |
| NM77 | Forever: a one-character name gives no key (`#tidy < 2`) | SURVIVED | KILLED (1108 / 2 / 1) | names_spec: Key, Forever form keys "A" as "a"; key invariants for "A"; Display round-trips "A" |
| NM78 | readable: `type(s) == "string" and canRead(s)` (a non-string secret is never vetted) | SURVIVED | KILLED (1100 / 11 / 0) | names_spec: readability contract refuses an unreadable number and boolean at Key, FromChatSender, FromLink, FromParts and Display, vetting it; static_spec: readable vets s |
| NM79 | realm form: `type(own) ~= "string" or not canRead(own)` | SURVIVED | KILLED (1108 / 3 / 0) | names_spec: Key, realm form never uses an unreadable number / boolean as the player's realm, vetting it; static_spec: realmParts vets own |
| NM80 | realm form: the player's realm is compared (`own == nil`) before it is vetted | SURVIVED | KILLED (1110 / 1 / 0) | static_spec only: realmParts vets own with canRead before any other use |
| NM82 | Key: the memo is read (`memoKey[s]`, the string as a table key) before `readable(s)` | SURVIVED | KILLED | static_spec only: Names.Key vets s with readable before any other use |
| NM81 | FromParts: the second part is compared (`second == false`) before it is vetted | SURVIVED | KILLED (1110 / 1 / 0) | static_spec only: joined vets second with canRead before any other use |
| CL24 | PlayerRealm: `r ~= ""` before `Guard.CanRead(r)` (the reviewer's mutant 2) | SURVIVED | KILLED (1110 / 1 / 0) | static_spec only: Client.PlayerRealm vets r with Guard.CanRead before any other use |
| CL25 | PlayerRealm: `type(r) == "string"` before the vetting | SURVIVED | KILLED (1108 / 3 / 0) | client_spec: PlayerRealm never keeps an unreadable number / boolean realm, vetting it; static_spec: PlayerRealm vets r |
| CL26 | UsesSurnames: `on == true` computed before `Guard.CanRead(on)` | KILLED by chance (the short-circuit skipped the vetting of a secret) | KILLED (1110 / 1 / 0) | static_spec only: Client.UsesSurnames vets on with Guard.CanRead before any other use. The first form, `on == true and Guard.CanRead(on)`, was killed by client_spec's secret-API test; the compare was moved out of the `and` so only the order differs |

NM80, NM81, CL24 and CL26 compare a value with a literal before vetting it and change no
result in Lua 5.1: `userdata == "x"` is false without calling any metamethod, so the secret
sentinel cannot trap it (spec/helpers/secret.lua). Run with `busted --exclude-pattern=static_spec`
all four SURVIVE. They are killed by the vet-order rule, `rules.vetOrder` in
`spec/helpers/static_rules.lua`: the first mention of the value in the vetting function, after
the point where it exists, must be the argument of the vetting call. static_spec runs it on
`Client.UsesSurnames`, `Client.PlayerRealm`, `readable`, `realmParts`, `joined` (both
values), `Names.Key` and `Names.FromLink`.

The rule is a check on the shape of those functions, not a taint analysis: it does not
follow an alias (`local t = r; t ~= ""`) and it reads only the function's own body. A new
function that handles a game value needs its own row in static_spec. The vet-order rule's own
mutants:

| Mutant | Bug | After | Killed by |
| --- | --- | --- | --- |
| S04 | vetOrder accepts `canRead(s.name)` (the value followed by more than `)`) | KILLED (1110 / 1 / 0) | static_spec: vetterNeedsTheWholeValue is flagged |
| S05 | vetOrder accepts `mycanRead(s)` (the vetter as the tail of a longer name) | KILLED (1110 / 1 / 0) | static_spec: vetterWithAPrefix is flagged |
| S06 | vetOrder counts a field `t.s` as the variable | KILLED (1110 / 1 / 0) | static_spec: fieldAndLookalikes passes |
| S07 | vetOrder's name match has no word boundary (`ss`, `s2` match `s`) | KILLED (1107 / 4 / 0) | static_spec: fieldAndLookalikes, liveAfterTheCall, Client.PlayerRealm, readable |
| S08 | vetOrder looks past the function's end | KILLED (1108 / 3 / 0) | static_spec: neverUsed is flagged; explains what it found; does not look beyond the function |
| S09 | vetOrder ignores `from` (the value lives from the body's start) | KILLED (1106 / 5 / 0) | static_spec: liveAfterTheCall passes, comparedBeforeTheVet; UsesSurnames, PlayerRealm, realmParts |
| S10 | vetOrder passes whatever the first mention is | KILLED (1103 / 7 / 1) | static_spec: every flagged case |
| S11 | vetOrder reports the header line, not the offending use | KILLED (1104 / 7 / 0) | static_spec: every flagged case checks the line |

The same review's other findings changed specs only, not the catalog: every list of inputs
inside one `it` (Init's bad opts, the no-key lists, the non-string inputs, the made-bare
realms, FromParts, Display, the corpus invariants and round trips) is now one `it` per input,
named after it, and FromParts' two long tests are row tables. `Player:Thrall` and
`pLAYER:Thrall` were added to the link rows (`PLAYER:Thrall` was there), and `A`, `A B`,
`Thrall_Doomhammer` and `Thrall_Doomhammer Jr` to the Forever rows. The real code gives
what the reviewer expected for all four: an underscore is a name character and a one-letter
name keys. The two `GetNormalizedRealmName` behaviours the fake assumes (nil before login,
stripped periods) are recorded as UNVERIFIED in spec/fixtures/blizzard/facts.lua; the fake is
unchanged.

### Validation round 1: the docs' claims tied to the code

The test-quality review of TASK-021 found that the docs could go false with the suite still
green: 48 of its 56 fresh doc and tool mutants survived. DK63-DK129 are those mutants and the
probes that followed. Each one was run against the suite as it was (DK63-DK99, DK101-DK122,
DK125-DK129: SURVIVED; DK100 and DK124 were killed at once by DO8 and DO7 and are kept as
pins), then the check was added and the mutant is KILLED. The checks read their facts from
the running addon, the TOC, LICENSE and tools/curseforge-upload.sh at run time; the library
half lives in `tools/check-docs.lua` (CK22-CK36 pin it on fixtures) and the spec applies it to
every shipped doc (README, CurseForge text, CHANGELOG, checklist):

- DO3: every slash command in a code span or in prose is the addon's own (read from
  `SLASH_PLAYERCODEX<n>`) or on the one hand list of Blizzard's; after the addon's command
  only a subcommand of its help (`debug`) or something that looks like a name follows.
- DO5, DO12, DO16, DO17, DO18: versions (the Supported sections equal the TOC's interface
  list; every other x.y.z is a game version or the addon's), Classic only as "not supported"
  (and `Client.Supported()` false on Classic), every doc that says anything about hovering in
  Glass says "no note" and none says "your note", the note limit (`Store.MAX_COMMENT`) in
  the public docs and the checklist, the licence (LICENSE's GPL version) and the CurseForge
  project id (`tools/curseforge-upload.sh`).
- DO7, DO10, DO13: the chat addons each doc names are the TOC's adapters plus Blizzard's chat
  (plus Glass in README and the CHANGELOG), each with a hover note but Glass; one language count
  in all three public docs; the settings defaults ("on by default") against the checkboxes as
  they load; every "Options, AddOns, <page>" and "Options -> AddOns -> <page>" ends in the
  registered category's name; the import step names the button the page shows.
- DO11, DO14, DO15, DO19, DO20: every straight-quoted string is text of the addon (a locale
  key, a plural form, or a run of their words); every checklist id named in a doc is an item;
  the tool's own run (with `--prd specs/product_specs.md` where the PRD exists) passes, which
  also resolves pointers such as COMPAT-007 to a PRD requirement and OQ-nnn to a question;
  every `PlayerCodex...` frame name is a frame the addon creates; AX-03 names a hover label
  only for controls that have a hover script (the search box's clear button is Blizzard's).
- DO1, DO9: the checklist keeps the items the beta depends on (a named list: BG-01 to BG-11,
  DB-01, DB-02, RT-04 as must-check, GL-02 as nice-to-check) instead of a count; the
  CHANGELOG's top section is the TOC's version and its date a real calendar date.

DK87 survived once more after the checks were in: the run `%dd` of the plural `%dd ago`
accepted any text ending in d, so "Chat paused." passed as a quote. A run now needs three
letters of its own (DK123, killed by CK27).

Runs: DK63-DK129 scoped to `spec/tools/check_docs_spec.lua` and `spec/addon/compat_glass_spec.lua`
(126 green, 1 pending): 67 / 67 KILLED; DK01-DK62 rerun on the new tool and spec: 62 / 62
KILLED. DK63, DK87, DK96, DK108 and DK129 again on the whole suite: 5 / 5 KILLED (3500 green, 1 pending).

| Mutant | File | Bug | After | Killed by |
|---|---|---|---|---|
| DK63 | `docs/curseforge.md` | curseforge.md: Glass is claimed to show the note on hover | KILLED (survived before) | check_docs_spec: DO16 |
| DK64 | `docs/curseforge.md` | curseforge.md: Retail's second version is missing | KILLED (survived before) | check_docs_spec: DO5 |
| DK65 | `docs/curseforge.md` | curseforge.md: a Forever version the TOC does not list | KILLED (survived before) | check_docs_spec: DO5 |
| DK66 | `docs/curseforge.md` | curseforge.md: Classic is listed as supported | KILLED (survived before) | check_docs_spec: DO12 |
| DK67 | `README.md` | README: Classic is supported | KILLED (survived before) | check_docs_spec: DO12 |
| DK68 | `README.md` | README: Chattynator's hover is not supported | KILLED (survived before) | check_docs_spec: DO7 |
| DK69 | `README.md` | README: ElvUI's hover is not supported | KILLED (survived before) | check_docs_spec: DO7 |
| DK70 | `CHANGELOG.md` | CHANGELOG: a chat addon the addon does not support | KILLED (survived before) | check_docs_spec: DO7 |
| DK71 | `CHANGELOG.md` | CHANGELOG: the wrong language count | KILLED (survived before) | check_docs_spec: DO10 |
| DK72 | `CHANGELOG.md` | CHANGELOG: Classic is a supported client | KILLED (survived before) | check_docs_spec: DO12 |
| DK73 | `CHANGELOG.md` | CHANGELOG: a note limit the addon does not have | KILLED (survived before) | check_docs_spec: DO17 |
| DK74 | `README.md` | README: a note limit the addon does not have | KILLED (survived before) | check_docs_spec: DO17 |
| DK75 | `docs/curseforge.md` | curseforge.md: a note limit the addon does not have | KILLED (survived before) | check_docs_spec: DO17 |
| DK76 | `README.md` | README: status icons are off by default | KILLED (survived before) | check_docs_spec: DO13 |
| DK77 | `README.md` | README: the licence is MIT | KILLED (survived before) | check_docs_spec: DO18 |
| DK78 | `docs/curseforge.md` | curseforge.md: another CurseForge project id | KILLED (survived before) | check_docs_spec: DO18 |
| DK79 | `CHANGELOG.md` | CHANGELOG: a date that does not exist | KILLED (survived before) | check_docs_spec: DO9 |
| DK80 | `docs/curseforge.md` | curseforge.md: the settings page is under Interface | KILLED (survived before) | check_docs_spec: DO13 |
| DK81 | `docs/curseforge.md` | curseforge.md: the import button has another label | KILLED (survived before) | check_docs_spec: DO13 |
| DK82 | `README.md` | README: the bug report asks for a subcommand that does not exist | KILLED (survived before) | check_docs_spec: DO3 |
| DK83 | `CHANGELOG.md` | CHANGELOG: a subcommand that does not exist | KILLED (survived before) | check_docs_spec: DO3 |
| DK84 | `docs/testing/in-game-checklist.md` | checklist SL-02: the macro uses a subcommand that does not exist | KILLED (survived before) | check_docs_spec: DO3 |
| DK85 | `README.md` | README: a command outside backticks that the addon does not have | KILLED (survived before) | check_docs_spec: DO3 |
| DK86 | `docs/testing/in-game-checklist.md` | checklist BG-05: a debug line the addon does not print | KILLED (survived before) | check_docs_spec: DO11 |
| DK87 | `docs/testing/in-game-checklist.md` | checklist BG-09: a strip text the addon does not show | KILLED (survived before) | check_docs_spec: DO11 |
| DK88 | `docs/testing/in-game-checklist.md` | checklist SL-01: a hint the addon does not print | KILLED (survived before) | check_docs_spec: DO11 |
| DK89 | `docs/testing/in-game-checklist.md` | checklist ST-02: a checkbox label the page does not show | KILLED (survived before) | check_docs_spec: DO11 |
| DK90 | `docs/testing/in-game-checklist.md` | checklist BG-03: a reference to an item that does not exist | KILLED (survived before) | check_docs_spec: DO14, DO15 |
| DK91 | `docs/testing/in-game-checklist.md` | checklist: a zip of another version | KILLED (survived before) | check_docs_spec: DO5 |
| DK92 | `docs/testing/in-game-checklist.md` | checklist RT-01: another addon version | KILLED (survived before) | check_docs_spec: DO5 |
| DK93 | `docs/testing/in-game-checklist.md` | checklist: the forced-failure item DB-02 is gone | KILLED (survived before) | check_docs_spec: DO1, DO15 |
| DK94 | `docs/testing/in-game-checklist.md` | checklist: the Retail battleground smoke test RT-04 is gone | KILLED (survived before) | check_docs_spec: DO1, DO15 |
| DK95 | `docs/testing/in-game-checklist.md` | checklist: BG-11, which the PRD trace and RT-04 cite, is renamed | KILLED (survived before) | check_docs_spec: DO1, DO14, DO15 |
| DK96 | `docs/testing/in-game-checklist.md` | checklist AX-03: the search clear button is claimed to name itself on hover | KILLED (survived before) | check_docs_spec: DO20 |
| DK97 | `docs/testing/in-game-checklist.md` | checklist: an unknown frame name | KILLED (survived before) | check_docs_spec: DO19 |
| DK98 | `docs/testing/in-game-checklist.md` | checklist NW-04: a counter that is not the limit | KILLED (survived before) | check_docs_spec: DO17 |
| DK99 | `docs/testing/in-game-checklist.md` | checklist TT-02: a note length that is not the limit | KILLED (survived before) | check_docs_spec: DO17 |
| DK100 | `README.md` | README: a link to the licence that does not exist | KILLED (killed at once, a pin) | check_docs_spec: DO8 |
| DK101 | `tools/check-docs.lua` | quoted: an attribute's quote counts as a quoted string | KILLED (survived before) | check_docs_spec: CK25, DO11 |
| DK102 | `tools/check-docs.lua` | sourcePatterns: a run of placeholders and no letters is a pattern | KILLED (survived before) | check_docs_spec: CK27, CK28 |
| DK103 | `tools/check-docs.lua` | sourcePatterns: only runs from the first word | KILLED (survived before) | check_docs_spec: CK26, DO11 |
| DK104 | `tools/check-docs.lua` | sourcePatterns: only single words | KILLED (survived before) | check_docs_spec: CK26, CK28, DO11 |
| DK105 | `tools/check-docs.lua` | trimEnd: trailing punctuation and ellipses stay | KILLED (survived before) | check_docs_spec: CK26, DO11 |
| DK106 | `tools/check-docs.lua` | toPattern: a placeholder matches nothing | KILLED (survived before) | check_docs_spec: CK26, CK28, DO11 |
| DK107 | `tools/check-docs.lua` | unknownQuoted: a quote anywhere inside a source passes | KILLED (survived before) | check_docs_spec: CK27 |
| DK108 | `tools/check-docs.lua` | commands: a command in prose is not looked at | KILLED (survived before) | check_docs_spec: CK30, CK31 |
| DK109 | `tools/check-docs.lua` | commands: a command in a code span is not looked at | KILLED (survived before) | check_docs_spec: CK30, CK31 |
| DK110 | `tools/check-docs.lua` | commands: a path is read as a command | KILLED (survived before) | check_docs_spec: CK29, DO3 |
| DK111 | `tools/check-docs.lua` | commandProblems: what follows the addon command is never checked | KILLED (survived before) | check_docs_spec: CK30 |
| DK112 | `tools/check-docs.lua` | commandProblems: any word after the addon command is a name | KILLED (survived before) | check_docs_spec: CK29, CK30, DO3 |
| DK113 | `tools/check-docs.lua` | commandProblems: the addon command is case-sensitive | KILLED (survived before) | check_docs_spec: CK29, CK30, DO3 |
| DK114 | `tools/check-docs.lua` | commandProblems: an unknown command passes | KILLED (survived before) | check_docs_spec: CK30 |
| DK115 | `tools/check-docs.lua` | refProblems: the command line does not check the references | KILLED (survived before) | check_docs_spec: CK34 |
| DK116 | `tools/check-docs.lua` | prdRefProblems: an open question that is not there passes | KILLED (survived before) | check_docs_spec: CK24, CK35 |
| DK117 | `tools/check-docs.lua` | prdRefProblems: a requirement that is not there passes | KILLED (survived before) | check_docs_spec: CK24 |
| DK118 | `tools/check-docs.lua` | the command line does not check the PRD pointers | KILLED (survived before) | check_docs_spec: CK35 |
| DK119 | `tools/check-docs.lua` | validDate: every year divisible by 4 is a leap year | KILLED (survived before) | check_docs_spec: CK32 |
| DK120 | `tools/check-docs.lua` | validDate: a day up to 31 in any month | KILLED (survived before) | check_docs_spec: CK32 |
| DK121 | `tools/check-docs.lua` | withoutCode: a code span is read as text | KILLED (survived before) | check_docs_spec: CK25, CK33, DO11 |
| DK122 | `tools/check-docs.lua` | idRefs: any id passes | KILLED (survived before) | check_docs_spec: CK22, CK23, CK34 |
| DK123 | `tools/check-docs.lua` | sourcePatterns: a run with a letter or two of its own is a pattern ("%dd" accepts any text ending in d) | KILLED (survived before) | check_docs_spec: CK27 |
| DK124 | `docs/curseforge.md` | curseforge.md: Prat is not named in the chat addons | KILLED (killed at once, a pin) | check_docs_spec: DO7 |
| DK125 | `docs/testing/in-game-checklist.md` | checklist VP-03: a Retail patch the TOC does not list | KILLED (survived before) | check_docs_spec: DO5 |
| DK126 | `README.md` | README: tooltip notes are off by default | KILLED (survived before) | check_docs_spec: DO13 |
| DK127 | `docs/testing/in-game-checklist.md` | checklist ST-01: a settings page the addon does not register | KILLED (survived before) | check_docs_spec: DO13 |
| DK128 | `docs/testing/in-game-checklist.md` | checklist GL-02: Glass is claimed to show a tooltip | KILLED (survived before) | check_docs_spec: DO16 |
| DK129 | `docs/testing/in-game-checklist.md` | checklist GL-02: a requirement pointer the PRD does not have | KILLED (survived before) | check_docs_spec: DO15 |

### Equivalent mutants (not in the catalog)

Each was applied with `tools/mutate.sh <file> <old> <new>` and SURVIVED, as expected:

| Mutant | Why it is equivalent |
| --- | --- |
| NM67, Init: `parts, playerRealm = realmParts, playerRealm or opts.playerRealm` (was in the catalog, removed after it survived) | Init's first line resets `playerRealm` to nil, so `playerRealm or opts.playerRealm` is always `opts.playerRealm`. Dropping that reset is NM44, which is killed |
| `surnameParts`: `trim(...)` -> `(...):match("^ ?(.-) ?$")` | after the separator collapse there is at most one space at each edge |
| `Client.Supported`: `IS_FOREVER or IS_RETAIL` -> `IS_FOREVER ~= IS_RETAIL` | both need `WOW_PROJECT_ID` to equal a different constant (18 and 1), so they are never both true |
| memo: `memoCount >= MEMO_SIZE` -> `memoCount == MEMO_SIZE` | the count never exceeds the cap |
| FromLink: `([^:]*)` -> `([^:]+)` | an empty name gives no key either way (`Key("")` and `Key(nil)` are both `nil, false`) |
| `joined`: `second == nil` -> `second == nil or second == ""` | `Key(name .. "-")` equals `Key(name)` in both forms, and Display reads both the same |
| `surnameParts`: `tidy:find(" ", 1, true)` -> `tidy:find("%s")` | only spaces remain after the collapse |

Not run, equivalent by reading: Client `realm == nil` versus `not realm`, and `r ~= ""`
versus `#r > 0`. (The `readable` / `realmParts` / `PlayerRealm` checks reordered to call
`type()` before the vetting were first listed here as equivalent. They are not: the fake env's
`type()` reports a secret's declared kind, so a secret number never reaches `canRead` and is
left unvetted. NM78, NM79 and CL25 below kill them.)

### Limit

Moving the memo lookup (`memoKey[s]`) before the readability check in `Names.Key` (NM82)
cannot be caught by a fake in Lua 5.1: a secret used as a table key is a raw operation no
sentinel can trap (DR-010), while the real client raises there. The vet-order rule catches it
from the source (`Names.Key` must reach `readable(s)` before any other use of `s`), and the
in-game checklist (TASK-021) still covers a real secret name.

## Mutants added by TASK-006

Util.rgb (U10-U13, `PlayerCodex/Core/Util.lua`), Format (FM, `PlayerCodex/Core/Format.lua`),
Icons (IC, `PlayerCodex/Core/Icons.lua`), the English plural forms of the four date phrases
(LP, `PlayerCodex/Locales/Locale.lua`), the media tools (MD01-MD18 `tools/png2tga.py`,
MD19-MD26 `tools/make-media.sh`, MD27 the TOC icon) and the spec helpers it adds (FX01-FX03
`spec/helpers/tga.lua`, FX04-FX05 `classes.lua`, FX06 `design.lua`, FX07-FX08 `svg.lua`).
They were run in four parallel `tools/mutate.sh --catalog spec/mutants.lua ...` groups (each
with its own copy and a passing baseline of 1533 tests). The summary is the full suite with
the mutant applied (successes / failures / errors, 0 pending). The killing tests were read
off a TAP run of the specs that cover the mutated file (the whole suite when none of them
failed); "+N more" counts the other failing tests of that run.

FM84 is not in the plan's catalog: the plan listed "an index moved before the vetting in
ClassColor" as a limit no fake can catch (a secret used as a table key is a raw operation,
DR-010). Format's three vetting functions (`known`, `Format.Details`' level,
`Format.ClassColor`) joined the vet-order rule of `spec/static_spec.lua`, which reads the
source for exactly that order, so the limit is closed and FM84 keeps it closed. FX07-FX08
cover `spec/helpers/svg.lua`, a small SVG reader shared by media_spec and make_media_spec.

| Mutant | Bug | After | Killed by |
| --- | --- | --- | --- |
| U10 | rgb: a string that is not six hex digits is converted (raises) | KILLED (1527 / 6 / 0) | util_spec: rgb is nil, without raising, for an empty string; util_spec: rgb is nil, without raising, for three digits; +4 more |
| U11 | rgb: the hex check is not anchored (eight digits pass) | KILLED (1530 / 3 / 0) | util_spec: rgb is nil, without raising, for a leading #; util_spec: rgb is nil, without raising, for eight digits; +1 more |
| U12 | rgb: red divided by 256 | KILLED (1523 / 10 / 0) | util_spec: rgb converts six hex digits to three numbers from 0 to 1; icons_spec: colours (Two-Tone Status) TextColor of neutral is DESIGN.md's lifted hue; +8 more |
| U13 | rgb: green read from the wrong digits | KILLED (1519 / 14 / 0) | util_spec: rgb converts six hex digits to three numbers from 0 to 1; icons_spec: colours (Two-Tone Status) TextColor of positive is DESIGN.md's lifted hue; +10 more |
| FM01 | Init: canRead is optional | KILLED (1530 / 3 / 0) | format_spec: Init refuses no canRead and then reads nothing; format_spec: Init refuses a canRead that is not a function and then reads nothing; +1 more |
| FM02 | Init: a failed Init keeps the previous configuration | KILLED (1530 / 3 / 0) | format_spec: Init drops the previous configuration on a failed Init; format_spec: Details leaves out the class without a names table, and a blank name; +1 more |
| FM03 | Init: a classColors that is not a table is kept (raises) | KILLED (1532 / 0 / 1) | format_spec: Init ignores class tables that are not tables |
| FM04 | Init: a classNames that is not a table is kept (raises) | KILLED (1532 / 0 / 1) | format_spec: Init ignores class tables that are not tables |
| FM05 | Init: class colours are copied (later changes to RAID_CLASS_COLORS are missed) | KILLED (1524 / 9 / 0) | format_spec: ClassColor reads the r, g, b fields, so a plain replacement table works; format_spec: ClassColor follows a later change to the injected table; +7 more |
| FM06 | Init: the date function is not kept | KILLED (1511 / 22 / 0) | format_spec: RelativeDate is "1 Nov" at 2419200 seconds; format_spec: RelativeDate is "25 Oct 2025" at 34560000 seconds; +20 more |
| FM07 | a day is 86401 seconds | KILLED (1515 / 18 / 0) | format_spec: RelativeDate is "1 day ago" at 86400 seconds; format_spec: RelativeDate is "2 days ago" at 172800 seconds; +16 more |
| FM08 | a day is 86399 seconds | KILLED (1525 / 8 / 0) | format_spec: RelativeDate is "today" at 86399 seconds; format_spec: RelativeDate is "6 days ago" at 604799 seconds; +6 more |
| FM09 | a week is 8 days | KILLED (1519 / 14 / 0) | format_spec: Init works unconfigured before any Init; format_spec: Init ignores a date that is not a function; +12 more |
| FM10 | the date from five weeks | KILLED (1529 / 4 / 0) | format_spec: RelativeDate is "1 Nov" at 2419200 seconds; format_spec: CompactAge is "1 Nov" at 2419200 seconds; +2 more |
| FM11 | infinity is a time | KILLED (1531 / 2 / 0) | format_spec: RelativeDate is nil for a timestamp that is infinity; format_spec: RelativeDate is nil for a now that is infinity |
| FM12 | minus infinity is a time | KILLED (1531 / 2 / 0) | format_spec: RelativeDate is nil for a timestamp that is minus infinity; format_spec: RelativeDate is nil for a now that is minus infinity |
| FM13 | elapsed days rounded up | KILLED (1523 / 10 / 0) | format_spec: RelativeDate is "today" at 1 seconds; format_spec: RelativeDate is "today" at 86399 seconds; +8 more |
| FM14 | today lasts two days | KILLED (1527 / 6 / 0) | format_spec: RelativeDate is "1 day ago" at 86400 seconds; format_spec: RelativeDate is "1 day ago" at 86401 seconds; +4 more |
| FM15 | seven days still count in days | KILLED (1528 / 5 / 0) | format_spec: RelativeDate is "1 week ago" at 604800 seconds; format_spec: RelativeDate is plural-aware; +3 more |
| FM16 | the date only after four weeks | KILLED (1529 / 4 / 0) | format_spec: RelativeDate is "1 Nov" at 2419200 seconds; format_spec: CompactAge is "1 Nov" at 2419200 seconds; +2 more |
| FM17 | never the date: weeks forever | KILLED (1528 / 5 / 0) | format_spec: RelativeDate is "1 Nov" at 2419200 seconds; format_spec: RelativeDate is "25 Oct 2025" at 34560000 seconds; +3 more |
| FM18 | weeks not rounded down | KILLED (1530 / 3 / 0) | format_spec: RelativeDate is "1 week ago" at 1209599 seconds; format_spec: RelativeDate is "3 weeks ago" at 2419199 seconds; +1 more |
| FM19 | RelativeDate: today not localized | KILLED (1532 / 1 / 0) | format_spec: RelativeDate localizes today |
| FM20 | RelativeDate: days not plural-aware | KILLED (1527 / 6 / 0) | format_spec: RelativeDate is "1 day ago" at 86400 seconds; format_spec: RelativeDate is "1 day ago" at 86401 seconds; +2 more |
| FM21 | RelativeDate: weeks not plural-aware | KILLED (1528 / 5 / 0) | format_spec: RelativeDate is "1 week ago" at 604800 seconds; format_spec: RelativeDate is "1 week ago" at 1209599 seconds; +1 more |
| FM22 | CompactAge: days not plural-aware | KILLED (1530 / 3 / 0) | format_spec: CompactAge is plural-aware |
| FM23 | CompactAge: weeks not plural-aware | KILLED (1530 / 3 / 0) | format_spec: CompactAge is plural-aware |
| FM24 | CompactAge: days in the long form | KILLED (1528 / 5 / 0) | format_spec: CompactAge is "1d ago" at 86400 seconds; format_spec: CompactAge is "6d ago" at 604799 seconds; +1 more |
| FM25 | CompactAge: today not localized | KILLED (1532 / 1 / 0) | format_spec: CompactAge localizes today |
| FM26 | Date: a bad timestamp reaches date (date(nil) is now) | KILLED (1531 / 2 / 0) | format_spec: Date is nil for a timestamp that is nil; format_spec: Date is nil for a timestamp that is NaN |
| FM27 | Date: date is called unprotected | KILLED (1526 / 1 / 6) | format_spec: Init drops the previous configuration on a failed Init; format_spec: Init works unconfigured before any Init; +5 more |
| FM28 | Date: a result that is not a table is indexed | KILLED (1532 / 1 / 0) | format_spec: Date is nil when date returns a number |
| FM29 | Date: month off by one | KILLED (1512 / 21 / 0) | format_spec: RelativeDate is "1 Nov" at 2419200 seconds; format_spec: RelativeDate is "25 Oct 2025" at 34560000 seconds; +19 more |
| FM30 | Date: May and June swapped | KILLED (1531 / 2 / 0) | format_spec: Date names month 5 May; format_spec: Date names month 6 Jun |
| FM31 | Date: the year is always shown | KILLED (1515 / 18 / 0) | format_spec: RelativeDate is "1 Nov" at 2419200 seconds; format_spec: CompactAge is "1 Nov" at 2419200 seconds; +16 more |
| FM32 | Date: the year is never shown | KILLED (1529 / 4 / 0) | format_spec: RelativeDate is "25 Oct 2025" at 34560000 seconds; format_spec: Date shows the year outside now's year, before and after it; +2 more |
| FM33 | Date: any known now hides the year | KILLED (1530 / 3 / 0) | format_spec: RelativeDate is "25 Oct 2025" at 34560000 seconds; format_spec: Date shows the year outside now's year, before and after it; +1 more |
| FM34 | Details: level 0 is a level | KILLED (1532 / 1 / 0) | format_spec: Details leaves out the level 0 |
| FM35 | Details: a fractional level is a level | KILLED (1531 / 2 / 0) | format_spec: Details leaves out the level 1.5; format_spec: Details leaves out the level infinity |
| FM36 | Details: the level's type is not checked (raises) | KILLED (1521 / 3 / 9) | format_spec: Init ignores class tables that are not tables; format_spec: Details with only {} reads ""; +10 more |
| FM37 | Details: the level is used unvetted | KILLED (1523 / 10 / 0) | format_spec: Init refuses nil and then reads nothing; format_spec: Init refuses a string and then reads nothing; +8 more |
| FM38 | Details: the level label is not localized | KILLED (1530 / 3 / 0) | format_spec: Details localizes the level, positional placeholders included |
| FM39 | Details: the race is left out | KILLED (1497 / 36 / 0) | format_spec: Init drops the previous configuration on a failed Init; format_spec: Details gives level, race, localized class and the guild, in order (acceptance); +34 more |
| FM40 | Details: the class token instead of its name | KILLED (1505 / 28 / 0) | format_spec: Init drops the previous configuration on a failed Init; format_spec: Init ignores class tables that are not tables; +26 more |
| FM41 | Details: a blank class name is shown | KILLED (1532 / 1 / 0) | format_spec: Details leaves out the class without a names table, and a blank name |
| FM42 | Details: no class names injected (raises) | KILLED (1531 / 1 / 1) | format_spec: Init ignores class tables that are not tables; format_spec: Details leaves out the class without a names table, and a blank name |
| FM43 | Details: class before race | KILLED (1514 / 19 / 0) | format_spec: Init drops the previous configuration on a failed Init; format_spec: Details gives level, race, localized class and the guild, in order (acceptance); +17 more |
| FM44 | Details: the guild without angle brackets | KILLED (1507 / 26 / 0) | format_spec: Init drops the previous configuration on a failed Init; format_spec: Details gives level, race, localized class and the guild, in order (acceptance); +24 more |
| FM45 | Details: a hyphen instead of the middle dot | KILLED (1508 / 25 / 0) | format_spec: Init drops the previous configuration on a failed Init; format_spec: Details gives level, race, localized class and the guild, in order (acceptance); +23 more |
| FM46 | Details: level, race and class split by dots | KILLED (1504 / 29 / 0) | format_spec: Init drops the previous configuration on a failed Init; format_spec: Details gives level, race, localized class and the guild, in order (acceptance); +27 more |
| FM47 | Details: an empty head still takes a part | KILLED (1532 / 1 / 0) | format_spec: Details with only {guild} reads "<Iron Horde>" |
| FM48 | Details: the guild is left out | KILLED (1507 / 26 / 0) | format_spec: Init drops the previous configuration on a failed Init; format_spec: Details gives level, race, localized class and the guild, in order (acceptance); +24 more |
| FM49 | known: an unreadable field is used | KILLED (1520 / 13 / 0) | format_spec: Init refuses nil and then reads nothing; format_spec: Init refuses a string and then reads nothing; +11 more |
| FM50 | known: not trimmed, any type kept | KILLED (1526 / 7 / 0) | format_spec: Details leaves out a race or guild that is spaces; format_spec: Details leaves out a race or guild that is a tab; +5 more |
| FM51 | known: a blank field is known | KILLED (1529 / 4 / 0) | format_spec: Details leaves out a race or guild that is empty; format_spec: Details leaves out a race or guild that is spaces; +2 more |
| FM52 | Details: a note that is not a table is indexed (raises) | KILLED (1531 / 2 / 0) | format_spec: Details is empty for a note that is nil; format_spec: Details is empty for a note that is a number |
| FM53 | ClassColor: the class file is used unvetted | KILLED (1531 / 2 / 0) | format_spec: ClassColor is white for an unreadable class, vetting it first; static_spec: Format.ClassColor vets classFile with canRead before any other use |
| FM54 | ClassColor: any number is a channel | KILLED (1530 / 3 / 0) | format_spec: ClassColor is white for a 0-255 channel; format_spec: ClassColor is white for a negative channel; +1 more |
| FM55 | ClassColor: only red is checked | KILLED (1530 / 3 / 0) | format_spec: ClassColor is white for a non-number channel; format_spec: ClassColor is white for a negative channel; +1 more |
| FM56 | ClassColor: gold instead of white for an unknown class | KILLED (1512 / 21 / 0) | format_spec: Init refuses nil and then reads nothing; format_spec: Init refuses a string and then reads nothing; +19 more |
| FM57 | ClassColor: no colours injected (raises) | KILLED (1531 / 0 / 2) | format_spec: Init ignores class tables that are not tables; format_spec: ClassColor is white without a colour table |
| FM58 | Colors: Source Ink takes Placeholder Ink's value | KILLED (1531 / 2 / 0) | format_spec: Colors SourceInk matches DESIGN.md's source-ink; format_spec: Colors keeps Source Ink and Placeholder Ink distinct |
| FM59 | Colors: Warm Muted one unit off | KILLED (1532 / 1 / 0) | format_spec: Colors WarmMuted matches DESIGN.md's muted-warm |
| FM60 | Colors: Preview Ink is Warm Muted | KILLED (1532 / 1 / 0) | format_spec: Colors PreviewInk matches DESIGN.md's preview-ink |
| FM61 | Colors: green and blue swapped | KILLED (1529 / 4 / 0) | format_spec: Colors PreviewInk matches DESIGN.md's preview-ink; format_spec: Colors SourceInk matches DESIGN.md's source-ink; +2 more |
| FM62 | Truncate: zero lines or width accepted | KILLED (1531 / 2 / 0) | format_spec: Truncate is nil for maxLines 0; format_spec: Truncate is nil for width 0 |
| FM63 | Truncate: a fractional count accepted | KILLED (1529 / 4 / 0) | format_spec: Truncate is nil for maxLines 1.5; format_spec: Truncate is nil for width 1.5; +2 more |
| FM64 | Truncate: the text is not trimmed | KILLED (1529 / 4 / 0) | format_spec: Truncate cuts "a\; format_spec: Truncate cuts "   indented" at 1 lines of 11 to "indented"; +2 more |
| FM65 | Truncate: a newline never ends the kept lines | KILLED (1529 / 4 / 0) | format_spec: Truncate cuts "a\; format_spec: Truncate cuts "a\; +2 more |
| FM66 | Truncate: an empty kept line loses its newline | KILLED (1532 / 1 / 0) | format_spec: Truncate cuts "a\ |
| FM67 | Truncate: an exact fit wraps | KILLED (1525 / 8 / 0) | format_spec: Truncate cuts "aaa bbb" at 1 lines of 7 to "aaa bbb"; format_spec: Truncate cuts "aaa bbb ccc" at 2 lines of 7 to "aaa bbb ccc"; +6 more |
| FM68 | Truncate: the spaces between words take no room | KILLED (1529 / 4 / 0) | format_spec: Truncate cuts "aaa bbb ccc" at 1 lines of 7 to "aaa bb…"; format_spec: Truncate cuts "one two three four five six seven eight" at 2 lines of 10 to "one two three fou…"; +2 more |
| FM69 | Truncate: a moved word starts no new line | KILLED (1527 / 6 / 0) | format_spec: Truncate cuts "aaa bbb ccc" at 2 lines of 3 to "aaa bb…"; format_spec: Truncate cuts "one two three four five six seven eight" at 2 lines of 10 to "one two three fou…"; +4 more |
| FM70 | Truncate: a moved word past the last line is kept | KILLED (1521 / 12 / 0) | format_spec: Truncate cuts "aaa bbb" at 1 lines of 6 to "aaa…"; format_spec: Truncate cuts "aaa bbb ccc" at 1 lines of 7 to "aaa bb…"; +10 more |
| FM71 | Truncate: a long word is never split | KILLED (1523 / 10 / 0) | format_spec: Truncate cuts "abcdef" at 1 lines of 5 to "abcd…"; format_spec: Truncate cuts "abcdefghij" at 1 lines of 4 to "abc…"; +8 more |
| FM72 | Truncate: a split piece one character short | KILLED (1532 / 1 / 0) | format_spec: Truncate cuts "abcdefghij" at 2 lines of 4 to "abcdefg…" |
| FM73 | Truncate: a split piece past the last line is kept | KILLED (1523 / 10 / 0) | format_spec: Truncate cuts "abcdef" at 1 lines of 5 to "abcd…"; format_spec: Truncate cuts "abcdefghij" at 1 lines of 4 to "abc…"; +8 more |
| FM74 | Truncate: a moved word keeps the old line start | KILLED (1527 / 6 / 0) | format_spec: Truncate cuts "aaa bbb ccc" at 2 lines of 3 to "aaa bb…"; format_spec: Truncate cuts "one two three four five six seven eight" at 2 lines of 10 to "one two three fou…"; +4 more |
| FM75 | Truncate: a full last line keeps all its characters (the ellipsis wraps) | KILLED (1516 / 17 / 0) | format_spec: Truncate cuts "abcdef" at 1 lines of 5 to "abcd…"; format_spec: Truncate cuts "aaa bbb ccc" at 1 lines of 7 to "aaa bb…"; +15 more |
| FM76 | Truncate: three dots instead of the ellipsis character | KILLED (1508 / 25 / 0) | format_spec: Truncate cuts "abcdef" at 1 lines of 5 to "abcd…"; format_spec: Truncate cuts "aaa bbb" at 1 lines of 6 to "aaa…"; +23 more |
| FM77 | Truncate: a cut text reports false | KILLED (1507 / 26 / 0) | format_spec: Truncate cuts "abcdef" at 1 lines of 5 to "abcd…"; format_spec: Truncate cuts "aaa bbb" at 1 lines of 6 to "aaa…"; +24 more |
| FM78 | Truncate: a fitting text reports nil, not false | KILLED (1513 / 20 / 0) | format_spec: Init works unconfigured before any Init; format_spec: Truncate cuts "" at 1 lines of 5 to ""; +18 more |
| FM79 | Truncate: width in bytes, not characters | KILLED (1528 / 5 / 0) | format_spec: Truncate cuts "héllo wörld" at 1 lines of 11 to "héllo wörld"; format_spec: Truncate cuts "Тралл молотрок" at 1 lines of 8 to "Тралл…"; +3 more |
| FM80 | Truncate: a cut splits a UTF-8 character | KILLED (1531 / 2 / 0) | format_spec: Truncate cuts "ÄÄÄÄÄÄ" at 1 lines of 4 to "ÄÄÄ…"; format_spec: Truncate cuts "玩家名字很长" at 1 lines of 4 to "玩家名…" |
| FM81 | Truncate: the last paragraph is never counted | KILLED (1509 / 24 / 0) | format_spec: Truncate cuts "abcdef" at 1 lines of 5 to "abcd…"; format_spec: Truncate cuts "aaa bbb" at 1 lines of 6 to "aaa…"; +22 more |
| FM82 | Truncate: runs of spaces are not counted | KILLED (1526 / 7 / 0) | format_spec: Truncate cuts "aaa bbb" at 1 lines of 6 to "aaa…"; format_spec: Truncate cuts "aaa bbb ccc" at 1 lines of 7 to "aaa bb…"; +5 more |
| FM83 | Truncate: spaces left before the ellipsis | KILLED (1532 / 1 / 0) | format_spec: Truncate cuts "a b c d e f" at 2 lines of 3 to "a b c…" |
| FM84 | ClassColor: the colour table is indexed before the class file is vetted | KILLED (1532 / 1 / 0) | static_spec: Format.ClassColor vets classFile with canRead before any other use |
| IC01 | MARKER without its hyphen | KILLED (1528 / 5 / 0) | icons_spec: paths MARKER is the shared path prefix of chat-decoration.md; icons_spec: paths the positive status has its icon path, starting with MARKER; +3 more |
| IC02 | MARKER is the Media folder (the logo matches too) | KILLED (1526 / 7 / 0) | icons_spec: paths MARKER is the shared path prefix of chat-decoration.md; icons_spec: paths the positive status has its icon path, starting with MARKER; +5 more |
| IC03 | the positive path names no shipped file | KILLED (1531 / 2 / 0) | icons_spec: paths the positive status has its icon path, starting with MARKER; media_spec: has a file for every Icons path |
| IC04 | neutral and negative paths swapped | KILLED (1530 / 3 / 0) | icons_spec: paths the neutral status has its icon path, starting with MARKER; icons_spec: paths the negative status has its icon path, starting with MARKER; +1 more |
| IC05 | LOGO names no shipped file | KILLED (1531 / 2 / 0) | icons_spec: paths LOGO is the codex logo and does not hold MARKER; media_spec: has a file for every Icons path |
| IC06 | STATUSES out of display order | KILLED (1532 / 1 / 0) | icons_spec: paths STATUSES lists the three in display order |
| IC07 | tooltip size 12 | KILLED (1527 / 6 / 0) | icons_spec: SIZES are the six sizes; icons_spec: SIZES match DESIGN.md's Status Icon Button sizes; +4 more |
| IC08 | chat size follows no font (12) | KILLED (1524 / 9 / 0) | icons_spec: SIZES are the six sizes; icons_spec: SIZES match DESIGN.md's Status Icon Button sizes; +7 more |
| IC09 | Texture takes any size | KILLED (1519 / 14 / 0) | icons_spec: Texture refuses the size 12 (the chat font height is 0, not 12); icons_spec: Texture refuses the size 14; +12 more |
| IC10 | Texture takes no size (empty whitelist) | KILLED (1507 / 21 / 5) | icons_spec: Texture is \|T<path>:28\|t for positive; icons_spec: Texture is \|T<path>:22\|t for positive; +23 more |
| IC11 | Texture formats an unknown status (raises) | KILLED (1529 / 4 / 0) | icons_spec: Texture is nil for the unknown status bogus at a valid size; icons_spec: Texture is nil for the unknown status nil at a valid size; +2 more |
| IC12 | Texture writes height and width | KILLED (1510 / 23 / 0) | icons_spec: Texture is \|T<path>:28\|t for positive; icons_spec: Texture is \|T<path>:22\|t for positive; +21 more |
| IC13 | ChatString at the row size | KILLED (1530 / 3 / 0) | icons_spec: ChatString holds MARKER and ends with :0\|t for positive; icons_spec: ChatString holds MARKER and ends with :0\|t for neutral; +1 more |
| IC14 | negative text in the fill hue (Two-Tone Status) | KILLED (1530 / 3 / 0) | icons_spec: colours (Two-Tone Status) TextColor of negative is DESIGN.md's lifted hue; icons_spec: colours (Two-Tone Status) the text hue of negative is never its fill hue, and is lighter; +1 more |
| IC15 | neutral text one unit off | KILLED (1532 / 1 / 0) | icons_spec: colours (Two-Tone Status) TextColor of neutral is DESIGN.md's lifted hue |
| IC16 | positive fill is the lifted hue | KILLED (1530 / 3 / 0) | icons_spec: colours (Two-Tone Status) FillColor of positive is DESIGN.md's icon fill hue; icons_spec: colours (Two-Tone Status) the text hue of positive is never its fill hue, and is lighter; +1 more |
| IC17 | FillColor gives the text hues | KILLED (1523 / 10 / 0) | icons_spec: colours (Two-Tone Status) FillColor of positive is DESIGN.md's icon fill hue; icons_spec: colours (Two-Tone Status) the text hue of positive is never its fill hue, and is lighter; +8 more |
| IC18 | colours: green and blue swapped | KILLED (1523 / 10 / 0) | icons_spec: colours (Two-Tone Status) TextColor of positive is DESIGN.md's lifted hue; icons_spec: colours (Two-Tone Status) FillColor of positive is DESIGN.md's icon fill hue; +8 more |
| IC19 | colours of an unknown status (raises) | KILLED (1529 / 3 / 1) | icons_spec: colours (Two-Tone Status) both are nil, without raising, for bogus; icons_spec: colours (Two-Tone Status) both are nil, without raising, for nil; +2 more |
| IC20 | Path: an unknown status gets the neutral icon | KILLED (1527 / 6 / 0) | icons_spec: paths Path is nil for a capitalised status; icons_spec: paths Path is nil for an empty string; +4 more |
| LP01 | English: one day reads "1 days ago" | KILLED (1530 / 3 / 0) | format_spec: RelativeDate is "1 day ago" at 86400 seconds; format_spec: RelativeDate is "1 day ago" at 86401 seconds; +1 more |
| LP02 | English: one week reads "1 weeks ago" | KILLED (1531 / 2 / 0) | format_spec: RelativeDate is "1 week ago" at 604800 seconds; format_spec: RelativeDate is "1 week ago" at 1209599 seconds |
| LP03 | no English forms for the compact days | KILLED (1532 / 1 / 0) | locale_keys_spec: have an ENGLISH_PLURALS entry for every plural key |
| LP04 | no English forms for the compact weeks | KILLED (1532 / 1 / 0) | locale_keys_spec: have an ENGLISH_PLURALS entry for every plural key |
| MD01 | Sub filter adds the pixel above | KILLED (1527 / 6 / 0) | png2tga_spec: decoding decodes the RGBA sub filter exactly; png2tga_spec: decoding decodes the RGBA up filter exactly; +4 more |
| MD02 | Up filter adds the upper-left byte | KILLED (1531 / 2 / 0) | png2tga_spec: decoding decodes the RGBA up filter exactly; make_media_spec: with the real rsvg-convert rebuilds the committed media byte for byte |
| MD03 | Average filter rounds up | KILLED (1531 / 2 / 0) | png2tga_spec: decoding decodes the RGBA avg filter exactly; make_media_spec: with the real rsvg-convert rebuilds the committed media byte for byte |
| MD04 | Paeth: a tie of left and upper-left goes to upper-left | KILLED (1531 / 2 / 0) | png2tga_spec: decoding decodes the RGBA paeth filter exactly; make_media_spec: with the real rsvg-convert rebuilds the committed media byte for byte |
| MD05 | Paeth: a tie of above and upper-left goes to upper-left | KILLED (1531 / 2 / 0) | png2tga_spec: decoding decodes the RGBA paeth filter exactly; make_media_spec: with the real rsvg-convert rebuilds the committed media byte for byte |
| MD06 | the upper-left byte is always 0 | KILLED (1530 / 3 / 0) | png2tga_spec: decoding decodes the RGBA paeth filter exactly; png2tga_spec: decoding decodes RGB with alpha 255; +1 more |
| MD07 | the previous row is never updated | KILLED (1528 / 5 / 0) | png2tga_spec: decoding decodes the RGBA up filter exactly; png2tga_spec: decoding decodes the RGBA avg filter exactly; +3 more |
| MD08 | RGB input gets alpha 0 | KILLED (1531 / 2 / 0) | png2tga_spec: decoding decodes RGB with alpha 255; make_media_spec: with the real rsvg-convert rebuilds the committed media byte for byte |
| MD09 | pixels written RGBA, not BGRA | KILLED (1526 / 7 / 0) | png2tga_spec: decoding decodes the RGBA none filter exactly; png2tga_spec: decoding decodes the RGBA sub filter exactly; +5 more |
| MD10 | bottom-left origin in the descriptor | KILLED (1527 / 6 / 0) | png2tga_spec: decoding decodes the RGBA none filter exactly; png2tga_spec: decoding decodes the RGBA sub filter exactly; +4 more |
| MD11 | width and height swapped in the header | KILLED (1527 / 6 / 0) | png2tga_spec: decoding decodes the RGBA none filter exactly; png2tga_spec: decoding decodes the RGBA sub filter exactly; +4 more |
| MD12 | only the first IDAT chunk is read | KILLED (1530 / 3 / 0) | png2tga_spec: decoding reads image data split over several IDAT chunks; make_media_spec: with the real rsvg-convert rebuilds byte-identical media; +1 more |
| MD13 | an interlaced PNG is decoded as plain rows | KILLED (1532 / 1 / 0) | png2tga_spec: refusals refuses an interlaced image |
| MD14 | the bit depth is not checked | KILLED (1532 / 1 / 0) | png2tga_spec: refusals refuses a 16-bit image |
| MD15 | filter type 5 is accepted (as None) | KILLED (1532 / 1 / 0) | png2tga_spec: refusals refuses a bad filter type |
| MD16 | the PNG signature is not checked | KILLED (1532 / 1 / 0) | png2tga_spec: refusals refuses a file that is not a PNG |
| MD17 | bad usage exits 1 | KILLED (1532 / 1 / 0) | png2tga_spec: refusals exits 2 with its usage for bad arguments |
| MD18 | the decoded size is not checked | KILLED (1532 / 1 / 0) | png2tga_spec: refusals refuses image data with more rows than the header says |
| MD19 | rendered at 32x32 | KILLED (1531 / 2 / 0) | make_media_spec: asks rsvg-convert for a 64x64 PNG of each source; make_media_spec: with the real rsvg-convert rebuilds the committed media byte for byte |
| MD20 | no rsvg-convert check (exit 127, not 2) | KILLED (1532 / 1 / 0) | make_media_spec: stops with exit 2 and changes nothing without rsvg-convert |
| MD21 | a missing source is not reported | KILLED (1532 / 1 / 0) | make_media_spec: names a missing source and changes nothing |
| MD22 | the logo is not copied | KILLED (1530 / 3 / 0) | make_media_spec: writes exactly the four TGAs, each png2tga's output for rsvg's PNG; make_media_spec: with the real rsvg-convert rebuilds byte-identical media; +1 more |
| MD23 | the logo wrapper shows no image | KILLED (1531 / 2 / 0) | make_media_spec: shows the whole codex icon at 64x64 through the wrapper; make_media_spec: with the real rsvg-convert rebuilds the committed media byte for byte |
| MD24 | a failing step does not stop the script | KILLED (1532 / 1 / 0) | make_media_spec: changes nothing when a render fails |
| MD25 | the output dir is not created | KILLED (1528 / 5 / 0) | make_media_spec: writes exactly the four TGAs, each png2tga's output for rsvg's PNG; make_media_spec: asks rsvg-convert for a 64x64 PNG of each source; +3 more |
| MD26 | the PNG format is not asked for | KILLED (1532 / 1 / 0) | make_media_spec: asks rsvg-convert for a 64x64 PNG of each source |
| MD27 | the TOC icon is the stock book again | KILLED (1532 / 1 / 0) | sanity_spec: names the shipped logo as its icon |
| FX01 | tga: pixels read without skipping the ID field | KILLED (1532 / 1 / 0) | tga_spec: reads pixels as r, g, b, a past the ID field, top-left first |
| FX02 | tga: pixel channels read as RGBA | KILLED (1518 / 15 / 0) | media_spec: positive: the shipped fill matches Icons.FillColor; media_spec: neutral: the glyph crosses the centre in its colour; +13 more |
| FX03 | tga: width read big-endian | KILLED (1488 / 0 / 45) | media_spec: Logo.tga is uncompressed true colour, 64x64, 32 bits, 8 alpha bits, top-left origin; media_spec: Logo.tga holds nothing but the pixels; +43 more |
| FX04 | classes: the warrior colour is off | KILLED (1530 / 3 / 0) | format_spec: ClassColor gives WARRIOR its RAID_CLASS_COLORS colour; classes_spec: WARRIOR has DESIGN.md's colour and ColorMixin's shape; +1 more |
| FX05 | classes: colorStr without its alpha byte | KILLED (1524 / 9 / 0) | classes_spec: WARRIOR has DESIGN.md's colour and ColorMixin's shape; classes_spec: PALADIN has DESIGN.md's colour and ColorMixin's shape; +7 more |
| FX06 | design: a missing token reads as nil | KILLED (1532 / 1 / 0) | design_spec: raises for a missing colour token, naming it |
| FX07 | svg: comments are not stripped | KILLED (1532 / 1 / 0) | svg_spec: ignores comments, closing tags and elements inside comments |
| FX08 | svg: namespaced attribute names are not read | KILLED (1531 / 2 / 0) | svg_spec: reads namespaced attribute names; make_media_spec: shows the whole codex icon at 64x64 through the wrapper |

### The real rsvg-convert specs

`spec/tools/make_media_spec.lua` rebuilds the media with the real rsvg-convert, twice
(byte-identical) and against the committed TGAs (byte for byte), when rsvg-convert is
installed; elsewhere (CI, TASK-022) both are pending. They add kills for the png2tga and
make-media mutants on this machine (MD02-MD05, MD08, MD12, MD19, MD22, MD23), but no mutant
depends on them: every one is also killed by the stub-rsvg specs or the ffmpeg-made PNG
fixtures of `spec/tools/png2tga_spec.lua`, so the catalog stays 147 / 147 without librsvg.

### Fresh probes of the plan's self-review

Applied as an ad hoc catalog (one baseline); each was KILLED unless noted.

| Probe | Result | Killed by / why |
| --- | --- | --- |
| ageOf: `floor(now / DAY) - floor(ts / DAY)` (UTC calendar days) | KILLED (1525 / 8 / 0) | format_spec: RelativeDate is "today" at 86399 seconds (12:00:01 the day before); RelativeDate is "6 days ago" at 604799 seconds; +6 more |
| ageOf: the weeks branch checked before the days branch | SURVIVED, equivalent | the two branches test `days >= 7` and `days < 7`: they never overlap, so their order cannot matter |
| Date: `n.year <= t.year` | KILLED (1532 / 1 / 0) | format_spec: Date shows the year outside now's year, before and after it (ts in 2027) |
| Details: `level > 1` | KILLED (1532 / 1 / 0) | format_spec: Details shows the levels 1 and 80 |
| Details: `table.concat(parts, " " .. DOT)` | KILLED (1508 / 25 / 0) | format_spec: Details acceptance and the 16 combinations |
| Truncate: `cut = parStart + stop - 1` | KILLED (1531 / 2 / 0) | format_spec: a Truncate corpus row with newlines; Truncate cuts a long comment to the line cap with an ellipsis (acceptance) |
| charsEnd: `for _ = 1, n - 1` | KILLED (1519 / 14 / 0) | format_spec: Truncate corpus rows and the generated-input properties |
| ClassColor: `v < 1` | KILLED (1529 / 4 / 0) | format_spec: ClassColor gives ROGUE and DRUID their colours (a channel of exactly 1); ClassColor follows a later change to the injected table; +1 more |
| Util.rgb: `"^%x+$"` | KILLED (1531 / 2 / 0) | util_spec: rgb is nil for three digits and for eight digits |
| png2tga: left neighbour from `x > bpp` | KILLED (1528 / 5 / 0) | png2tga_spec: decodes the RGBA sub/avg/paeth filters exactly |
| png2tga: Paeth without `& 0xFF` | KILLED (1524 / 9 / 0) | png2tga_spec: decodes the RGBA paeth filter exactly; decodes RGB with alpha 255 (a byte over 255 raises); +7 more |
| make-media: copy each TGA right after its render (not atomic) | KILLED (1532 / 1 / 0) | make_media_spec: changes nothing when a render fails |
| tga helper: `(x * t.height + y)` | KILLED (1519 / 14 / 0) | tga_spec: reads pixels past the ID field, top-left first; media_spec pixel probes |
| classes helper: `a = 0` | KILLED (1524 / 9 / 0) | classes_spec: each class has ColorMixin's shape |

### Equivalent mutants (not in the catalog)

Each was applied in the same ad hoc catalog and SURVIVED (1533 / 0 / 0), as expected:

| Mutant | Why it is equivalent |
| --- | --- |
| Icons.Texture: `"\|T%s:%s\|t"` for `"\|T%s:%d\|t"` | Texture formats only the whole sizes of the whitelist, which `%s` and `%d` write alike |
| ageOf: `days <= 0` for `days < 1` (and `days <= 6` for `days < WEEK_DAYS`, by the same reading) | `days` is a whole number (`floor`) |
| Truncate cutAt: `col == width` for `col >= width` | a line never holds more than `width` characters |
| Truncate charsEnd: `s:byte(i) <= 192` for `< 192` (and `> 127` for `>= 128`, by reading) | byte 0xC0 never occurs in valid UTF-8, and WoW edit boxes produce valid UTF-8 |
| png2tga Paeth: prefer the byte above to the left one on a tie | `pa == pb` implies `a == b` or `pc == 0 < pa`, so the chosen value is the same |
| png2tga: no `break` at IEND | nothing follows IEND in a valid PNG |
| make-media: `python3` without `-I` | isolation is a safety measure; the output is the same |
| make-media: no `/opt/homebrew/bin` PATH prefix | the test environment already has it on PATH; a convenience for interactive runs |

Removed while prototyping, so not in the code (equivalent by reading): `n == n` in `finite`
(NaN fails both comparisons), clamping `now - ts` at 0 (negative days are below 1), a
`type(classFile) == "string"` check in ClassColor (a non-string key finds nothing), a type
check on `opts.date` (`pcall` catches calling a non-function), `finite` in `whole` (`inf % 1`
is NaN), and `cp` vs `mv` out of make-media's temp dir.

## Every mutant, after TASK-024

| Mutant | Result | Busted summary | Bug |
| --- | --- | --- | --- |
| G01 | KILLED | 431 successes / 7 failures / 0 errors / 0 pending | unknown state no longer locks (fail-open) |
| G02 | KILLED | 436 successes / 2 failures / 0 errors / 0 pending | missing API reads as inactive |
| G03 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | query error reads as inactive |
| G04 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | drop CanRead on restriction result |
| G05 | KILLED | 429 successes / 9 failures / 0 errors / 0 pending | Combat locks chat |
| G06 | KILLED | 431 successes / 5 failures / 2 errors / 0 pending | no deferral: sync refresh during dispatch |
| G07 | KILLED | 435 successes / 3 failures / 0 errors / 0 pending | no provisional lock on state-changed |
| G08 | KILLED | 436 successes / 2 failures / 0 errors / 0 pending | deferred re-check never clears pending |
| G09 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | pending set before After (stuck if After throws) |
| G10 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | no coalescing of re-checks |
| G11 | KILLED | 437 successes / 1 failure / 1 error / 0 pending | ring cap 21 |
| G12 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | ring evicts newest |
| G13 | KILLED | 436 successes / 2 failures / 0 errors / 0 pending | CanRead asks issecretvalue first |
| G14 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | canaccessvalue raising => readable |
| G15 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | no-API CanRead => unreadable |
| G16 | KILLED | 436 successes / 2 failures / 0 errors / 0 pending | CanReadAll skips first arg |
| G17 | KILLED | 433 successes / 5 failures / 5 errors / 0 pending | function fallback gets no args |
| G18 | KILLED | 435 successes / 3 failures / 3 errors / 0 pending | value fallback returns only first value |
| G19 | KILLED | 437 successes / 1 failure / 1 error / 0 pending | value fallback drops n (trailing nils) |
| G20 | KILLED | 437 successes / 1 failure / 1 error / 0 pending | busy flag never set (re-entry clobbers slot) |
| G21 | KILLED | 437 successes / 1 failure / 1 error / 0 pending | busy stuck after fn-fallback failure (allocates forever) |
| G22 | KILLED | 436 successes / 2 failures / 2 errors / 0 pending | busy stuck after value-fallback failure |
| G23 | KILLED | 436 successes / 2 failures / 2 errors / 0 pending | re-entrant path: fallback gets no args |
| G24 | KILLED | 437 successes / 1 failure / 1 error / 0 pending | re-entrant path: value fallback dropped |
| G25 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | OnChange notifies on every refresh |
| G26 | KILLED | 436 successes / 1 failure / 1 error / 0 pending | OnChange ignores active-list changes |
| G27 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | notified never updated |
| G28 | KILLED | 437 successes / 1 failure / 1 error / 0 pending | subscriber not wrapped in Safe |
| G29 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | subscriber gets internal list (no copy) |
| G30 | KILLED | 438 successes / 0 failures / 1 error / 0 pending | OnChange accepts non-functions |
| G31 | KILLED | 421 successes / 17 failures / 0 errors / 0 pending | Start does not refresh |
| G32 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | unlocked before first refresh |
| G33 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | Start not idempotent |
| G34 | KILLED | 436 successes / 2 failures / 0 errors / 0 pending | RegisterEvent unprotected |
| G35 | KILLED | 434 successes / 4 failures / 0 errors / 0 pending | ZONE_CHANGED_NEW_AREA not registered |
| G36 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | notes uncapped |
| G37 | KILLED | 435 successes / 3 failures / 0 errors / 0 pending | error message: drop CanRead |
| G38 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | DebugReport shown(): drop CanRead |
| G39 | KILLED | 436 successes / 2 failures / 0 errors / 0 pending | DebugReport readable(): drop CanReadAll |
| G40 | KILLED | 435 successes / 3 failures / 0 errors / 0 pending | report omits Combat |
| G41 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | report clock format broken |
| G42 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | report shows [C] stack line |
| G43 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | Record dedupe removed |
| L01 | KILLED | 436 successes / 2 failures / 0 errors / 0 pending | ru few includes 5 |
| L02 | KILLED | 436 successes / 2 failures / 0 errors / 0 pending | ru few includes 14 |
| L03 | KILLED | 435 successes / 3 failures / 0 errors / 0 pending | ru 11 is one |
| L04 | KILLED | 436 successes / 2 failures / 0 errors / 0 pending | fr/pt 0 is other |
| L05 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | ptBR uses English rule |
| L06 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | koKR uses one/other rule |
| L07 | KILLED | 435 successes / 3 failures / 0 errors / 0 pending | default rule: 0 is one |
| L08 | KILLED | 433 successes / 5 failures / 0 errors / 0 pending | plural prefers other |
| L09 | KILLED | 436 successes / 2 failures / 0 errors / 0 pending | English fallback always other |
| L10 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | plural fallback shows @@ context |
| L11 | KILLED | 436 successes / 2 failures / 0 errors / 0 pending | L[] shows @@ context |
| L12 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | empty translation used |
| L13 | KILLED | 435 successes / 3 failures / 0 errors / 0 pending | positional index ignored |
| L14 | KILLED | 435 successes / 0 failures / 3 errors / 0 pending | positional path never taken |
| L15 | KILLED | 437 successes / 0 failures / 1 error / 0 pending | %d with grouped string count |
| L16 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | %% emitted twice on positional path |
| L17 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | register ignores client code (esMX) |
| L18 | KILLED | 435 successes / 3 failures / 0 errors / 0 pending | esMX not mapped to es |
| L19 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | number truncates |
| L20 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | positional drops width/precision |
| L21 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | plural count not grouped |
| L22 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | GetLocale error string kept as client code |
| L23 | KILLED | 436 successes / 2 failures / 0 errors / 0 pending | number drops sign |
| U01 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | fold: sharp s folded |
| U02 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | fold: multiplication sign folded |
| U03 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | fold: Cyrillic Џ boundary |
| U04 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | fold: Cyrillic П boundary |
| U05 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | fold: Р–Я offset |
| U06 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | fold: lowercase а–п corrupted |
| U07 | KILLED | 436 successes / 2 failures / 0 errors / 0 pending | fold: Cyrillic lead byte skipped |
| U08 | KILLED | 436 successes / 2 failures / 0 errors / 0 pending | fold: Ѐ–Џ offset |
| U09 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | trim keeps trailing space |
| B01 | KILLED | 435 successes / 3 failures / 0 errors / 0 pending | zip check: png/jpg allowed |
| B02 | KILLED | 435 successes / 3 failures / 0 errors / 0 pending | zip check: ttf/otf/woff allowed |
| B03 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | zip check: design/ allowed |
| B04 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | zip check: mockups allowed |
| B05 | KILLED | 436 successes / 2 failures / 0 errors / 0 pending | zip check: extra TOCs allowed |
| B06 | KILLED | 436 successes / 2 failures / 0 errors / 0 pending | zip check: case-sensitive |
| B07 | KILLED | 418 successes / 20 failures / 0 errors / 0 pending | bad zip not removed |
| B08 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | .DS_Store not stripped |
| B09 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | symlinks packaged |
| B10 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | pre-mkdir dist-in-addon check removed |
| B11 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | staging dir left behind |
| B12 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | missing Version accepted |
| B13 | KILLED | 418 successes / 20 failures / 0 errors / 0 pending | verification never fails |
| D01 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | symlinked source accepted |
| D02 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | symlink inside source accepted |
| D03 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | non-addon folder accepted |
| D04 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | plain TOC accepted |
| D05 | KILLED | 436 successes / 2 failures / 0 errors / 0 pending | symlinked target accepted |
| D06 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | rsync ships .DS_Store |
| D07 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | rsync without --delete |
| D08 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | dry-run writes |
| D09 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | targets validated per-root while writing (partial deploy) |
| D10 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | extra args accepted |
| D11 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | dry-run lists .DS_Store |
| D12 | KILLED | 436 successes / 2 failures / 0 errors / 0 pending | _retail_ never deployed |
| G44 | KILLED | 436 successes / 2 failures / 0 errors / 0 pending | Guard frame leaks as a global |
| G45 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | one failing RegisterEvent aborts the rest |
| G46 | KILLED | 434 successes / 4 failures / 0 errors / 0 pending | Map restriction ignored |
| H01 | KILLED | 433 successes / 5 failures / 1 error / 0 pending | the ring check never resets between tests |
| H02 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | the global empty-ring hook is not installed |
| F01 | KILLED | 437 successes / 0 failures / 1 error / 0 pending | restriction queries answer during the state-changed dispatch |
| F02 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | sender name filters run on an unreadable name |
| F03 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | EventRegistry keeps several callbacks per owner |
| F04 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | the fake env falls through to the host Lua |
| F05 | KILLED | 435 successes / 3 failures / 0 errors / 0 pending | type() reports a secret as userdata |
| F06 | KILLED | 435 successes / 3 failures / 0 errors / 0 pending | the fake env does not log global writes |
| F07 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | SetScript accepts any script name |
| F08 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | StaticPopup_Show shows an undefined dialog |
| F09 | KILLED | 435 successes / 3 failures / 0 errors / 0 pending | message filters cannot replace the arguments |
| F10 | KILLED | 434 successes / 1 failure / 3 errors / 0 pending | client code lets an addon callback's error escape |
| F11 | KILLED | 436 successes / 1 failure / 1 error / 0 pending | Settings category IDs are names |
| F12 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | Menu.ModifyMenu ignores an already generated menu |
| F13 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | tooltip post-calls for AllTypes never run |
| F14 | KILLED | 437 successes / 0 failures / 1 error / 0 pending | CreateFrame is case-sensitive |
| S01 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | the global rule skips nested functions |
| S02 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | the global rule loses a global copied to a local |
| G47 | KILLED | 437 successes / 1 failure / 0 errors / 0 pending | recorded stack starts in Guard's own handler (the defect TASK-024 fixed) |

## Mutants added by the TASK-006 review (iteration 1)

The test-quality reviewer's 49 fresh mutants left 12 alive; the security reviewer's hardening
added more behaviour to pin. Each survivor became a catalog entry and a spec, and every entry
below is KILLED on the final suite (1626 tests, 2 of them the real rsvg-convert specs).
Reviewer id to catalog id: R01-R03 -> FM85-FM87 (R04 -> FM88), R28 -> MD29, R29 -> MD30,
R30 -> MD31, R31 -> MD32, R32 -> MD33, R33 -> MD34, R34 -> MD35, R37 -> MD36 (not equivalent: a
second IHDR after IEND shows it), R38 -> MD50, R39 -> MD52, R40 -> MD54, R41 -> MD55,
R42 -> MD56, R46 -> MD57, R48 -> MD72 (with FX09, FX11), R49 -> MD73.

Not catalog entries: R27 (struct.error dropped from the except tuple) no longer applies, since
png2tga raises "bad IHDR" itself and the tuple lost struct.error (MD28, MD49 pin the check).
R08 and R22 are the reviewer's own equivalents (no observable change). Two mutants of mine were
equivalent and led to simpler code instead of a catalog entry: `|| [ "$REAL_TMP" = / ]` in
make-media.sh (TMPDIR=/ gives the prefix "//", which no path matches, so the check was dead and
is gone; the spec "does not take / for a temp area" stays; id MD68 is retired) and the `/` in
the SVG reader's unread-text filter (the tag pattern consumes a self-closing slash, so it never
reaches the filter; id FX10 is retired). A `cut > 0` guard in `cutAt` was dead for the same
reason (cut is at least 1) and was removed.

Production changes behind them: Truncate's scans, Util.trim and `cutAt` are linear (a 16000
space run took 0.6 to 2.4 s, now milliseconds); `Format.Escape`; Details escapes race, class and
guild; png2tga bounds the inflated data at the header's size, refuses sizes over 4096 a side
and a bad IHDR, and writes through an exclusive temp file and a rename; make-media.sh refuses a
PC_MEDIA_OUT outside the repo and TMPDIR, stages and renames the four files together, takes
PC_PYTHON, and makes its temp dir in TMPDIR.

### Proof without rsvg-convert

`busted --filter-out=real.rsvg` (1624 tests; only the real-rsvg specs are filtered) with the
mutant applied, by tools/mutate.lua run with a busted shim on PATH:

| Mutant | Bug | Result |
| --- | --- | --- |
| MD34 (R33) | TGA y origin 1 | KILLED (1619 / 5 failures) |
| MD35 (R34) | TGA colour-map first entry 1 | KILLED (1619 / 5 failures) |
| MD55 (R41) | default source dir misspelled | KILLED (1623 / 1 failure) |
| MD72 (R48) | single-quoted opacity on the positive fill circle | KILLED (1614 / 1 failure / 9 errors) |
| MD73 (R49) | transform on the neutral dash | KILLED (1622 / 2 failures) |

Binary edits to the committed media, applied to a copy (not catalog entries: they are not text):

| Edit | Result |
| --- | --- |
| Logo.tga mirrored left to right | KILLED (1622 / 2 failures) |
| Logo.tga bottom half flat black | KILLED (1622 / 2 failures) |
| Logo.tga flipped top to bottom | KILLED (1621 / 3 failures) |
| Status-Positive.tga a block of the glyph recoloured | KILLED (1623 / 1 failure) |
| Status-Neutral.tga one pixel one level off | KILLED (1623 / 1 failure) |
| Status-Negative.tga header y origin 1 | KILLED (1622 / 2 failures) |
| Logo.tga one pixel's alpha 254 | KILLED (1622 / 2 failures) |
| codex-icon.png one byte changed | KILLED (1623 / 1 failure) |

The logo is pinned twice: by the golden SHA-256 of spec/fixtures/media/golden.sha256 and by the
block-mean comparison with the source icon in spec/tools/media_pin_spec.lua.

### Results

Full-suite summary (successes / failures / errors, 0 pending) and the first killing tests of a
targeted TAP run ("+N more" counts the other failing tests):

| Mutant | Bug | After | Killed by |
| --- | --- | --- | --- |
| FM85 | Truncate: byte 0x80 is no longer a continuation byte (charsEnd) | KILLED (1621 / 5 / 0) | Format Truncate cuts "рррррррр" at 1 lines of 4 to "ррр…"; Format Truncate cuts "––––––" at 1 lines of 3 to "––…"; Format Truncate cuts "a…b…c" at 1 lines of 4 to "a…b…" +2 more |
| FM86 | Truncate: byte 0xBF is no longer a continuation byte (charsEnd) | KILLED (1623 / 3 / 0) | Format Truncate cuts "пппппппп" at 1 lines of 4 to "ппп…"; Format Truncate cuts "长长长长长长" at 1 lines of 4 to "长长长…"; Format Truncate cuts "ппппппп" at 2 lines of 3 to "ппппп…" |
| FM87 | Truncate: byte 0xBF counts as a character start (charLen) | KILLED (1620 / 6 / 0) | Format Truncate cuts "ппп ппп" at 1 lines of 7 to "ппп ппп"; Format Truncate cuts "ппп ппп" at 1 lines of 6 to "ппп…"; Format Truncate cuts "长长长 长长长" at 1 lines of 7 to "长长长 长长长" +3 more |
| FM88 | Truncate: byte 0x80 counts as a character start (charLen) | KILLED (1618 / 8 / 0) | Format Truncate cuts "Тралл молотрок" at 1 lines of 14 to "Тралл молотрок"; Format Truncate cuts "a…b…c" at 1 lines of 5 to "a…b…c"; Format Truncate cuts "ррр ррр" at 1 lines of 7 to "ррр ррр" +5 more |
| FM89 | Escape: pipes are not doubled | KILLED (1623 / 3 / 0) | Format Escape doubles every pipe, so Blizzard's escape sequences show as text; Format Escape escapes what Truncate returned, after the cut; Format Details shows a pipe in race, class or guild as text, never as an escape sequence |
| FM90 | Escape: a non-string is not refused | KILLED (1584 / 19 / 23) | Format Init refuses nil and then reads nothing; Format Init refuses a string and then reads nothing; Format Init refuses a number and then reads nothing +39 more |
| FM91 | Details: the race is not escaped | KILLED (1625 / 1 / 0) | Format Details shows a pipe in race, class or guild as text, never as an escape sequence |
| FM92 | Details: the class name is not escaped | KILLED (1625 / 1 / 0) | Format Details shows a pipe in race, class or guild as text, never as an escape sequence |
| FM93 | Details: the guild is not escaped | KILLED (1625 / 1 / 0) | Format Details shows a pipe in race, class or guild as text, never as an escape sequence |
| FM94 | Truncate: a word's end is one byte short (words) | KILLED (1608 / 18 / 0) | Format Truncate cuts "abcdef" at 1 lines of 5 to "abcd…"; Format Truncate cuts "aaa bbb" at 1 lines of 6 to "aaa…"; Format Truncate cuts "one two three four five six seven eight" at 2 lines of 10 to "one two three fou…" +15 more |
| FM95 | Truncate: words are single characters (words) | KILLED (1616 / 10 / 0) | Format Truncate cuts "aaa bbb" at 1 lines of 6 to "aaa…"; Format Truncate cuts "one two three four five six seven eight" at 2 lines of 10 to "one two three fou…"; Format Truncate cuts "a\ +7 more |
| FM96 | Truncate: the spaces before the ellipsis are dropped two bytes at a time | KILLED (1625 / 1 / 0) | Format Truncate cuts "a b c d e f" at 2 lines of 3 to "a b c…" |
| FM97 | Truncate: only one of the spaces before the ellipsis is dropped (review iteration 2, A11) | before: SURVIVED (1626 / 0 / 0); after: KILLED (1627 / 1 / 0) | Format Truncate corpus rows "a    b c" (1, 6) → "a…" and "ab   cd ef" (1, 5) → "ab…", and the generated-input property "P3 space" |
| U14 | trim: whitespace-only text is not emptied (nil) | KILLED (1597 / 6 / 23) | Util trim empties a string of only whitespace; Util trim keeps an empty string and passes nil through; Format Truncate cuts "" at 1 lines of 5 to "" +26 more |
| U15 | trim: leading whitespace is kept | KILLED (1595 / 30 / 1) | Util trim strips leading and trailing whitespace; Util trim strips leading and trailing tabs and newlines, not only spaces; Util trim keeps whitespace inside, in any amount +28 more |
| U16 | trim: a one-character text is whitespace-only | KILLED (1620 / 5 / 1) | Util trim strips leading and trailing tabs and newlines, not only spaces; Util trim takes a run of 16000 spaces in well under a second; Format Truncate holds its contract over 3000 generated inputs +3 more |
| MD28 | png2tga: the IHDR length is not checked | KILLED (1625 / 1 / 0) | png2tga refusals refuses an IHDR shorter or longer than 13 bytes, with a reason and no traceback |
| MD29 | png2tga: extra arguments are accepted | KILLED (1625 / 1 / 0) | png2tga refusals exits 2 with its usage for bad arguments |
| MD30 | png2tga: a missing IHDR is not reported | KILLED (1625 / 1 / 0) | png2tga refusals refuses a PNG without IHDR |
| MD31 | png2tga: short image data is accepted | KILLED (1625 / 1 / 0) | png2tga refusals refuses image data with fewer rows than the header says |
| MD32 | png2tga: zlib errors are not caught | KILLED (1625 / 1 / 0) | png2tga refusals refuses damaged image data: a wrong zlib checksum |
| MD33 | png2tga: a truncated chunk is not detected | KILLED (1625 / 1 / 0) | png2tga refusals refuses a file cut inside a chunk's data |
| MD34 | png2tga: TGA y origin 1 | KILLED (1620 / 6 / 0) | png2tga decoding decodes the RGBA none filter exactly; png2tga decoding decodes the RGBA sub filter exactly; png2tga decoding decodes the RGBA up filter exactly +3 more |
| MD35 | png2tga: TGA colour-map first entry 1 | KILLED (1620 / 6 / 0) | png2tga decoding decodes the RGBA none filter exactly; png2tga decoding decodes the RGBA sub filter exactly; png2tga decoding decodes the RGBA up filter exactly +3 more |
| MD36 | png2tga: IEND does not stop the chunk loop | KILLED (1625 / 1 / 0) | png2tga decoding stops at IEND: chunks after it are ignored |
| MD37 | png2tga: a width of 4096 is refused | KILLED (1625 / 1 / 0) | png2tga decoding converts the largest size it takes, 4096 pixels a side |
| MD38 | png2tga: a height of 4096 is refused | KILLED (1625 / 1 / 0) | png2tga decoding converts the largest size it takes, 4096 pixels a side |
| MD39 | png2tga: a width of 0 is not refused as a size | KILLED (1625 / 1 / 0) | png2tga refusals refuses a side of 0 and a side over 4096 |
| MD40 | png2tga: a height of 0 is not refused as a size | KILLED (1625 / 1 / 0) | png2tga refusals refuses a side of 0 and a side over 4096 |
| MD41 | png2tga: the inflated data is not bounded | KILLED (1625 / 1 / 0) | png2tga refusals refuses data that inflates past what the header says, without inflating it |
| MD42 | png2tga: the inflated data is bounded at the exact size | KILLED (1624 / 2 / 0) | png2tga refusals refuses image data with more rows than the header says; png2tga refusals refuses data that inflates past what the header says, without inflating it |
| MD43 | png2tga: a zlib stream cut short is accepted | KILLED (1625 / 1 / 0) | png2tga refusals refuses damaged image data: a zlib stream cut short |
| MD44 | png2tga: the output is not written beside the destination first | KILLED (1618 / 8 / 0) | png2tga decoding reads image data split over several IDAT chunks; png2tga decoding skips other chunks; png2tga decoding stops at IEND: chunks after it are ignored +5 more |
| MD45 | png2tga: the temp file is opened through a symlink | KILLED (1625 / 1 / 0) | png2tga writing the output refuses to write through a symlink planted at its temp name |
| MD46 | png2tga: a failed write leaves the temp file | KILLED (1625 / 1 / 0) | png2tga writing the output says why it cannot write, and leaves nothing behind, when the output is a directory |
| MD47 | png2tga: a failed write or rename is not reported | KILLED (1625 / 1 / 0) | png2tga writing the output says why it cannot write, and leaves nothing behind, when the output is a directory |
| MD48 | png2tga: a failed temp file creation is not reported | KILLED (1625 / 1 / 0) | png2tga writing the output says why it cannot write, without a traceback, when the directory is missing |
| MD49 | png2tga: an IHDR longer than 13 bytes is accepted | KILLED (1625 / 1 / 0) | png2tga refusals refuses an IHDR shorter or longer than 13 bytes, with a reason and no traceback |
| MD50 | make-media: the temp dir is not removed | KILLED (1623 / 3 / 0) | make-media.sh what it leaves behind removes its temp dir after a success; make-media.sh what it leaves behind removes its temp dir after a failure; make-media.sh what it leaves behind replaces nothing when it cannot copy one of the four: all or none |
| MD51 | make-media: the staging dir is not removed on failure | KILLED (1625 / 1 / 0) | make-media.sh what it leaves behind replaces nothing when it cannot copy one of the four: all or none |
| MD52 | make-media: the python3 check is removed | KILLED (1624 / 2 / 0) | make-media.sh stops with exit 2 and changes nothing without python3; make-media.sh reports its refusals on stderr, so a pipe or redirect of stdout does not hide them |
| MD53 | make-media: PC_PYTHON is ignored when running png2tga | KILLED (1625 / 0 / 1) | make-media.sh runs png2tga with the interpreter it was given, isolated (-I) |
| MD54 | make-media: the default output dir is misspelled | KILLED (1625 / 1 / 0) | make-media.sh reads assets/source and writes PlayerCodex/Media of its own repo by default |
| MD55 | make-media: the default source dir is misspelled | KILLED (1623 / 3 / 0) | make-media.sh reads assets/source and writes PlayerCodex/Media of its own repo by default; make-media.sh with the real rsvg-convert rebuilds byte-identical media; make-media.sh with the real rsvg-convert rebuilds the committed media byte for byte |
| MD56 | make-media: the staging dir is made without -p (no nested output) | KILLED (1615 / 11 / 0) | make-media.sh writes exactly the four TGAs, each png2tga's output for rsvg's PNG; make-media.sh reads assets/source and writes PlayerCodex/Media of its own repo by default; make-media.sh writes into nested output directories it has to create +8 more |
| MD57 | make-media: the missing-rsvg message goes to stdout | KILLED (1625 / 1 / 0) | make-media.sh reports its refusals on stderr, so a pipe or redirect of stdout does not hide them |
| MD58 | make-media: the missing-python message goes to stdout | KILLED (1625 / 1 / 0) | make-media.sh reports its refusals on stderr, so a pipe or redirect of stdout does not hide them |
| MD59 | make-media: the usage message goes to stdout | KILLED (1625 / 1 / 0) | make-media.sh reports its refusals on stderr, so a pipe or redirect of stdout does not hide them |
| MD60 | make-media: the missing-source message goes to stdout | KILLED (1625 / 1 / 0) | make-media.sh reports its refusals on stderr, so a pipe or redirect of stdout does not hide them |
| MD61 | make-media: the refused-output message goes to stdout | KILLED (1625 / 1 / 0) | make-media.sh where it may write says so on stderr, not stdout |
| MD62 | make-media: a .. in the output path is not refused | KILLED (1625 / 1 / 0) | make-media.sh where it may write refuses a path that climbs out of TMPDIR with .. (/scratch/new/../../outside/media) |
| MD63 | make-media: the output path is not resolved through symlinks | KILLED (1610 / 16 / 0) | make-media.sh writes exactly the four TGAs, each png2tga's output for rsvg's PNG; make-media.sh reads assets/source and writes PlayerCodex/Media of its own repo by default; make-media.sh writes into nested output directories it has to create +13 more |
| MD64 | make-media: the repo no longer allows its output | KILLED (1625 / 1 / 0) | make-media.sh reads assets/source and writes PlayerCodex/Media of its own repo by default |
| MD65 | make-media: TMPDIR no longer allows its output | KILLED (1611 / 15 / 0) | make-media.sh writes exactly the four TGAs, each png2tga's output for rsvg's PNG; make-media.sh writes into nested output directories it has to create; make-media.sh asks rsvg-convert for a 64x64 PNG of each source +12 more |
| MD66 | make-media: the temp area defaults to a missing dir | KILLED (1625 / 1 / 0) | make-media.sh where it may write takes /tmp as the temp area when TMPDIR is not set |
| MD67 | make-media: a missing TMPDIR allows everything | KILLED (1625 / 1 / 0) | make-media.sh where it may write refuses everything outside the repo when TMPDIR is not a directory |
| MD69 | make-media: a sibling of the repo (same prefix) is allowed | KILLED (1625 / 1 / 0) | make-media.sh where it may write refuses a sibling of the repo that only starts with its name |
| MD70 | make-media: a sibling of TMPDIR (same prefix) is allowed | KILLED (1624 / 2 / 0) | make-media.sh where it may write refuses a sibling of TMPDIR that only starts with its name; make-media.sh where it may write does not take / for a temp area |
| MD71 | make-media: the files are renamed into place one by one as they are copied | KILLED (1613 / 13 / 0) | make-media.sh writes exactly the four TGAs, each png2tga's output for rsvg's PNG; make-media.sh reads assets/source and writes PlayerCodex/Media of its own repo by default; make-media.sh writes into nested output directories it has to create +9 more |
| MD72 | SVG: a single-quoted opacity on the fill circle | KILLED (1615 / 2 / 9) | source SVGs positive uses only flat shapes; source SVGs positive allows opacity only on the outline, at the icon-outline alpha; source SVGs positive draws its outline shape in icon-outline +7 more |
| MD73 | SVG: a transform on the dash | KILLED (1623 / 3 / 0) | source SVGs neutral uses only flat shapes; pinned media assets/source/status-neutral.svg is the file the golden hash was taken of |
| FX09 | svg: text that is not an attribute is not refused | KILLED (1622 / 4 / 0) | svg helper refuses single quotes instead of dropping the attribute; svg helper refuses no quotes instead of dropping the attribute; svg helper refuses a bare attribute instead of dropping the attribute +1 more |
| FX11 | svg: a namespaced attribute leaves its prefix unread | KILLED (1624 / 0 / 2) | svg helper reads namespaced attribute names; make-media.sh shows the whole codex icon at 64x64 through the wrapper |

The whole TASK-006 set on the final code (U01-U16, Y01-Y02, FM01-FM96, IC01-IC20, LP01-LP04,
MD01-MD73 without MD68, FX01-FX11 without FX10): 220 / 220 killed. U09 and Y01 were
rewritten to the new Util.trim; FM39-FM44, FM77, FM82, FM83 and MD18, MD22, MD25 to the changed
code.

## Mutants added by TASK-005

Store (ST, `PlayerCodex/Core/Store.lua`), Init (IN, `PlayerCodex/Core/Init.lua`) and the
start-up fakes and helpers it changes (F22-F29 `spec/helpers/ui.lua`, F30-F31
`spec/helpers/apis.lua`). They were run in six parallel `MUTATE_TIMEOUT=60 tools/mutate.sh
--catalog spec/mutants.lua ...` groups (each with its own copy and a passing baseline of 1898
tests), together with the families whose specs or helpers TASK-005 edited: F01-F21 and
CL01-CL26 (the helper edits; client_spec now loads `ui.filesBefore("Core/Init.lua")`) and the
Guard families G01-G47, M, N and Y (guard_spec loads the files before Init too). Every one was
KILLED; none timed out. The summary is the full suite with the mutant applied (successes /
failures / errors). The killing tests were read off a TAP run of the specs that cover the
mutated file; "+N more" counts the other failing tests of that run.

IN47-IN49 drop one injection each from `Names.Init` / `Format.Init`. Both return false and
configure nothing when an option is missing, and nothing else would notice (Format would
show white class colours and empty details, Names would key nothing), so init_spec spies on
both, checks each injection with `rawequal` and checks that each call returned true.

| Mutant | Bug | After | Killed by |
| --- | --- | --- | --- |
| ST01 | Migrate: a store that is not a table is used as it is | KILLED (1873 / 2 / 140) | store_spec: Store Migrate makes a fresh version 1 store of nil; store_spec: Store Migrate makes a fresh version 1 store of 42 +51 more |
| ST02 | Migrate: a version that is not a number is used as one | KILLED (1897 / 0 / 1) | store_spec: Store Migrate versions reads a table version as unversioned and makes it 1 |
| ST03 | Migrate: a fractional version is kept (NaN and infinities still refused) | KILLED (1897 / 1 / 0) | store_spec: Store Migrate versions reads a fractional (1.5) version as unversioned and makes it 1 |
| ST04 | Migrate: a newer version is lowered to VERSION | KILLED (1896 / 2 / 0) | store_spec: Store Migrate versions keeps a newer version, its unknown fields and its notes; store_spec: Store Migrate steps runs each step from the stored version up once, in order: from 5 |
| ST05 | Migrate: the step of the stored version runs again | KILLED (1894 / 4 / 0) | store_spec: Store Migrate steps runs each step from the stored version up once, in order: from 1; store_spec: Store Migrate steps runs each step from the stored version up once, in order: from 2 +2 more |
| ST06 | Migrate: the last step never runs | KILLED (1893 / 4 / 1) | store_spec: Store Migrate steps runs each step from the stored version up once, in order: from unversioned; store_spec: Store Migrate steps runs each step from the stored version up once, in order: from 1 +3 more |
| ST07 | Migrate: a version without a step calls nil | KILLED (1734 / 5 / 282) | store_spec: Store Migrate makes a fresh version 1 store of nil; store_spec: Store Migrate makes a fresh version 1 store of {} +196 more |
| ST08 | Migrate: notes are made a table before the steps run | KILLED (1897 / 1 / 0) | store_spec: Store Migrate steps hands each step the store itself, before the notes and settings are repaired |
| ST09 | Migrate: notes of the wrong type are kept (pairs raises) | KILLED (1740 / 2 / 273) | store_spec: Store Migrate makes a fresh version 1 store of nil; store_spec: Store Migrate makes a fresh version 1 store of {} +184 more |
| ST10 | Migrate: a note under a key that is no string is repaired | KILLED (1897 / 1 / 0) | store_spec: Store Migrate notes (DATA-011) keeps entries that are not notes untouched |
| ST11 | Migrate: an entry that is no table is repaired (raises) | KILLED (1865 / 0 / 34) | store_spec: Store Migrate is idempotent on the malformed fixture; store_spec: Store Migrate notes (DATA-011) before_each +32 more |
| ST12 | Migrate: an unknown status is kept (DATA-011) | KILLED (1892 / 6 / 0) | store_spec: Store Migrate notes (DATA-011) keeps a note with an unknown status, as neutral, everything else untouched; store_spec: Store Migrate notes (DATA-011) repairs one field and nothing else: no status +4 more |
| ST13 | Migrate: a status in another case counts as known | KILLED (1897 / 1 / 0) | store_spec: Store Migrate notes (DATA-011) repairs one field and nothing else: capital status |
| ST14 | Migrate: a comment that is not a string is kept | KILLED (1896 / 2 / 0) | store_spec: Store Migrate notes (DATA-011) repairs one field and nothing else: number comment; store_spec: Store Migrate notes (DATA-011) repairs every field of a note given as an empty table |
| ST15 | Migrate: a missing name is not replaced by the key | KILLED (1895 / 3 / 0) | store_spec: Store Migrate notes (DATA-011) repairs one field and nothing else: no name; store_spec: Store Migrate notes (DATA-011) repairs one field and nothing else: blank name +1 more |
| ST16 | Migrate: a blank name is kept | KILLED (1897 / 1 / 0) | store_spec: Store Migrate notes (DATA-011) repairs one field and nothing else: blank name |
| ST17 | Migrate: an unknown source is kept | KILLED (1896 / 2 / 0) | store_spec: Store Migrate notes (DATA-011) repairs one field and nothing else: bad source; store_spec: Store Migrate notes (DATA-011) repairs every field of a note given as an empty table |
| ST18 | Migrate: a missing created is kept | KILLED (1894 / 4 / 0) | store_spec: Store Migrate is idempotent on the malformed fixture; store_spec: Store Migrate notes (DATA-011) repairs one field and nothing else: no stamps +2 more |
| ST19 | Migrate: a missing updated is kept | KILLED (1895 / 3 / 0) | store_spec: Store Migrate notes (DATA-011) repairs one field and nothing else: no stamps; store_spec: Store Migrate notes (DATA-011) repairs one field and nothing else: nan stamps +1 more |
| ST20 | finite: NaN and infinities pass | KILLED (1896 / 2 / 0) | store_spec: Store Migrate is idempotent on the malformed fixture; store_spec: Store Migrate notes (DATA-011) repairs one field and nothing else: nan stamps |
| ST21 | finite: +infinity passes | KILLED (1897 / 1 / 0) | store_spec: Store Migrate notes (DATA-011) repairs one field and nothing else: nan stamps |
| ST22 | Migrate: settings of the wrong type are kept (raises) | KILLED (1737 / 3 / 276) | store_spec: Store Migrate makes a fresh version 1 store of nil; store_spec: Store Migrate makes a fresh version 1 store of {} +188 more |
| ST23 | Migrate: a setting of the wrong type is kept | KILLED (1897 / 1 / 0) | store_spec: Store Migrate settings fills missing settings and replaces values of the wrong type with the defaults |
| ST24 | Migrate: every store shares the default windows table | KILLED (1897 / 1 / 0) | store_spec: Store Migrate settings gives each store its own windows table |
| ST25 | Migrate: an unstamped store is not stamped | KILLED (1884 / 14 / 0) | store_spec: Store Migrate makes a fresh version 1 store of nil; store_spec: Store Migrate makes a fresh version 1 store of {} +12 more |
| ST26 | Migrate: a mismatched stamp is overwritten (destructive) | KILLED (1892 / 6 / 0) | store_spec: Store Migrate is idempotent on the corrupt fixture; store_spec: Store Migrate client stamp (DATA-013) keeps a store stamped retail on forever, every note untouched, and reports the stamp +4 more |
| ST27 | Migrate: a mismatched stamp is not reported | KILLED (1891 / 7 / 0) | store_spec: Store Migrate client stamp (DATA-013) keeps a store stamped retail on forever, every note untouched, and reports the stamp; store_spec: Store Migrate client stamp (DATA-013) keeps a store stamped forever on retail, every note untouched, and reports the stamp +5 more |
| ST28 | Migrate: any client value stamps | KILLED (1896 / 2 / 0) | store_spec: Store Migrate client stamp (DATA-013) stamps nothing and reports nothing for "classic" as the client; store_spec: Store Migrate client stamp (DATA-013) stamps nothing and reports nothing for 18 as the client |
| ST29 | Migrate: a store stamped with the client is reported | KILLED (1896 / 2 / 0) | store_spec: Store Migrate is idempotent on the v0 fixture; store_spec: Store Migrate client stamp (DATA-013) reports no mismatch for a store stamped with the client |
| ST30 | Load: binds without a clock | KILLED (1896 / 2 / 0) | store_spec: Store Load with bad opts returns the store untouched and binds nothing: no now; store_spec: Store Load with bad opts returns the store untouched and binds nothing: now = 1000 |
| ST31 | Load: binds without canRead | KILLED (1896 / 2 / 0) | store_spec: Store Load with bad opts returns the store untouched and binds nothing: no canRead; store_spec: Store Load with bad opts returns the store untouched and binds nothing: canRead = true |
| ST32 | Load: opts that are not a table are indexed (raises) | KILLED (1896 / 0 / 2) | store_spec: Store Load with bad opts returns the store untouched and binds nothing: no opts; store_spec: Store Load with bad opts returns the store untouched and binds nothing: opts 42 |
| ST33 | Load: bad opts still migrate the store | KILLED (1892 / 6 / 0) | store_spec: Store Load with bad opts returns the store untouched and binds nothing: no opts; store_spec: Store Load with bad opts returns the store untouched and binds nothing: opts 42 +4 more |
| ST34 | Load: the mismatch is not returned | KILLED (1894 / 4 / 0) | store_spec: Store Load migrates, binds and returns the store and the mismatch; init_spec: Init ADDON_LOADED keeps a store stamped retail untouched on forever and notes the mismatch for the debug report +2 more |
| ST35 | Load: binds the store as given, not the migrated one | KILLED (1892 / 2 / 4) | store_spec: Store settings (SET-002/003) start with chat icons and tooltip notes on and no window positions; store_spec: Store settings (SET-002/003) store a changed toggle, which survives a Migrate round trip and a reload +4 more |
| ST36 | capped: counts bytes, not characters | KILLED (1886 / 12 / 0) | store_spec: Store Save the comment limit (NOTE-007): 1000 characters, never cutting one counts a 2-byte e acute as one character: keeps 1000, cuts 1001 to 1000; store_spec: Store Save the comment limit (NOTE-007): 1000 characters, never cutting one drops a 2-byte e acute whole when it would be the 1001st character +10 more |
| ST37 | capped: 0xBF (last continuation byte) starts a character | KILLED (1896 / 2 / 0) | store_spec: Store Save the comment limit (NOTE-007): 1000 characters, never cutting one counts a 2-byte y diaeresis (continuation byte 0xBF) as one character: keeps 1000, cuts 1001 to 1000; store_spec: Store Save the comment limit (NOTE-007): 1000 characters, never cutting one drops a 2-byte y diaeresis (continuation byte 0xBF) whole when it would be the 1001st character |
| ST38 | capped: 0x80 (first continuation byte) starts a character | KILLED (1894 / 4 / 0) | store_spec: Store Save the comment limit (NOTE-007): 1000 characters, never cutting one counts a 4-byte emoji (last byte 0x80) as one character: keeps 1000, cuts 1001 to 1000; store_spec: Store Save the comment limit (NOTE-007): 1000 characters, never cutting one drops a 4-byte emoji (last byte 0x80) whole when it would be the 1001st character +2 more |
| ST39 | capped: DEL (0x7F) counts as no character | KILLED (1896 / 2 / 0) | store_spec: Store Save the comment limit (NOTE-007): 1000 characters, never cutting one counts a DEL (0x7F) as one character: keeps 1000, cuts 1001 to 1000; store_spec: Store Save the comment limit (NOTE-007): 1000 characters, never cutting one drops a DEL (0x7F) whole when it would be the 1001st character |
| ST40 | capped: keeps one character fewer than the limit | KILLED (1879 / 19 / 0) | store_spec: Store Save the comment limit (NOTE-007): 1000 characters, never cutting one keeps 1000 ASCII characters; store_spec: Store Save the comment limit (NOTE-007): 1000 characters, never cutting one cuts 1001 ASCII characters to 1000 +17 more |
| ST41 | capped: cuts after the starting byte (splits a character) | KILLED (1881 / 17 / 0) | store_spec: Store Save the comment limit (NOTE-007): 1000 characters, never cutting one cuts 1001 ASCII characters to 1000; store_spec: Store Save the comment limit (NOTE-007): 1000 characters, never cutting one counts a 2-byte e acute as one character: keeps 1000, cuts 1001 to 1000 +15 more |
| ST42 | the comment limit is 1001 | KILLED (1881 / 17 / 0) | store_spec: Store Save the comment limit (NOTE-007): 1000 characters, never cutting one cuts 1001 ASCII characters to 1000; store_spec: Store Save the comment limit (NOTE-007): 1000 characters, never cutting one counts a 2-byte e acute as one character: keeps 1000, cuts 1001 to 1000 +15 more |
| ST43 | Save: the comment is not capped | KILLED (1881 / 17 / 0) | store_spec: Store Save the comment limit (NOTE-007): 1000 characters, never cutting one cuts 1001 ASCII characters to 1000; store_spec: Store Save the comment limit (NOTE-007): 1000 characters, never cutting one counts a 2-byte e acute as one character: keeps 1000, cuts 1001 to 1000 +15 more |
| ST44 | Save: a comment that is not a string is capped (raises) | KILLED (1894 / 2 / 2) | store_spec: Store Save ignores an invalid comment = 42 on a new note; store_spec: Store Save ignores an invalid comment = 42 on an existing note +2 more |
| ST45 | Save: any status is stored | KILLED (1892 / 6 / 0) | store_spec: Store Save ignores an invalid status = "weird" on a new note; store_spec: Store Save ignores an invalid status = "weird" on an existing note +4 more |
| ST46 | Save: level 0 is stored | KILLED (1896 / 2 / 0) | store_spec: Store Save ignores an invalid level = 0 on a new note; store_spec: Store Save ignores an invalid level = 0 on an existing note |
| ST47 | Save: a fractional level is stored | KILLED (1894 / 4 / 0) | store_spec: Store Save ignores an invalid level = 1.5 on a new note; store_spec: Store Save ignores an invalid level = 1.5 on an existing note +2 more |
| ST48 | Save: a level that is no number is compared (raises) | KILLED (1811 / 22 / 65) | store_spec: Store Save creates a neutral note with an empty comment, the key as name, stamped now, from codex; store_spec: Store Save keeps created and advances updated on each later save (DATA-005) +85 more |
| ST49 | text: a blank string is a value | KILLED (1889 / 9 / 0) | store_spec: Store Migrate notes (DATA-011) repairs one field and nothing else: blank name; store_spec: Store Save ignores an invalid name = "" on a new note +7 more |
| ST50 | text: any non-blank value is text | KILLED (1892 / 6 / 0) | store_spec: Store Save ignores an invalid name = 42 on a new note; store_spec: Store Save ignores an invalid name = 42 on an existing note +4 more |
| ST51 | Save: the empty key is accepted | KILLED (1896 / 2 / 0) | store_spec: Store Save refuses the key "", storing nothing; store_spec: Store OnChange says nothing about a refused save, a failed delete or a setting that did not change |
| ST52 | Save: a key that is no string is accepted | KILLED (1895 / 3 / 0) | store_spec: Store Save refuses the key 42, storing nothing; store_spec: Store Save refuses the key true, storing nothing +1 more |
| ST53 | Save: the key is used unvetted | KILLED (1886 / 5 / 7) | store_spec: Store Load with bad opts returns the store untouched and binds nothing: no opts; store_spec: Store Load with bad opts returns the store untouched and binds nothing: opts 42 +10 more |
| ST54 | unbound Store reads every key (Get, Save and Delete raise before Load) | KILLED (1890 / 0 / 8) | store_spec: Store Load with bad opts returns the store untouched and binds nothing: no opts; store_spec: Store Load with bad opts returns the store untouched and binds nothing: opts 42 +6 more |
| ST55 | Save: created is stamped on every save | KILLED (1894 / 4 / 0) | store_spec: Store Save keeps created and advances updated on each later save (DATA-005); store_spec: Store Save changes only the fields it is given +2 more |
| ST56 | Save: updated is never stamped | KILLED (1844 / 54 / 0) | store_spec: Store Save creates a neutral note with an empty comment, the key as name, stamped now, from codex; store_spec: Store Save stores every field it is given +52 more |
| ST57 | Save: the source changes on later saves | KILLED (1897 / 1 / 0) | store_spec: Store Save sets the source on the first save only |
| ST58 | Save: an unknown source is stored on creation | KILLED (1897 / 1 / 0) | store_spec: Store Save sets the source on the first save only |
| ST59 | Save: the source is used unvetted | KILLED (1894 / 4 / 0) | store_spec: Store Save readability ignores an unreadable string source, vetting it; store_spec: Store Save readability ignores an unreadable number source, vetting it +2 more |
| ST60 | Save: field values are used unvetted | KILLED (1875 / 23 / 0) | store_spec: Store Save readability ignores an unreadable string name, vetting it; store_spec: Store Save readability ignores an unreadable string status, vetting it +21 more |
| ST61 | Save: an entry that is no note is updated as one (raises) | KILLED (1897 / 0 / 1) | store_spec: Store Save replaces an entry that is not a note with a new note |
| ST62 | Save: every save starts a new note (no merge) | KILLED (1873 / 25 / 0) | store_spec: Store Save keeps created and advances updated on each later save (DATA-005); store_spec: Store Save changes only the fields it is given +23 more |
| ST63 | Save: a new note starts positive | KILLED (1850 / 48 / 0) | store_spec: Store Save creates a neutral note with an empty comment, the key as name, stamped now, from codex; store_spec: Store Save ignores created, updated and fields it does not know +46 more |
| ST64 | Save: a new note has no comment | KILLED (1851 / 47 / 0) | store_spec: Store Save creates a neutral note with an empty comment, the key as name, stamped now, from codex; store_spec: Store Save ignores created, updated and fields it does not know +45 more |
| ST65 | Save: a new note has no name | KILLED (1849 / 49 / 0) | store_spec: Store Save creates a neutral note with an empty comment, the key as name, stamped now, from codex; store_spec: Store Save ignores created, updated and fields it does not know +47 more |
| ST66 | Save: nobody is told | KILLED (1893 / 4 / 1) | store_spec: Store OnChange tells every subscriber, in order, about a save, a delete and a changed setting; store_spec: Store OnChange runs after the change, so a subscriber reads the new state +3 more |
| ST67 | Save: subscribers are told before the note is stored | KILLED (1893 / 4 / 2) | store_spec: Store OnChange tells every subscriber, in order, about a save, a delete and a changed setting; store_spec: Store OnChange runs after the change, so a subscriber reads the new state +4 more |
| ST68 | Save: reports failure | KILLED (1808 / 90 / 0) | store_spec: Store Save creates a neutral note with an empty comment, the key as name, stamped now, from codex; store_spec: Store Save stores every field it is given +88 more |
| ST69 | Delete: removes and reports what is not a note | KILLED (1893 / 5 / 0) | store_spec: Store Save readability finds nothing for an unreadable string key, vetting it; store_spec: Store Save readability finds nothing for an unreadable number key, vetting it +3 more |
| ST70 | Delete: nobody is told | KILLED (1896 / 2 / 0) | store_spec: Store OnChange tells every subscriber, in order, about a save, a delete and a changed setting; store_spec: Store OnChange runs after the change, so a subscriber reads the new state |
| ST71 | Delete: tells about a save | KILLED (1897 / 1 / 0) | store_spec: Store OnChange tells every subscriber, in order, about a save, a delete and a changed setting |
| ST72 | Delete: the note stays | KILLED (1895 / 3 / 0) | store_spec: Store Delete removes a note and says so; store_spec: Store All and Count follow saves and deletes +1 more |
| ST73 | noteOf: an entry that is no note is handed out | KILLED (1895 / 3 / 0) | store_spec: Store Get is nil for "a string" (no note); store_spec: Store Get is nil for "a number" (no note) +1 more |
| ST74 | noteOf: the key is used unvetted | KILLED (1885 / 5 / 8) | store_spec: Store Load with bad opts returns the store untouched and binds nothing: no opts; store_spec: Store Load with bad opts returns the store untouched and binds nothing: opts 42 +11 more |
| ST75 | noteOf: keys match in any letter case (DATA-004: exact keys only) | KILLED (1896 / 2 / 0) | store_spec: Store Get is nil for "Weird Status"; store_spec: Store Get is nil for "WEIRD STATUS" |
| ST76 | All: lists entries that are not notes | KILLED (1897 / 1 / 0) | store_spec: Store All and Count list and count the notes only, in a new table each time |
| ST77 | All: hands out the store's own notes table | KILLED (1897 / 1 / 0) | store_spec: Store All and Count list and count the notes only, in a new table each time |
| ST78 | All: before Load (raises) | KILLED (1882 / 0 / 16) | store_spec: Store Load with bad opts returns the store untouched and binds nothing: no opts; store_spec: Store Load with bad opts returns the store untouched and binds nothing: opts 42 +14 more |
| ST79 | Count: counts entries that are not notes | KILLED (1897 / 1 / 0) | store_spec: Store All and Count list and count the notes only, in a new table each time |
| ST80 | Setting: reads any stored name | KILLED (1897 / 1 / 0) | store_spec: Store settings (SET-002/003) read nil for a name that is not a setting, even one kept in the store |
| ST81 | Setting: before Load (raises) | KILLED (1897 / 0 / 1) | store_spec: Store Load leaves everything inert before the first Load |
| ST82 | SetSetting: a value of the wrong type is stored | KILLED (1892 / 6 / 0) | store_spec: Store settings (SET-002/003) refuse chatIcons = no, changing nothing; store_spec: Store settings (SET-002/003) refuse chatIcons = 0, changing nothing +4 more |
| ST83 | SetSetting: an unknown name is stored | KILLED (1895 / 2 / 1) | store_spec: Store settings (SET-002/003) refuse chatDots = false, changing nothing; store_spec: Store settings (SET-002/003) refuse future = 1, changing nothing +1 more |
| ST84 | SetSetting: before Load (raises) | KILLED (1897 / 0 / 1) | store_spec: Store Load leaves everything inert before the first Load |
| ST85 | SetSetting: tells about a value that did not change | KILLED (1897 / 1 / 0) | store_spec: Store OnChange says nothing about a refused save, a failed delete or a setting that did not change |
| ST86 | SetSetting: an unchanged value reports failure | KILLED (1897 / 1 / 0) | store_spec: Store OnChange says nothing about a refused save, a failed delete or a setting that did not change |
| ST87 | SetSetting: nobody is told | KILLED (1897 / 1 / 0) | store_spec: Store OnChange tells every subscriber, in order, about a save, a delete and a changed setting |
| ST88 | SetSetting: the value is not stored | KILLED (1895 / 3 / 0) | store_spec: Store settings (SET-002/003) store a changed toggle, which survives a Migrate round trip and a reload; store_spec: Store settings (SET-002/003) hand out the stored windows table, so a window keeps its position in it +1 more |
| ST89 | OnChange: a subscriber runs unwrapped | KILLED (1897 / 0 / 1) | store_spec: Store OnChange keeps a subscriber that throws from stopping the save or the others |
| ST90 | OnChange: a non-function is subscribed | KILLED (1898 / 0 / 1) | guard_ring: suite after_each |
| ST91 | notify: a subscriber added during a change hears it | KILLED (1897 / 1 / 0) | store_spec: Store OnChange calls a subscriber added during a change from the next change on |
| ST92 | Get: hands out a copy, not the stored note | KILLED (1897 / 1 / 0) | store_spec: Store Get returns the stored note itself |
| ST93 | Save: a new note reads the clock twice | KILLED (1897 / 1 / 0) | store_spec: Store Save stamps a new note's created and updated from one reading of the clock |
| ST94 | Load: binds the store before it is migrated (a failed migration leaves it bound) | KILLED (1897 / 1 / 0) | init_spec: Init ADDON_LOADED contains a failing migration, leaving the SavedVariables untouched and the store unbound |
| ST95 | capped: 0xC0 counts as a continuation byte | KILLED (1897 / 1 / 0) | store_spec: Store Save the comment limit (NOTE-007): 1000 characters, never cutting one starts a character at every byte from 0xC0 up, valid or not |
| IN01 | the frame is made on unsupported clients | KILLED (1891 / 7 / 0) | init_spec: Init on an unsupported client (NFR-013) does nothing at all with WOW_PROJECT_ID = WOW_PROJECT_CLASSIC; init_spec: Init on an unsupported client (NFR-013) does nothing at all with WOW_PROJECT_ID = WOW_PROJECT_WOWLABS +5 more |
| IN02 | no frame is ever made | KILLED (1863 / 27 / 8) | init_spec: Init at load (nothing registers at file load) makes one frame, listening to ADDON_LOADED and PLAYER_LOGIN only, its OnEvent a Guard wrapper; init_spec: Init ADDON_LOADED ignores another addon's, then loads the SavedVariables on its own +33 more |
| IN03 | ADDON_LOADED is not registered | KILLED (1884 / 11 / 3) | init_spec: Init at load (nothing registers at file load) makes one frame, listening to ADDON_LOADED and PLAYER_LOGIN only, its OnEvent a Guard wrapper; init_spec: Init ADDON_LOADED ignores another addon's, then loads the SavedVariables on its own +12 more |
| IN04 | PLAYER_LOGIN is not registered | KILLED (1875 / 18 / 5) | init_spec: Init at load (nothing registers at file load) makes one frame, listening to ADDON_LOADED and PLAYER_LOGIN only, its OnEvent a Guard wrapper; init_spec: Init ADDON_LOADED contains a failing migration, leaving the SavedVariables untouched and the store unbound +21 more |
| IN05 | OnEvent runs unwrapped | KILLED (1854 / 0 / 44) | init_spec: Init at load (nothing registers at file load) before_each; init_spec: Init at load (nothing registers at file load) before_each +42 more |
| IN06 | another addon's ADDON_LOADED loads the store | KILLED (1897 / 1 / 0) | init_spec: Init ADDON_LOADED ignores another addon's, then loads the SavedVariables on its own |
| IN07 | every ADDON_LOADED of its own loads the store again | KILLED (1896 / 2 / 0) | init_spec: Init ADDON_LOADED loads once: neither a later addon's ADDON_LOADED nor a second of its own loads again; init_spec: Init ADDON_LOADED contains a failing migration, leaving the SavedVariables untouched and the store unbound |
| IN08 | the store is never marked loaded | KILLED (1896 / 2 / 0) | init_spec: Init ADDON_LOADED loads once: neither a later addon's ADDON_LOADED nor a second of its own loads again; init_spec: Init ADDON_LOADED contains a failing migration, leaving the SavedVariables untouched and the store unbound |
| IN09 | the migrated store is not put back in PlayerCodexDB | KILLED (1895 / 3 / 0) | init_spec: Init ADDON_LOADED makes a fresh store on a first run and puts it in PlayerCodexDB; init_spec: Init across a reload (DATA-001, SET-003) keeps notes and settings: the saved table comes back at the next ADDON_LOADED +1 more |
| IN10 | a client mismatch is not noted | KILLED (1895 / 3 / 0) | init_spec: Init ADDON_LOADED keeps a store stamped retail untouched on forever and notes the mismatch for the debug report; init_spec: Init ADDON_LOADED keeps a store stamped forever untouched on retail and notes the mismatch for the debug report +1 more |
| IN11 | a client mismatch is noted for every store | KILLED (1896 / 2 / 0) | init_spec: Init ADDON_LOADED stamps an unstamped store with the client on forever; init_spec: Init ADDON_LOADED stamps an unstamped store with the client on retail |
| IN12 | a stamp that names no client is shown raw | KILLED (1897 / 1 / 0) | init_spec: Init ADDON_LOADED shows a stamp that names no client as unknown |
| IN13 | the client names are swapped | KILLED (1892 / 6 / 0) | init_spec: Init ADDON_LOADED ignores another addon's, then loads the SavedVariables on its own; init_spec: Init ADDON_LOADED makes a fresh store on a first run and puts it in PlayerCodexDB +4 more |
| IN14 | Store gets no clock | KILLED (1885 / 10 / 3) | init_spec: Init ADDON_LOADED ignores another addon's, then loads the SavedVariables on its own; init_spec: Init ADDON_LOADED makes a fresh store on a first run and puts it in PlayerCodexDB +11 more |
| IN15 | Store gets a canRead that reads everything | KILLED (1897 / 1 / 0) | init_spec: Init ADDON_LOADED gives Store the client's clock and Guard.CanRead |
| IN16 | a second PLAYER_LOGIN runs everything again | KILLED (1896 / 2 / 0) | init_spec: Init PLAYER_LOGIN runs the registrations once each, in Register order, with no arguments; init_spec: Init PLAYER_LOGIN configures the core once when PLAYER_LOGIN comes twice |
| IN17 | the registrations run before the core is configured | KILLED (1897 / 1 / 0) | init_spec: Init PLAYER_LOGIN configures Names, Format and Guard before the registrations run |
| IN18 | the registrations never run | KILLED (1885 / 12 / 1) | init_spec: Init ADDON_LOADED contains a failing migration, leaving the SavedVariables untouched and the store unbound; init_spec: Init PLAYER_LOGIN configures Names, Format and Guard before the registrations run +11 more |
| IN19 | a registration made during login runs twice (no snapshot) | KILLED (1897 / 1 / 0) | init_spec: Init Register runs a registration made by a registration once |
| IN20 | started is set after the registrations (one made during login never runs) | KILLED (1897 / 1 / 0) | init_spec: Init Register runs a registration made by a registration once |
| IN21 | a registration after login never runs | KILLED (1896 / 2 / 0) | init_spec: Init Register runs a registration made after PLAYER_LOGIN at once, contained; init_spec: Init Register runs a registration made by a registration once |
| IN22 | a registration runs unwrapped | KILLED (1896 / 1 / 1) | init_spec: Init PLAYER_LOGIN contains a throwing registration and still runs the others; init_spec: Init Register runs a registration made after PLAYER_LOGIN at once, contained |
| IN23 | Register accepts a taken name | KILLED (1897 / 1 / 0) | init_spec: Init Register refuses a bad name, a taken name or a non-function, keeping nothing |
| IN24 | Register never marks a name taken | KILLED (1897 / 1 / 0) | init_spec: Init Register refuses a bad name, a taken name or a non-function, keeping nothing |
| IN25 | Register accepts the empty name | KILLED (1897 / 1 / 0) | init_spec: Init Register refuses a bad name, a taken name or a non-function, keeping nothing |
| IN26 | Register accepts a name that is no string | KILLED (1897 / 1 / 0) | init_spec: Init Register refuses a bad name, a taken name or a non-function, keeping nothing |
| IN27 | Register accepts a non-function | KILLED (1897 / 1 / 0) | init_spec: Init Register refuses a bad name, a taken name or a non-function, keeping nothing |
| IN28 | Register reports failure | KILLED (1887 / 11 / 0) | init_spec: Init at load (nothing registers at file load) hooks nothing, calls no API, writes no global and starts nothing; init_spec: Init Register runs a registration made after PLAYER_LOGIN at once, contained +9 more |
| IN29 | Registered hands out its own list | KILLED (1897 / 1 / 0) | init_spec: Init Register lists the names in a new table each time |
| IN30 | the realm is not read at login | KILLED (1895 / 2 / 1) | init_spec: Init PLAYER_LOGIN reads the player's realm once, at login; init_spec: Init PLAYER_LOGIN configures the core in the documented order: realm, Names, Format, Guard +1 more |
| IN31 | Names is not configured | KILLED (1886 / 11 / 1) | init_spec: Init PLAYER_LOGIN configures Names, Format and Guard before the registrations run; init_spec: Init PLAYER_LOGIN reads the player's realm once, at login +10 more |
| IN32 | Names always gets the Forever form | KILLED (1894 / 4 / 0) | init_spec: Init PLAYER_LOGIN reads the player's realm once, at login; init_spec: Init PLAYER_LOGIN passes Names the realm form on Retail +2 more |
| IN33 | Names gets no player realm | KILLED (1893 / 5 / 0) | init_spec: Init PLAYER_LOGIN reads the player's realm once, at login; init_spec: Init PLAYER_LOGIN calls Names.Init once with the client's form, realm and Guard.CanRead, and it accepts them +3 more |
| IN34 | Names gets a canRead that reads everything | KILLED (1897 / 1 / 0) | init_spec: Init PLAYER_LOGIN calls Names.Init once with the client's form, realm and Guard.CanRead, and it accepts them |
| IN35 | Format is not configured | KILLED (1891 / 6 / 1) | init_spec: Init PLAYER_LOGIN configures Names, Format and Guard before the registrations run; init_spec: Init PLAYER_LOGIN calls Format.Init once with all four injections, and it accepts them (a missed call fails silently) +5 more |
| IN36 | Format gets no class colours | KILLED (1895 / 3 / 0) | init_spec: Init PLAYER_LOGIN configures Names, Format and Guard before the registrations run; init_spec: Init PLAYER_LOGIN calls Format.Init once with all four injections, and it accepts them (a missed call fails silently) +1 more |
| IN37 | Format gets no class names | KILLED (1893 / 5 / 0) | init_spec: Init PLAYER_LOGIN calls Format.Init once with all four injections, and it accepts them (a missed call fails silently); init_spec: Init PLAYER_LOGIN contains a failing core step and still configures the rest and runs the registrations: the realm +3 more |
| IN38 | Format gets no date | KILLED (1896 / 2 / 0) | init_spec: Init PLAYER_LOGIN calls Format.Init once with all four injections, and it accepts them (a missed call fails silently); purity_spec: purity Init reads exactly its wiring's globals, besides Lua's own |
| IN39 | Format gets a canRead that reads everything | KILLED (1897 / 1 / 0) | init_spec: Init PLAYER_LOGIN calls Format.Init once with all four injections, and it accepts them (a missed call fails silently) |
| IN40 | Guard is not started | KILLED (1890 / 7 / 1) | init_spec: Init ADDON_LOADED contains a failing migration, leaving the SavedVariables untouched and the store unbound; init_spec: Init PLAYER_LOGIN configures Names, Format and Guard before the registrations run +6 more |
| IN41 | the realm step is not wrapped on its own | KILLED (1897 / 1 / 0) | init_spec: Init PLAYER_LOGIN contains a failing core step and still configures the rest and runs the registrations: the realm |
| IN42 | the Names step is not wrapped on its own | KILLED (1897 / 1 / 0) | init_spec: Init PLAYER_LOGIN contains a failing core step and still configures the rest and runs the registrations: Names.Init |
| IN43 | the Format step is not wrapped on its own | KILLED (1897 / 1 / 0) | init_spec: Init PLAYER_LOGIN contains a failing core step and still configures the rest and runs the registrations: Format.Init |
| IN44 | the Guard step is not wrapped on its own | KILLED (1897 / 1 / 0) | init_spec: Init PLAYER_LOGIN contains a failing core step and still configures the rest and runs the registrations: Guard.Start |
| IN45 | Guard starts before Names and Format | KILLED (1896 / 1 / 2) | init_spec: Init PLAYER_LOGIN configures the core in the documented order: realm, Names, Format, Guard; init_spec: Init PLAYER_LOGIN contains a failing core step and still configures the rest and runs the registrations: Guard.Start +1 more |
| IN46 | a failed load is retried by a repeated ADDON_LOADED | KILLED (1897 / 1 / 0) | init_spec: Init ADDON_LOADED contains a failing migration, leaving the SavedVariables untouched and the store unbound |
| IN47 | Format gets no canRead (Format.Init refuses, silently) | KILLED (1893 / 5 / 0) | init_spec: Init PLAYER_LOGIN configures Names, Format and Guard before the registrations run; init_spec: Init PLAYER_LOGIN calls Format.Init once with all four injections, and it accepts them (a missed call fails silently) +3 more |
| IN48 | Names gets no canRead (Names.Init refuses, silently) | KILLED (1889 / 9 / 0) | init_spec: Init PLAYER_LOGIN configures Names, Format and Guard before the registrations run; init_spec: Init PLAYER_LOGIN reads the player's realm once, at login +7 more |
| IN49 | Names gets no surname form (Forever keys by realm) | KILLED (1892 / 6 / 0) | init_spec: Init PLAYER_LOGIN configures Names, Format and Guard before the registrations run; init_spec: Init PLAYER_LOGIN calls Names.Init once with the client's form, realm and Guard.CanRead, and it accepts them +4 more |
| F22 | the SavedVariables are assigned before the files run | KILLED (1897 / 1 / 0) | ui_spec: ui.load options assigns the SavedVariables after the files ran and before ADDON_LOADED, as a copy |
| F23 | the SavedVariables are the spec's own table, not a copy | KILLED (1897 / 1 / 0) | ui_spec: ui.load options assigns the SavedVariables after the files ran and before ADDON_LOADED, as a copy |
| F24 | ADDON_LOADED carries no containsBindings | KILLED (1897 / 1 / 0) | ui_spec: ui.load options loads the files with the addon name, then fires ADDON_LOADED(name, false) and PLAYER_LOGIN |
| F25 | login = false still fires the login events | KILLED (1878 / 14 / 6) | ui_spec: ui.load options with login = false assigns the SavedVariables but fires neither event; init_spec: Init at load (nothing registers at file load) makes one frame, listening to ADDON_LOADED and PLAYER_LOGIN only, its OnEvent a Guard wrapper +18 more |
| F26 | the SavedVariables are logged as the addon's write | KILLED (1888 / 10 / 0) | ui_spec: ui.load options does not log the SavedVariables as the addon's write; init_spec: Init at load (nothing registers at file load) hooks nothing, calls no API, writes no global and starts nothing +8 more |
| F27 | a saved false is not assigned | KILLED (1897 / 1 / 0) | ui_spec: ui.load options leaves what the files set when the saved file has no such variable, and replaces it when it has |
| F28 | filesBefore includes the entry itself | KILLED (1864 / 34 / 0) | ui_spec: ui.load options lists the TOC files before an entry, and raises for one not in the TOC; guard_spec: Guard loading makes no restriction query and creates no frame +32 more |
| F29 | filesBefore returns every file for an entry not in the TOC | KILLED (1897 / 1 / 0) | ui_spec: ui.load options lists the TOC files before an entry, and raises for one not in the TOC |
| F30 | Menu.ModifyMenu's registrations are not exposed | KILLED (1894 / 3 / 1) | ui_spec: API fakes Menu.ModifyMenu keeps each registration in fake.menuCallbacks under its tag; init_spec: Init PLAYER_LOGIN still registers everything during a restriction (a reload in a battleground, SAFE-009) +2 more |
| F31 | the client has no RAID_CLASS_COLORS | KILLED (1893 / 1 / 4) | ui_spec: class tables RAID_CLASS_COLORS and LOCALIZED_CLASS_NAMES_MALE as classes.lua builds them, fresh per load, on forever; ui_spec: class tables RAID_CLASS_COLORS and LOCALIZED_CLASS_NAMES_MALE as classes.lua builds them, fresh per load, on retail +3 more |

### Test-quality review, iteration 1 (CH92-CH97)

The review found untrappable reads in the three handler wrappers (A1-A3: a nil comparison,
a `type()` and a truth test on an argument, placed before `ChatHover.Show` / `Hide`) and one
unpinned state leak (B3: `active = owner` before a note exists). The A mutants are the
SAFE-009 gap TASK-010 had: while chat is locked the arguments are secret, no spy sees such a
read (spec/helpers/secret.lua), so they survived the whole suite. They are now CH92-CH94, and
the fix is the one TASK-010 found: `rules.lockFirst` rows for every ChatHover entry point in
spec/static_spec.lua (Show starts with `if Guard.IsChatLocked() then return end`; the
enterEvent, enterScript and leave wrappers consist of only their hand-off). The rule needed
no extension: the wrappers end in `end, Guard.PassThrough)` at column 0, the same shape as
ChatDecor's closures. Hide has no row: it reads no value from the game. A4 and A5 (a read of
linkData or owner before the lock check) were already killed by the vetOrder rows, and are CH96
and CH97 now, killed by the lock-first row as well.

B3 was not a defect: the shipped Show records `active` after `SetOwner`, once there is a note,
so no code changed. It was unpinned: the "leaves alone ..." spec hovered a noted player first.
CH95 is killed by a new spec, one case per path that shows nothing (an unnoted player, an item
link, an unreadable link, a hover while locked): a tooltip the chat frame owns must survive the
hover and the leave after it. Only the first two cases can fail on CH95 (the other two return
before the mutated line) but they pin those early returns against moving the assignment up.

Ran with `MUTATE_SPECS` scoped to chat_hover, note_tooltip, static, purity, globals, init and
the harness specs (a 573-test baseline): 6 / 6 KILLED. The minor findings (B1 the Init name,
C16 the fake's forced width, the fake's comment, loops inside specs) are not fixed here.

### Fresh probes (the plan's self-review and the executor's)

Applied as an ad hoc catalog (`tools/mutate.sh --catalog <scratch>.lua`, one baseline).
P01-P19 are the plan's (§8.5; P04 and P05 became IN46 and ST95), P20-P29 the executor's. P27
was first written as `note.updated = note.created == t and nil or t`, which is always `t`
in Lua (`x and nil or y` is `y`) and so survived as no change at all; rewritten with an
`if` it is KILLED.

| Probe | Bug | After | Killed by |
| --- | --- | --- | --- |
| P01 | capped: the first byte never counts | KILLED (1881 / 17 / 0) | store_spec: Store Save the comment limit (NOTE-007): 1000 characters, never cutting one cuts 1001 ASCII characters to 1000; store_spec: Store Save the comment limit (NOTE-007): 1000 characters, never cutting one counts a 2-byte e acute as one character: keeps 1000, cuts 1001 to 1000 +15 more |
| P08 | level: 1 refused | KILLED (1897 / 1 / 0) | store_spec: Store Save accepts level 1 and large whole levels |
| P09 | Delete: notify before the removal | KILLED (1897 / 1 / 0) | store_spec: Store OnChange runs after the change, so a subscriber reads the new state |
| P10 | Registered: entries instead of names | KILLED (1895 / 3 / 0) | init_spec: Init Register runs a registration made by a registration once; init_spec: Init Register refuses a bad name, a taken name or a non-function, keeping nothing +1 more |
| P11 | Setting before Load returns the default | KILLED (1897 / 1 / 0) | store_spec: Store Load leaves everything inert before the first Load |
| P12 | a new note's name upper-cased | KILLED (1849 / 49 / 0) | store_spec: Store Save creates a neutral note with an empty comment, the key as name, stamped now, from codex; store_spec: Store Save ignores created, updated and fields it does not know +47 more |
| P13 | the mismatch note shows CLIENT | KILLED (1896 / 2 / 0) | init_spec: Init ADDON_LOADED keeps a store stamped retail untouched on forever and notes the mismatch for the debug report; init_spec: Init ADDON_LOADED keeps a store stamped forever untouched on retail and notes the mismatch for the debug report |
| P14 | notify walks the live list | KILLED (1897 / 1 / 0) | store_spec: Store OnChange calls a subscriber added during a change from the next change on |
| P15 | noteOf: a key that is no string is looked up | KILLED (1897 / 1 / 0) | store_spec: Store Get is nil for 12 (a table under a number key) |
| P16 | SetSetting: any non-nil value | KILLED (1893 / 5 / 0) | store_spec: Store settings (SET-002/003) refuse chatIcons = no, changing nothing; store_spec: Store settings (SET-002/003) refuse chatIcons = 0, changing nothing +3 more |
| P17 | repair: a missing name becomes ? | KILLED (1895 / 3 / 0) | store_spec: Store Migrate notes (DATA-011) repairs one field and nothing else: no name; store_spec: Store Migrate notes (DATA-011) repairs one field and nothing else: blank name +1 more |
| P18 | Format.Init before Names.Init | KILLED (1897 / 1 / 0) | init_spec: Init PLAYER_LOGIN configures the core in the documented order: realm, Names, Format, Guard |
| P19 | filesBefore returns every file for a found entry | KILLED (1864 / 34 / 0) | ui_spec: ui.load options lists the TOC files before an entry, and raises for one not in the TOC; guard_spec: Guard loading makes no restriction query and creates no frame +32 more |
| P20 | Load returns the store as given, not the migrated one | KILLED (1886 / 2 / 10) | store_spec: Store settings (SET-002/003) store a changed toggle, which survives a Migrate round trip and a reload; store_spec: Store settings (SET-002/003) refuse chatDots = false, changing nothing +10 more |
| P21 | capped: cuts one byte early | KILLED (1881 / 17 / 0) | store_spec: Store Save the comment limit (NOTE-007): 1000 characters, never cutting one cuts 1001 ASCII characters to 1000; store_spec: Store Save the comment limit (NOTE-007): 1000 characters, never cutting one counts a 2-byte e acute as one character: keeps 1000, cuts 1001 to 1000 +15 more |
| P22 | Migrate: the version is left as read | KILLED (1876 / 22 / 0) | store_spec: Store Migrate makes a fresh version 1 store of nil; store_spec: Store Migrate makes a fresh version 1 store of {} +20 more |
| P23 | Register runs fn at once even before login | KILLED (1878 / 20 / 0) | init_spec: Init at load (nothing registers at file load) hooks nothing, calls no API, writes no global and starts nothing; init_spec: Init ADDON_LOADED contains a failing migration, leaving the SavedVariables untouched and the store unbound +18 more |
| P24 | Save: fields that are not a table are indexed | KILLED (1897 / 0 / 1) | store_spec: Store Save saves with fields that are not a table |
| P25 | the Store gets no client | KILLED (1891 / 7 / 0) | init_spec: Init ADDON_LOADED ignores another addon's, then loads the SavedVariables on its own; init_spec: Init ADDON_LOADED makes a fresh store on a first run and puts it in PlayerCodexDB +5 more |
| P26 | SetSetting: windows replaced by a copy | KILLED (1897 / 1 / 0) | store_spec: Store settings (SET-002/003) hand out the stored windows table, so a window keeps its position in it |
| P27 | Save: updated not stamped on a new note (only on merge) | KILLED (1847 / 51 / 0) | store_spec: Store Save creates a neutral note with an empty comment, the key as name, stamped now, from codex; store_spec: Store Save stores every field it is given +49 more |
| P28 | assign logs the write | KILLED (1888 / 10 / 0) | ui_spec: ui.load options does not log the SavedVariables as the addon's write; init_spec: Init at load (nothing registers at file load) hooks nothing, calls no API, writes no global and starts nothing +8 more |
| P29 | no LOCALIZED_CLASS_NAMES_MALE | KILLED (1890 / 4 / 4) | ui_spec: class tables RAID_CLASS_COLORS and LOCALIZED_CLASS_NAMES_MALE as classes.lua builds them, fresh per load, on forever; ui_spec: class tables RAID_CLASS_COLORS and LOCALIZED_CLASS_NAMES_MALE as classes.lua builds them, fresh per load, on retail +6 more |

### Equivalent mutants (not in the catalog)

Each was applied in an ad hoc catalog and SURVIVED (1898 / 0 / 0), as expected:

| Mutant | Why it is equivalent |
| --- | --- |
| Save: `if value ~= nil` for `if value` (P02) | no accept function returns `false` |
| Init: `CLIENT` without the final `or nil` (P03) | `CLIENT` is read only on a supported client, where it is a name; elsewhere `false` and `nil` both stamp nothing |
| Migrate: `from > Store.VERSION and from or Store.VERSION` for `math.max` (P06) | the same value for every number |
| onEvent: `event ~= "PLAYER_LOGIN"` for `event == "ADDON_LOADED"` (P07) | the frame registers exactly those two events (init_spec pins that) |
| capped: `b >= 192` for `b > 191` (P30) | the same test on whole bytes (`b > 192` is not equivalent: ST95) |
| Count: its own filtered loop instead of going through `All` (P31) | the same set of notes |
| Migrate: `type(step) == "function"` for `if step` (P32) | `STEPS` holds functions or nothing |

### Limits

- Moving `canRead(key)` after `db.notes[key]` in `noteOf` or `Save` cannot be trapped in
  Lua 5.1: a secret used as a table key is a raw operation. The vet-order rule (static_spec,
  four Store entries) reads the source for that order, and ST53, ST59, ST60 and ST74 keep it.
- The SavedVariables order (files, then the SavedVariables, then `ADDON_LOADED`) is C-side;
  the fake follows warcraft.wiki.gg and `AddOnsDocumentation.lua` (DR-010 in-game checklist).

### TASK-005 validation, iteration 1

The test-quality review applied 105 fresh mutants and found 11 real survivors (89 killed,
5 equivalent); the security review found a freeze. Fixed and added to the catalog under new
ids. All were run in four parallel `MUTATE_TIMEOUT=120 tools/mutate.sh --catalog
spec/mutants.lua ...` groups on the suite of 1972 tests (own copy and baseline each); the
"killed by" column is a TAP run of the same mutants.

| Review mutant | Now | What pins it |
| --- | --- | --- |
| A06 finite accepts -inf | ST96 | a note with a -infinite created, and one with a -infinite updated |
| A07 updated repaired from created | ST97 | a valid created beside a missing, NaN or -infinite updated |
| A12 a false client stamp is unstamped | ST98 | Store.Migrate and Init with a stamp of false |
| A25 Save notifies before the stamp | ST99 | a subscriber reads `updated` of the save it is told about |
| A29 SetSetting drops the name check | ST100 | `future = nil`, and `theme = nil` on the newer-version fixture (no deletion, no event) |
| B10 the mismatch note shows any string | IN50 | a stamp of another client's name, a long string, "" and "Forever" show as unknown |
| B11 the mismatch test is truthy | IN51 | a stamp of false is noted |
| B26 the name is compared without case | IN52 | ADDON_LOADED("playercodex") and ("PLAYERCODEX") do not load |
| B27 the SavedVariables are kept when not nil | IN53 | SavedVariables of 42, "x" and true become a fresh store |
| D02 the addon name is hard-coded | IN54 | an addon loaded as "PlayerCodex-main" (ui.load's new `name` option) |
| D07 a comment cannot be cleared | ST101 | Save with comment "" clears a saved comment, and starts a new note with "" |

**The hang (security-reviewer-iter1-1).** A stored `version` of -1e6 ran the step loop a
million times, -1e10 billions of times, and -1e16 or lower for ever (`from + 1 == from`
from 2^53 on): the login froze, and the file survived to freeze the next one. Migrate now
reads a negative version as unversioned. Every shape (-1e6, -1e10, -2^53, -1e16, -1e300,
-0.5, 1.5, NaN, +-infinity, "1", a table) is run through `budget.within`
(spec/helpers/budget.lua: a count hook of 200 000 Lua instructions, with the JIT off for the
call, as a compiled loop calls no hook) with the notes checked, and with a stubbed
`Store.VERSION = 3` and steps (all three run, from the first); the whole numbers above
VERSION (100, 2^53, 1e16, 1e300) are kept as a newer store with no step run. Before this
change a hang was found only by the 300 s timeout (A01, the fractional-version mutant, died
that way, as -infinity then looped for ever). ST102 drops the `from < 0` clause, ST103 the
whole-number test, ST104 narrows the clause to -1e9 (-1e6 still loops a million times), ST105
sends a negative version to VERSION (no step runs). ST02 and ST03 got the new `old` text.

**The helpers.** F32-F38 mutate `budget.within` (the budget_spec spins a loop of 1e8 rounds
that ends by itself when compiled, so a broken helper fails a spec instead of hanging it), and
F39-F41 ui.load's and load_addon's `name` option. F22 and F24 got the new `old` text
(ui.lua passes the name); both were rerun and killed.

**init_spec's scope.** boot() loads the core only (`ui.filesBefore("Core/Init.lua")` plus
Init), so the Integrations files that TASK-010, 011 and 012 add (they register through
`Init.Register` and hook the client when they run) do not change the registry counts of the
boot, ADDON_LOADED, PLAYER_LOGIN, Register and reload groups. The at-load group (nothing
registers at file load) and the unsupported-client groups load the whole TOC (`bootAll`).
The supported-client control (the same probe hooks every registry once) moved out of the
unsupported-client group into its own. The suite's IN01-IN54 were rerun after the change.

| Mutant | Bug | After | Killed by |
| --- | --- | --- | --- |
| ST96 | finite: -infinity is a valid stamp | KILLED (1968 / 2 / 0) | Store Migrate notes (DATA-011) repairs a -infinite created and keeps the other stamp; Store Migrate notes (DATA-011) repairs a -infinite updated and keeps the other stamp |
| ST97 | repair: a broken updated becomes the created stamp, not 0 | KILLED (1967 / 3 / 0) | Store Migrate notes (DATA-011) repairs a -infinite updated and keeps the other stamp; Store Migrate notes (DATA-011) repairs a NaN updated and keeps the other stamp +1 more |
| ST98 | Migrate: a client stamp of false counts as unstamped | KILLED (1968 / 2 / 0) | Init ADDON_LOADED shows a stamp that is false as unknown, notes it, and keeps it; Store Migrate client stamp (DATA-013) reports a stamp of false, and keeps it: it is a stamp, not an unstamped store |
| ST99 | Save: subscribers are told before the updated stamp is set | KILLED (1969 / 1 / 0) | Store OnChange runs after the stamp, so a subscriber reads the time of the save it is told about |
| ST100 | SetSetting: a name that is not a setting is accepted with a nil value | KILLED (1968 / 2 / 0) | Store settings (SET-002/003) refuse future = nil, changing nothing; Store settings (SET-002/003) refuse to delete a setting of a newer version: nil, for a name that is not a setting, changes nothing |
| ST101 | comment: the empty string is refused (a comment cannot be cleared) | KILLED (1969 / 1 / 0) | Store Save clears a comment given as the empty string, and only the comment |
| ST102 | Migrate: a negative stored version is kept (the step loop runs for billions of rounds, or for ever) | KILLED (1962 / 10 / 0) | Store Migrate versions reads a negative million version as unversioned and makes it 1, keeping every note; Store Migrate versions reads a negative ten billion version as unversioned and makes it 1, keeping every note +8 more |
| ST103 | Migrate: a fractional, NaN or infinite stored version is kept | KILLED (1967 / 5 / 0) | Store Migrate versions reads a fractional (1.5) version as unversioned and makes it 1, keeping every note; Store Migrate versions reads an infinite version as unversioned and makes it 1, keeping every note +3 more |
| ST104 | Migrate: only a version below -1e9 is unversioned (a million rounds for -1e6) | KILLED (1970 / 2 / 0) | Store Migrate versions reads a negative million version as unversioned and makes it 1, keeping every note; Store Migrate steps runs every step, from the first, for a negative million version, in a bounded time |
| ST105 | Migrate: a negative stored version skips every step (as a current one) | KILLED (1966 / 6 / 0) | Store Migrate steps runs every step, from the first, for a negative (-3) version, in a bounded time; Store Migrate steps runs every step, from the first, for a negative million version, in a bounded time +4 more |
| IN50 | the mismatch note shows any string stamp as it is | KILLED (1968 / 4 / 0) | Init ADDON_LOADED shows a stamp that is another client's name as unknown, notes it, and keeps it; Init ADDON_LOADED shows a stamp that is a long string as unknown, notes it, and keeps it +2 more |
| IN51 | a client stamp of false is no mismatch (truthy test) | KILLED (1971 / 1 / 0) | Init ADDON_LOADED shows a stamp that is false as unknown, notes it, and keeps it |
| IN52 | ADDON_LOADED's name is compared without case | KILLED (1970 / 2 / 0) | Init ADDON_LOADED ignores an addon named "playercodex", as it is not this one; Init ADDON_LOADED ignores an addon named "PLAYERCODEX", as it is not this one |
| IN53 | the SavedVariables are replaced only when there is none (a non-table stays) | KILLED (1969 / 3 / 0) | Init ADDON_LOADED replaces SavedVariables that are not a table (42) with a fresh store; Init ADDON_LOADED replaces SavedVariables that are not a table ("x") with a fresh store +1 more |
| IN54 | the addon name is hard-coded, not the one the client reports | KILLED (1971 / 1 / 0) | Init ADDON_LOADED waits for the name its files were given, whatever the folder is called |
| F32 | the compiler stays on (a compiled loop runs to its end, no hook sees it) | KILLED (1969 / 3 / 0) | budget.within returns false for a long loop the compiler would run to its end in no time; budget.within lets a short loop finish and a longer one run out, by the budget it is given +1 more |
| F33 | the hook is left set after the call | KILLED (1962 / 7 / 4) | Store Load; Store Save ignores an invalid level = 0 on an existing note +8 more |
| F34 | an error the function raises reads as running out of budget | KILLED (1971 / 1 / 0) | budget.within raises what the function raises, as it was raised |
| F35 | the compiler is left off after the call | KILLED (1969 / 3 / 0) | budget.within leaves the hook and the compiler as they were (on) when the function finishes; budget.within leaves the hook and the compiler as they were (on) when the function runs out +1 more |
| F36 | the budget argument is ignored | KILLED (1971 / 1 / 0) | budget.within lets a short loop finish and a longer one run out, by the budget it is given |
| F37 | trailing nil results are lost | KILLED (1971 / 1 / 0) | budget.within returns true and what the function returns, trailing nils included |
| F38 | the default budget is two billion instructions | KILLED (1970 / 2 / 0) | budget.within returns false for a long loop the compiler would run to its end in no time; budget.within has a default budget that a thousand steps fit in and a million do not |
| F39 | ui.load does not pass the name to the files | KILLED (1970 / 2 / 0) | Init ADDON_LOADED waits for the name its files were given, whatever the folder is called; ui.load options with name, hands the files that folder name and fires ADDON_LOADED with it |
| F40 | ADDON_LOADED always names PlayerCodex | KILLED (1971 / 1 / 0) | ui.load options with name, hands the files that folder name and fires ADDON_LOADED with it |
| F41 | load_addon ignores the name it is given | KILLED (1970 / 2 / 0) | Init ADDON_LOADED waits for the name its files were given, whatever the folder is called; ui.load options with name, hands the files that folder name and fires ADDON_LOADED with it |

Rerun after these changes, all KILLED: ST01-ST95, IN01-IN49, F22-F31 (154), F01-F21 and
CL01-CL26 (47: the helpers changed), and the 25 above.

## Mutants added by TASK-010

ChatDecor (CD, `PlayerCodex/Integrations/ChatDecor.lua`; CD38 the TOC line). Run as one
`tools/mutate.sh --catalog spec/mutants.lua CD01 ... CD42` group on a passing baseline of
2037 tests, next to a rerun of IN01-IN54: the TOC gained its first integration, and
init_spec's `bootAll()` (the at-load group, the unsupported-client helper) now loads it, so
the Init family had to stay killed with ChatDecor in the tree. The summary is the full suite
with the mutant applied (successes / failures / errors); the killing tests were read off a TAP
run of chatdecor, static, purity, globals, init and sanity specs ("+N more" counts the rest).

The SAFE-009 proof is the "while chat is locked" group: with `Guard.IsChatLocked()` true it
calls both registered wrappers and both entry points with typed secret sentinels in every
argument, and asserts zero calls to `Guard.CanRead`/`CanReadAll`, every `Names` and every
`Store` function (spies, `Store.Setting` included), no change to the fake's
`canaccessvalue`/`issecretvalue` counters, and `rawequal` results. A positive control shows the
same spies do see the unlocked path. CD16 and CD21 (the lock check moved below the first
argument read) and CD40 (the setting read before the lock) are killed by it.

CD18 and CD19 drop one of DecorateSender's two `Guard.CanRead` calls. `Names`, `Store.Get` and
`Decorate` re-vet downstream, so nothing observable changes; only the vet-order rows in
static_spec kill them. That is what the rule is for (a raw compare or key use of a secret
cannot be trapped in Lua 5.1).

The plan was written against TASK-005 before its merge; main already had init_spec's core
boot (`boot()`/`bootAll()`), so the plan's §4 step was skipped. No catalog id collided
(CD was unused). The chat filter fakes in `spec/helpers/apis.lua` were checked against
`Blizzard_ChatFrameBase/Shared/ChatFrameFilters.lua:36-42, 57-71, 115-119, 138-171` (Forever
1.60.1) and left as they are: they already follow the client.

| Mutant | Bug | After | Killed by |
| --- | --- | --- | --- |
| CD01 | paused: the chat lock is ignored (CHAT-008) | KILLED (2033 / 4 / 0) | chatdecor_spec: ChatDecor registration (D1, D10) registers during a restriction and decorates once it ends, with nothing else done (CHAT-009); chatdecor_spec: ChatDecor while chat is locked (SAFE-009, CHAT-008/009) the entry points return every argument untouched before reading any of them (AC4); chatdecor_spec: ChatDecor while chat is locked (SAFE-009, CHAT-008/009) a restriction pauses sender and system lines, and its end resumes both; chatdecor_spec: ChatDecor while chat is locked (SAFE-009, CHAT-008/009) pauses on the provisional lock, before the re-check |
| CD02 | paused: the chatIcons setting is ignored | KILLED (2033 / 4 / 0) | chatdecor_spec: ChatDecor the setting and the store chat icons off: sender and system lines stay plain; on again: decorated, no reload; chatdecor_spec: ChatDecor the setting and the store a setting that is not there (the store never loaded) counts as off; chatdecor_spec: ChatDecor while chat is locked (SAFE-009, CHAT-008/009) positive control: the same spies see the unlocked path; globals_spec: global hygiene creates none while ChatDecor decorates sender names and system lines |
| CD03 | paused: locked and icons off must both hold | KILLED (2029 / 8 / 0) | chatdecor_spec: ChatDecor registration (D1, D10) registers during a restriction and decorates once it ends, with nothing else done (CHAT-009); chatdecor_spec: ChatDecor the setting and the store chat icons off: sender and system lines stay plain; on again: decorated, no reload; chatdecor_spec: ChatDecor the setting and the store a setting that is not there (the store never loaded) counts as off; chatdecor_spec: ChatDecor while chat is locked (SAFE-009, CHAT-008/009) the entry points return every argument untouched before reading any of them (AC4) +4 more |
| CD04 | paused: a setting that is not there counts as on | KILLED (2036 / 1 / 0) | chatdecor_spec: ChatDecor the setting and the store a setting that is not there (the store never loaded) counts as off |
| CD05 | statusOf: a nil key is looked up | KILLED (2035 / 2 / 0) | chatdecor_spec: ChatDecor sender names on forever (CHAT-001/011, COMPAT-001) makes no lookup for an empty sender and finds no note for a Battle.net one; chatdecor_spec: ChatDecor sender names on retail (CHAT-001/011, COMPAT-001) makes no lookup for an empty sender and finds no note for a Battle.net one |
| CD06 | statusOf: an unnoted key indexes nil | KILLED (2034 / 2 / 26) | guard_ring: suite after_each; guard_ring: suite after_each; guard_ring: suite after_each; guard_ring: suite after_each +24 more |
| CD07 | statusOf: the note itself instead of its status | KILLED (2003 / 34 / 0) | chatdecor_spec: ChatDecor registration (D1, D10) registers during a restriction and decorates once it ends, with nothing else done (CHAT-009); chatdecor_spec: ChatDecor sender names on forever (CHAT-001/011, COMPAT-001) CHAT_MSG_SAY: the status icon before a noted sender's name, none for others; chatdecor_spec: ChatDecor sender names on forever (CHAT-001/011, COMPAT-001) CHAT_MSG_YELL: the status icon before a noted sender's name, none for others; chatdecor_spec: ChatDecor sender names on forever (CHAT-001/011, COMPAT-001) CHAT_MSG_WHISPER: the status icon before a noted sender's name, none for others +30 more |
| CD08 | Decorate: text is not vetted | KILLED (2035 / 1 / 1) | chatdecor_spec: ChatDecor unreadable values (CHAT-010, SAFE-005/006) Decorate returns a secret text unchanged and vetted; static_spec: vet order ChatDecor.Decorate vets text with Guard.CanRead before any other use |
| CD09 | Decorate: text that is no string is searched | KILLED (2034 / 0 / 3) | chatdecor_spec: ChatDecor sender names on forever (CHAT-001/011, COMPAT-001) returns a name that is no string as it is; chatdecor_spec: ChatDecor sender names on retail (CHAT-001/011, COMPAT-001) returns a name that is no string as it is; chatdecor_spec: ChatDecor Decorate (D5) prefixes the icon of each status, and refuses anything else |
| CD10 | Decorate: an unknown status is concatenated | KILLED (2033 / 2 / 30) | guard_ring: suite after_each; guard_ring: suite after_each; guard_ring: suite after_each; guard_ring: suite after_each +25 more |
| CD11 | Decorate: not idempotent (COMPAT-003) | KILLED (2033 / 4 / 0) | chatdecor_spec: ChatDecor sender names on forever (CHAT-001/011, COMPAT-001) run twice on its own output, adds no second icon (AC2, COMPAT-003); chatdecor_spec: ChatDecor sender names on retail (CHAT-001/011, COMPAT-001) run twice on its own output, adds no second icon (AC2, COMPAT-003); chatdecor_spec: ChatDecor system lines (CHAT-002) is stateless: a second run adds nothing; chatdecor_spec: ChatDecor Decorate (D5) an icon anywhere in the text counts, a colour-wrapped one too |
| CD12 | Decorate: only an icon at the very start counts | KILLED (2036 / 1 / 0) | chatdecor_spec: ChatDecor Decorate (D5) an icon anywhere in the text counts, a colour-wrapped one too |
| CD13 | Decorate: the icon after the name | KILLED (2003 / 34 / 0) | chatdecor_spec: ChatDecor registration (D1, D10) registers during a restriction and decorates once it ends, with nothing else done (CHAT-009); chatdecor_spec: ChatDecor sender names on forever (CHAT-001/011, COMPAT-001) CHAT_MSG_SAY: the status icon before a noted sender's name, none for others; chatdecor_spec: ChatDecor sender names on forever (CHAT-001/011, COMPAT-001) CHAT_MSG_YELL: the status icon before a noted sender's name, none for others; chatdecor_spec: ChatDecor sender names on forever (CHAT-001/011, COMPAT-001) CHAT_MSG_WHISPER: the status icon before a noted sender's name, none for others +30 more |
| CD14 | Decorate: always the positive icon | KILLED (2007 / 30 / 0) | chatdecor_spec: ChatDecor sender names on forever (CHAT-001/011, COMPAT-001) CHAT_MSG_SAY: the status icon before a noted sender's name, none for others; chatdecor_spec: ChatDecor sender names on forever (CHAT-001/011, COMPAT-001) CHAT_MSG_YELL: the status icon before a noted sender's name, none for others; chatdecor_spec: ChatDecor sender names on forever (CHAT-001/011, COMPAT-001) CHAT_MSG_WHISPER: the status icon before a noted sender's name, none for others; chatdecor_spec: ChatDecor sender names on forever (CHAT-001/011, COMPAT-001) CHAT_MSG_GUILD: the status icon before a noted sender's name, none for others +23 more |
| CD15 | Decorate: a fixed-size icon, not the chat font height (CHAT-003) | KILLED (2002 / 35 / 0) | chatdecor_spec: ChatDecor registration (D1, D10) registers during a restriction and decorates once it ends, with nothing else done (CHAT-009); chatdecor_spec: ChatDecor sender names on forever (CHAT-001/011, COMPAT-001) CHAT_MSG_SAY: the status icon before a noted sender's name, none for others; chatdecor_spec: ChatDecor sender names on forever (CHAT-001/011, COMPAT-001) CHAT_MSG_YELL: the status icon before a noted sender's name, none for others; chatdecor_spec: ChatDecor sender names on forever (CHAT-001/011, COMPAT-001) CHAT_MSG_WHISPER: the status icon before a noted sender's name, none for others +31 more |
| CD16 | DecorateSender: the lock check moved below the first argument read (SAFE-009) | KILLED (2034 / 3 / 0) | chatdecor_spec: ChatDecor while chat is locked (SAFE-009, CHAT-008/009) the entry points return every argument untouched before reading any of them (AC4); static_spec: vet order ChatDecor.DecorateSender vets sender with Guard.CanRead before any other use; static_spec: vet order ChatDecor.DecorateSender vets nameText with Guard.CanRead before any other use |
| CD17 | DecorateSender: never paused | KILLED (2027 / 8 / 2) | chatdecor_spec: ChatDecor registration (D1, D10) registers during a restriction and decorates once it ends, with nothing else done (CHAT-009); chatdecor_spec: ChatDecor the setting and the store chat icons off: sender and system lines stay plain; on again: decorated, no reload; chatdecor_spec: ChatDecor the setting and the store a setting that is not there (the store never loaded) counts as off; chatdecor_spec: ChatDecor while chat is locked (SAFE-009, CHAT-008/009) the entry points return every argument untouched before reading any of them (AC4) +6 more |
| CD18 | DecorateSender: the sender is not vetted | KILLED (2036 / 1 / 0) | static_spec: vet order ChatDecor.DecorateSender vets sender with Guard.CanRead before any other use |
| CD19 | DecorateSender: the name is not vetted | KILLED (2036 / 1 / 0) | static_spec: vet order ChatDecor.DecorateSender vets nameText with Guard.CanRead before any other use |
| CD20 | DecorateSender: the key from the name text (CHAT-011) | KILLED (2007 / 30 / 0) | chatdecor_spec: ChatDecor registration (D1, D10) registers during a restriction and decorates once it ends, with nothing else done (CHAT-009); chatdecor_spec: ChatDecor sender names on forever (CHAT-001/011, COMPAT-001) CHAT_MSG_SAY: the status icon before a noted sender's name, none for others; chatdecor_spec: ChatDecor sender names on forever (CHAT-001/011, COMPAT-001) CHAT_MSG_YELL: the status icon before a noted sender's name, none for others; chatdecor_spec: ChatDecor sender names on forever (CHAT-001/011, COMPAT-001) CHAT_MSG_WHISPER: the status icon before a noted sender's name, none for others +26 more |
| CD21 | RewriteSystem: the lock check moved below the first argument read (SAFE-009) | KILLED (2035 / 2 / 0) | chatdecor_spec: ChatDecor while chat is locked (SAFE-009, CHAT-008/009) the entry points return every argument untouched before reading any of them (AC4); static_spec: vet order ChatDecor.RewriteSystem vets msg with Guard.CanRead before any other use |
| CD22 | RewriteSystem: never paused | KILLED (2032 / 4 / 1) | chatdecor_spec: ChatDecor the setting and the store chat icons off: sender and system lines stay plain; on again: decorated, no reload; chatdecor_spec: ChatDecor the setting and the store a setting that is not there (the store never loaded) counts as off; chatdecor_spec: ChatDecor while chat is locked (SAFE-009, CHAT-008/009) the entry points return every argument untouched before reading any of them (AC4); chatdecor_spec: ChatDecor while chat is locked (SAFE-009, CHAT-008/009) a restriction pauses sender and system lines, and its end resumes both +1 more |
| CD23 | RewriteSystem: msg is not vetted | KILLED (2035 / 2 / 1) | chatdecor_spec: ChatDecor unreadable values (CHAT-010, SAFE-005/006) returns a secret message unchanged; a secret later argument passes through unread (D9); guard_ring: suite after_each; static_spec: vet order ChatDecor.RewriteSystem vets msg with Guard.CanRead before any other use |
| CD24 | RewriteSystem: msg that is no string is rewritten | KILLED (2036 / 0 / 1) | chatdecor_spec: ChatDecor system lines (CHAT-002) returns one value, and a message that is no string as it is |
| CD25 | RewriteSystem: returns the substitution count too | KILLED (2036 / 1 / 0) | chatdecor_spec: ChatDecor system lines (CHAT-002) returns one value, and a message that is no string as it is |
| CD26 | LINK: the icon before the bracket, unbracketed links too | KILLED (2026 / 11 / 0) | chatdecor_spec: ChatDecor the setting and the store chat icons off: sender and system lines stay plain; on again: decorated, no reload; chatdecor_spec: ChatDecor system lines (CHAT-002) puts the icon at the start of a /who result's link text; chatdecor_spec: ChatDecor system lines (CHAT-002) decorates each noted link once, leaves an unnoted link and plain text alone (AC5); chatdecor_spec: ChatDecor system lines (CHAT-002) is stateless: a second run adds nothing +7 more |
| CD27 | LINK: the text runs to the last link's end (greedy) | KILLED (2035 / 2 / 0) | chatdecor_spec: ChatDecor system lines (CHAT-002) decorates each noted link once, leaves an unnoted link and plain text alone (AC5); chatdecor_spec: ChatDecor system lines (CHAT-002) makes one Store.Get per player link, none for a line without one |
| CD28 | relink: the key from the link text (CHAT-011) | KILLED (2029 / 7 / 1) | chatdecor_spec: ChatDecor the setting and the store chat icons off: sender and system lines stay plain; on again: decorated, no reload; chatdecor_spec: ChatDecor system lines (CHAT-002) decorates each noted link once, leaves an unnoted link and plain text alone (AC5); chatdecor_spec: ChatDecor system lines (CHAT-002) leaves other link types, unbracketed links and plain names alone; chatdecor_spec: ChatDecor unreadable values (CHAT-010, SAFE-005/006) returns a secret message unchanged; a secret later argument passes through unread (D9) +4 more |
| CD29 | sender filter: the sender is the text argument | KILLED (2003 / 34 / 0) | chatdecor_spec: ChatDecor registration (D1, D10) registers during a restriction and decorates once it ends, with nothing else done (CHAT-009); chatdecor_spec: ChatDecor sender names on forever (CHAT-001/011, COMPAT-001) CHAT_MSG_SAY: the status icon before a noted sender's name, none for others; chatdecor_spec: ChatDecor sender names on forever (CHAT-001/011, COMPAT-001) CHAT_MSG_YELL: the status icon before a noted sender's name, none for others; chatdecor_spec: ChatDecor sender names on forever (CHAT-001/011, COMPAT-001) CHAT_MSG_WHISPER: the status icon before a noted sender's name, none for others +30 more |
| CD30 | sender filter: the fallback returns the event (PassThrough) | KILLED (2036 / 1 / 0) | chatdecor_spec: ChatDecor failures (DR-005) a throwing sender filter returns the name, through the client and called directly |
| CD31 | system filter: drops the arguments after msg | KILLED (2034 / 3 / 0) | chatdecor_spec: ChatDecor system lines (CHAT-002) passes the other arguments through, nil holes kept; chatdecor_spec: ChatDecor unreadable values (CHAT-010, SAFE-005/006) returns a secret message unchanged; a secret later argument passes through unread (D9); chatdecor_spec: ChatDecor while chat is locked (SAFE-009, CHAT-008/009) the entry points return every argument untouched before reading any of them (AC4) |
| CD32 | system filter: the fallback drops the arguments after msg | KILLED (2036 / 1 / 0) | chatdecor_spec: ChatDecor failures (DR-005) a throwing system filter returns false and every argument |
| CD33 | system filter: the fallback discards the line | KILLED (2036 / 1 / 0) | chatdecor_spec: ChatDecor failures (DR-005) a throwing system filter returns false and every argument |
| CD34 | registers at file load instead of through Init | KILLED (2027 / 9 / 1) | chatdecor_spec: ChatDecor registration (D1, D10) does nothing at file load and registers both filters at PLAYER_LOGIN; chatdecor_spec: ChatDecor registration (D1, D10) a failing registration is contained by Init; init_spec: Init at load (nothing registers at file load) hooks nothing, calls no API, writes no global and starts nothing; init_spec: Init on an unsupported client (NFR-013) does nothing at all with WOW_PROJECT_ID = WOW_PROJECT_CLASSIC +6 more |
| CD35 | the sender filter is never registered | KILLED (1996 / 34 / 7) | chatdecor_spec: ChatDecor registration (D1, D10) does nothing at file load and registers both filters at PLAYER_LOGIN; chatdecor_spec: ChatDecor registration (D1, D10) registers one wrapped sender filter and one wrapped CHAT_MSG_SYSTEM filter, nothing else; chatdecor_spec: ChatDecor registration (D1, D10) registers during a restriction and decorates once it ends, with nothing else done (CHAT-009); chatdecor_spec: ChatDecor registration (D1, D10) a failing registration is contained by Init +37 more |
| CD36 | the system filter listens to another event | KILLED (2025 / 8 / 4) | chatdecor_spec: ChatDecor registration (D1, D10) does nothing at file load and registers both filters at PLAYER_LOGIN; chatdecor_spec: ChatDecor registration (D1, D10) registers one wrapped sender filter and one wrapped CHAT_MSG_SYSTEM filter, nothing else; chatdecor_spec: ChatDecor the setting and the store chat icons off: sender and system lines stay plain; on again: decorated, no reload; chatdecor_spec: ChatDecor system lines (CHAT-002) puts the icon at the start of a /who result's link text +8 more |
| CD37 | the sender filter is registered unwrapped | KILLED (1989 / 40 / 74) | chatdecor_spec: ChatDecor registration (D1, D10) does nothing at file load and registers both filters at PLAYER_LOGIN; guard_ring: suite after_each; chatdecor_spec: ChatDecor registration (D1, D10) registers one wrapped sender filter and one wrapped CHAT_MSG_SYSTEM filter, nothing else; guard_ring: suite after_each +109 more |
| CD38 | ChatDecor is not in the TOC | KILLED (2035 / 2 / 0) | globals_spec: global hygiene creates none while ChatDecor decorates sender names and system lines; sanity_spec: the addon TOC reports no problems for the real addon tree |
| CD39 | LINK: the link data may run past its own \|h | KILLED (2036 / 1 / 0) | chatdecor_spec: ChatDecor system lines (CHAT-002) leaves other link types, unbracketed links and plain names alone |
| CD40 | paused: the setting is read before the lock (SAFE-009: nothing but the lock while locked) | KILLED (2036 / 1 / 0) | chatdecor_spec: ChatDecor while chat is locked (SAFE-009, CHAT-008/009) the entry points return every argument untouched before reading any of them (AC4) |
| CD41 | sender filter: the fallback returns nil | KILLED (2036 / 1 / 0) | chatdecor_spec: ChatDecor failures (DR-005) a throwing sender filter returns the name, through the client and called directly |
| CD42 | relink: the closing bracket is lost | KILLED (2026 / 11 / 0) | chatdecor_spec: ChatDecor the setting and the store chat icons off: sender and system lines stay plain; on again: decorated, no reload; chatdecor_spec: ChatDecor system lines (CHAT-002) puts the icon at the start of a /who result's link text; chatdecor_spec: ChatDecor system lines (CHAT-002) decorates each noted link once, leaves an unnoted link and plain text alone (AC5); chatdecor_spec: ChatDecor system lines (CHAT-002) is stateless: a second run adds nothing +7 more |

### Fresh probes (the plan's and the executor's)

Applied as an ad hoc catalog. The killing tests come from the targeted TAP run (the test
count is how many failed there); the four expected equivalents were also run through
`tools/mutate.sh --catalog <scratch>.lua` on the full suite. PR01-PR04 are the plan's §8.5
"also try these" (paused frozen at load, `Store.All()[key]`, a sender filter for one event
only, a load-time `CanRead` copy with the lock below the vet line: LK1 fails through the fake's
vetting counters and the positive control through its `CanRead` spy); PR07-PR09 repeat the
plan's P12, P13 and P15; the rest are the executor's.

| Probe | Bug | After | Killed by |
| --- | --- | --- | --- |
| PR01 | paused evaluated once at file load | KILLED (44 tests) | chatdecor_spec: ChatDecor registration (D1, D10) registers during a restriction and decorates once it ends, with nothing else done (CHAT-009); chatdecor_spec: ChatDecor sender names on forever (CHAT-001/011, COMPAT-001) CHAT_MSG_SAY: the status icon before a noted sender's name, none for others; chatdecor_spec: ChatDecor sender names on forever (CHAT-001/011, COMPAT-001) CHAT_MSG_YELL: the status icon before a noted sender's name, none for others; chatdecor_spec: ChatDecor sender names on forever (CHAT-001/011, COMPAT-001) CHAT_MSG_WHISPER: the status icon before a noted sender's name, none for others +40 more |
| PR02 | Store.All()[key] instead of Store.Get | KILLED (6 tests) | chatdecor_spec: ChatDecor sender names on forever (CHAT-001/011, COMPAT-001) makes no lookup for an empty sender and finds no note for a Battle.net one; chatdecor_spec: ChatDecor sender names on retail (CHAT-001/011, COMPAT-001) makes no lookup for an empty sender and finds no note for a Battle.net one; chatdecor_spec: ChatDecor system lines (CHAT-002) makes one Store.Get per player link, none for a line without one; chatdecor_spec: ChatDecor while chat is locked (SAFE-009, CHAT-008/009) positive control: the same spies see the unlocked path +2 more |
| PR03 | sender filter decorates only CHAT_MSG_SYSTEM | KILLED (37 tests) | chatdecor_spec: ChatDecor registration (D1, D10) registers during a restriction and decorates once it ends, with nothing else done (CHAT-009); chatdecor_spec: ChatDecor sender names on forever (CHAT-001/011, COMPAT-001) CHAT_MSG_SAY: the status icon before a noted sender's name, none for others; chatdecor_spec: ChatDecor sender names on forever (CHAT-001/011, COMPAT-001) CHAT_MSG_YELL: the status icon before a noted sender's name, none for others; chatdecor_spec: ChatDecor sender names on forever (CHAT-001/011, COMPAT-001) CHAT_MSG_WHISPER: the status icon before a noted sender's name, none for others +33 more |
| PR04 | load-time CanRead copy and the lock below the vet line | KILLED (4 tests) | chatdecor_spec: ChatDecor while chat is locked (SAFE-009, CHAT-008/009) the entry points return every argument untouched before reading any of them (AC4); chatdecor_spec: ChatDecor while chat is locked (SAFE-009, CHAT-008/009) positive control: the same spies see the unlocked path; static_spec: vet order ChatDecor.DecorateSender vets sender with Guard.CanRead before any other use; static_spec: vet order ChatDecor.DecorateSender vets nameText with Guard.CanRead before any other use |
| PR05 | a space between icon and name | KILLED (35 tests) | chatdecor_spec: ChatDecor registration (D1, D10) registers during a restriction and decorates once it ends, with nothing else done (CHAT-009); chatdecor_spec: ChatDecor sender names on forever (CHAT-001/011, COMPAT-001) CHAT_MSG_SAY: the status icon before a noted sender's name, none for others; chatdecor_spec: ChatDecor sender names on forever (CHAT-001/011, COMPAT-001) CHAT_MSG_YELL: the status icon before a noted sender's name, none for others; chatdecor_spec: ChatDecor sender names on forever (CHAT-001/011, COMPAT-001) CHAT_MSG_WHISPER: the status icon before a noted sender's name, none for others +31 more |
| PR06 | only the first link of a system line | KILLED (2 tests) | chatdecor_spec: ChatDecor system lines (CHAT-002) decorates each noted link once, leaves an unnoted link and plain text alone (AC5); chatdecor_spec: ChatDecor system lines (CHAT-002) makes one Store.Get per player link, none for a line without one |
| PR07 | system filter discard nil instead of false | KILLED (5 tests) | chatdecor_spec: ChatDecor system lines (CHAT-002) puts the icon at the start of a /who result's link text; chatdecor_spec: ChatDecor system lines (CHAT-002) decorates each noted link once, leaves an unnoted link and plain text alone (AC5); chatdecor_spec: ChatDecor system lines (CHAT-002) passes the other arguments through, nil holes kept; chatdecor_spec: ChatDecor unreadable values (CHAT-010, SAFE-005/006) returns a secret message unchanged; a secret later argument passes through unread (D9) +1 more |
| PR08 | vet line returns the sender | KILLED (4 tests) | chatdecor_spec: ChatDecor unreadable values (CHAT-010, SAFE-005/006) returns a secret decorated name unchanged, vetted, with no error (AC3); chatdecor_spec: ChatDecor unreadable values (CHAT-010, SAFE-005/006) returns the name unchanged for a secret string sender, vetted, with no error; chatdecor_spec: ChatDecor unreadable values (CHAT-010, SAFE-005/006) returns the name unchanged for a secret number sender, vetted, with no error; chatdecor_spec: ChatDecor unreadable values (CHAT-010, SAFE-005/006) returns the name unchanged for a secret boolean sender, vetted, with no error |
| PR09 | Decorate types text before vetting it | KILLED (1 tests) | static_spec: vet order ChatDecor.Decorate vets text with Guard.CanRead before any other use |
| PR10 | idempotency only against the same icon | KILLED (3 tests) | chatdecor_spec: ChatDecor sender names on forever (CHAT-001/011, COMPAT-001) run twice on its own output, adds no second icon (AC2, COMPAT-003); chatdecor_spec: ChatDecor sender names on retail (CHAT-001/011, COMPAT-001) run twice on its own output, adds no second icon (AC2, COMPAT-003); chatdecor_spec: ChatDecor Decorate (D5) an icon anywhere in the text counts, a colour-wrapped one too |
| PR12 | paused sender path returns the sender | KILLED (9 tests) | chatdecor_spec: ChatDecor registration (D1, D10) registers during a restriction and decorates once it ends, with nothing else done (CHAT-009); chatdecor_spec: ChatDecor the setting and the store chat icons off: sender and system lines stay plain; on again: decorated, no reload; chatdecor_spec: ChatDecor the setting and the store a setting that is not there (the store never loaded) counts as off; chatdecor_spec: ChatDecor while chat is locked (SAFE-009, CHAT-008/009) the entry points return every argument untouched before reading any of them (AC4) +5 more |
| PR13 | paused system path returns nothing | KILLED (3 tests) | chatdecor_spec: ChatDecor the setting and the store a setting that is not there (the store never loaded) counts as off; chatdecor_spec: ChatDecor while chat is locked (SAFE-009, CHAT-008/009) the entry points return every argument untouched before reading any of them (AC4); static_spec: vet order ChatDecor.RewriteSystem vets msg with Guard.CanRead before any other use |
| PR14 | system filter discards on success | KILLED (8 tests) | chatdecor_spec: ChatDecor the setting and the store chat icons off: sender and system lines stay plain; on again: decorated, no reload; chatdecor_spec: ChatDecor system lines (CHAT-002) puts the icon at the start of a /who result's link text; chatdecor_spec: ChatDecor system lines (CHAT-002) decorates each noted link once, leaves an unnoted link and plain text alone (AC5); chatdecor_spec: ChatDecor system lines (CHAT-002) passes the other arguments through, nil holes kept +4 more |
| PR15 | the sender is the language argument | KILLED (36 tests) | chatdecor_spec: ChatDecor registration (D1, D10) registers during a restriction and decorates once it ends, with nothing else done (CHAT-009); chatdecor_spec: ChatDecor sender names on forever (CHAT-001/011, COMPAT-001) CHAT_MSG_SAY: the status icon before a noted sender's name, none for others; chatdecor_spec: ChatDecor sender names on forever (CHAT-001/011, COMPAT-001) CHAT_MSG_YELL: the status icon before a noted sender's name, none for others; chatdecor_spec: ChatDecor sender names on forever (CHAT-001/011, COMPAT-001) CHAT_MSG_WHISPER: the status icon before a noted sender's name, none for others +32 more |
| PR16 | relink adds a trailing space | KILLED (11 tests) | chatdecor_spec: ChatDecor the setting and the store chat icons off: sender and system lines stay plain; on again: decorated, no reload; chatdecor_spec: ChatDecor system lines (CHAT-002) puts the icon at the start of a /who result's link text; chatdecor_spec: ChatDecor system lines (CHAT-002) decorates each noted link once, leaves an unnoted link and plain text alone (AC5); chatdecor_spec: ChatDecor system lines (CHAT-002) is stateless: a second run adds nothing +7 more |
| PR17 | system filter fallback returns nil discard | KILLED (1 tests) | chatdecor_spec: ChatDecor failures (DR-005) a throwing system filter returns false and every argument |

### Equivalent mutants (not in the catalog)

Each SURVIVED on the full suite (2037 / 0 / 0), as expected:

| Mutant | Why it is equivalent |
| --- | --- |
| paused: `not Store.Setting("chatIcons")` for `Store.Setting("chatIcons") ~= true` (PR11, the plan's P01) | Migrate makes the setting a boolean once loaded, and before that it is nil: nil and false both pause either way |
| a `find("\|Hplayer:", 1, true)` fast path before the gsub (PR18, P16) | an optimisation with the same result: no link, no match |
| `text:find(Icons.MARKER)` as a pattern (PR19, P05) | the marker's only magic character is the `-` after `Status`, which then matches `Statu` plus zero `s`; every icon still holds that prefix, and no other text produces it |
| statusOf: `return note and note.status` (PR20, P14) | the same value for a note and for nil |

Also equivalent by inspection and left out (the plan ran them on the prototype): the
parentheses in `(select(2, ...))` and `(Names.FromChatSender(sender))` (the callee ignores
extra results), vetting `nameText` before `sender` (the same checks), `if not key` for
`if key == nil` (a key is a string or nil), and an `event ~= "CHAT_MSG_SYSTEM"` guard in the
system filter (it is registered for that event only).

### Lock-first survivors of the test-quality review (CD43-CD48, LF01-LF06)

The review found six mutants that read a game value before the lock check and survived the
full suite: Lua 5.1 cannot make a fake sentinel raise on `type()`, `== nil`, a truth test or
a table key, so no dynamic spec sees such a read (the same limit as the vet-order rule
above). Without the new rule all six SURVIVED (scoped to the ChatDecor, purity, globals and
init specs: 140 / 0 / 0). The fix is a static rule, `rules.lockFirst` in
`spec/helpers/static_rules.lua`, run by `static_spec` on the ChatDecor file: `paused`,
`DecorateSender` and `RewriteSystem` must start with the lock gate, and the sender and
system closures must consist of one statement that hands the arguments to an entry point,
so nothing is evaluated before `Guard.IsChatLocked()`.

| Mutant | Bug | After | Killed by |
| --- | --- | --- | --- |
| CD43 | RewriteSystem: `type(msg)` before the lock check | KILLED (207 / 1 / 0, scoped) | static_spec: ChatDecor.RewriteSystem evaluates the lock check before any argument is touched (SAFE-009) |
| CD44 | DecorateSender: `sender == nil or nameText == nil` before the lock check | KILLED (207 / 1 / 0, scoped) | static_spec: ChatDecor.DecorateSender evaluates the lock check before any argument is touched (SAFE-009) |
| CD45 | DecorateSender: `type(nameText)` before the lock check | KILLED (207 / 1 / 0, scoped) | static_spec: ChatDecor.DecorateSender evaluates the lock check before any argument is touched (SAFE-009) |
| CD46 | sender closure: `if not decoratedName` before the call | KILLED (207 / 1 / 0, scoped) | static_spec: senderFilter evaluates the lock check before any argument is touched (SAFE-009) |
| CD47 | system closure: the line used as a table key before the call | KILLED (207 / 1 / 0, scoped) | static_spec: systemFilter evaluates the lock check before any argument is touched (SAFE-009) |
| CD48 | system closure: `type((...))` on the argument after the line before the call | KILLED (207 / 1 / 0, scoped) | static_spec: systemFilter evaluates the lock check before any argument is touched (SAFE-009) |
| LF01 | lockFirst ignores `only` | KILLED (67 / 1 / 0, scoped to static_spec) | static_spec: lock first anonymousReadsAfter (only) |
| LF02 | lockFirst reads the raw source (comments count) | KILLED (67 / 1 / 0) | static_spec: lock first gateAfterAComment |
| LF03 | lockFirst: spacing between words matters | KILLED (63 / 5 / 0) | static_spec: lock first gateOverSeveralLines and the ChatDecor rows |
| LF04 | lockFirst reports the header line | KILLED (63 / 5 / 0) | static_spec: lock first, every flagged case checks the line |
| LF05 | lockFirst: the first statement may be anywhere | KILLED (65 / 2 / 1) | static_spec: lock first typedBeforeTheGate and the flagged cases |
| LF06 | lockFirst: an empty body passes | KILLED (67 / 1 / 0) | static_spec: lock first emptyBody |

Limit: the rule pins the shape of the entry points (the first statement of each body), not
a taint analysis. A new entry point needs its own `LOCK_FIRST` row in `static_spec`.

### Limits

- CD18 and CD19 are visible only to the vet-order rule (see above).
- An escaped `||Hplayer:…|h[…]|h` in literal system text would be rewritten too. System text
  is built by the server, so the risk is low; the in-game checklist covers the /who form
  (`WHO_LIST_FORMAT` is a C-side GlobalString, not in the UI source).
- The fake's message-filter skip looks only at the first argument, the real
  `canaccessvalue(...)` at all of them. ChatDecor reads only `msg` and is safe either way: a
  spec proves a secret later argument passes through unread.

Rerun with ChatDecor in the TOC, all KILLED: IN01-IN54 (54 / 54).
## Mutants added by TASK-011

ChatHover (CH01-CH56, CH89-CH97, `PlayerCodex/Integrations/ChatHover.lua`), NoteTooltip
(CH60-CH70, `PlayerCodex/UI/NoteTooltip.lua`) and the fakes the chat hover relies on
(CH80-CH85 the GameTooltip fake in `spec/helpers/ui.lua`, CH86-CH87 `fake.hyperlinkEnter` /
`hyperlinkLeave` in `spec/helpers/apis.lua`). CH57-CH59 and CH71-CH79 are unused (the plan's
numbering left room); no id collided with main. They ran in two parallel
`tools/mutate.sh --catalog spec/mutants.lua ...` groups, each with its own copy and a passing
baseline, together with F22-F31 (`ui.lua` and `apis.lua` changed). CH89-CH91, F39-F40 (also
in `ui.lua`) and the Init family IN01-IN54 (ChatHover now registers at PLAYER_LOGIN in every
whole-TOC boot) ran in a second round: IN01-IN22 and IN28-IN44 on the whole suite; that round
was interrupted, and the rest (IN23-IN27, IN45-IN54, CH89-CH91, F39-F40) ran scoped with
`MUTATE_SPECS` to chat_hover, note_tooltip, ui, strict_safe, static, purity, globals, init
and locale_keys specs (a 359-test baseline). All KILLED. The summary is the suite with the
mutant applied (successes / failures / errors): the whole suite of 2027 tests, or the
359-test scope for CH89-CH91. The killing tests were read off a TAP run of the specs that
cover the mutated file; "+N more" counts the other failing tests of that run.

The SAFE-009 probe is CH02 (the lock check moved below the first argument read). It is killed
by the spy-based proof: with chat locked, all four entry points (the two EventRegistry
callbacks and a source's two script handlers) get typed secret sentinels for every argument;
`Guard.CanRead`/`CanReadAll`, every `Names.*` function and `Store.Get` are spied and must see
zero calls, the fake's `canaccessvalue`/`issecretvalue` counters must not move, and every
return value must be `rawequal` to its argument.

| Mutant | Bug | After | Killed by |
| --- | --- | --- | --- |
| CH01 | Show: no lock check (hover runs while restricted) | KILLED (2025 / 2 / 0) | chat_hover_spec: ChatHover while chat is locked (SAFE-009) Show returns without touching GameTooltip, and hover resumes once unlocked; chat_hover_spec: ChatHover while chat is locked (SAFE-009) each entry point reads none of its secret arguments and hands them back |
| CH02 | Show: the lock check moved below the first argument read (SAFE-009 probe) | KILLED (2026 / 1 / 0) | chat_hover_spec: ChatHover while chat is locked (SAFE-009) each entry point reads none of its secret arguments and hands them back |
| CH03 | Show: the link data is not vetted (a secret reaches Names) | KILLED (2025 / 2 / 0) | chat_hover_spec: ChatHover containment (DR-005) shows nothing for a secret link or chat frame, records no error and vets both; static_spec: vet order ChatHover.Show vets linkData with Guard.CanRead before any other use |
| CH04 | Show: the owner is not vetted (a secret chat frame owns the tooltip) | KILLED (2025 / 2 / 0) | chat_hover_spec: ChatHover containment (DR-005) shows nothing for a secret link or chat frame, records no error and vets both; static_spec: vet order ChatHover.Show vets owner with Guard.CanRead before any other use |
| CH05 | Show: a link Names cannot key is still looked up | KILLED (2021 / 6 / 0) | chat_hover_spec: ChatHover no note handles player links only: nothing for item:19019:0:0:0; chat_hover_spec: ChatHover no note handles player links only: nothing for BNplayer:Vexmora:1:2:BN_WHISPER:Vexmora +4 more |
| CH06 | Show: no note is no reason to stop (indexes nil) | KILLED (2027 / 0 / 3) | guard_ring: suite after_each; guard_ring: suite after_each |
| CH07 | Show: anchored to the cursor, not the chat frame | KILLED (2025 / 2 / 0) | chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on forever; chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on retail |
| CH08 | Show: owned by UIParent, not the chat frame | KILLED (2019 / 8 / 0) | chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on forever; chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on retail +6 more |
| CH09 | Show: never records its tooltip (leave hides nothing) | KILLED (2021 / 5 / 1) | chat_hover_spec: ChatHover leave hides the Player Codex tooltip; chat_hover_spec: ChatHover leave still hides a tooltip shown before a restriction began +4 more |
| CH10 | Show: no minimum width | KILLED (2025 / 2 / 0) | chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on forever; chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on retail |
| CH11 | WIDTH is 250 | KILLED (2025 / 2 / 0) | chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on forever; chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on retail |
| CH12 | Show: the title icon at the row size (16) | KILLED (2019 / 8 / 0) | chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on forever; chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on retail +6 more |
| CH13 | Show: the name is not escaped | KILLED (2026 / 1 / 0) | chat_hover_spec: ChatHover a noted player's link shows the name and comment as typed: pipes doubled after the cut |
| CH14 | Show: the name in white, not the class colour | KILLED (2024 / 3 / 0) | chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on forever; chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on retail +1 more |
| CH15 | Show: the status label in the fill hue (Two-Tone Status) | KILLED (2022 / 5 / 0) | chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on forever; chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on retail +3 more |
| CH16 | Show: the raw status token, not its label | KILLED (2021 / 6 / 0) | chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on forever; chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on retail +4 more |
| CH17 | Show: the edited date in Source Ink | KILLED (2025 / 2 / 0) | chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on forever; chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on retail |
| CH18 | edited: a note without an edit time gets a 1970 date | KILLED (2026 / 1 / 0) | chat_hover_spec: ChatHover a noted player's link shows no date for a note without an edit time (migrated: 0) |
| CH19 | edited: updated = 0 is dated | KILLED (2026 / 1 / 0) | chat_hover_spec: ChatHover a noted player's link shows no date for a note without an edit time (migrated: 0) |
| CH20 | edited: dates the creation, not the last edit | KILLED (2024 / 3 / 0) | chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on forever; chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on retail +1 more |
| CH21 | edited: measured against the edit time itself (always today) | KILLED (2023 / 4 / 0) | chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on forever; chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on retail +2 more |
| CH22 | Show: an empty details line is added | KILLED (2026 / 1 / 0) | chat_hover_spec: ChatHover a noted player's link leaves the details line out when nothing is known, and the comment line when it is blank |
| CH23 | Show: the details line in white | KILLED (2025 / 2 / 0) | chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on forever; chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on retail |
| CH24 | Show: the details line does not wrap (a long guild widens the tooltip) | KILLED (2025 / 2 / 0) | chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on forever; chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on retail |
| CH25 | Show: no gap before the comment | KILLED (2021 / 6 / 0) | chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on forever; chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on retail +4 more |
| CH26 | MAX_LINES is 9 | KILLED (2024 / 3 / 0) | chat_hover_spec: ChatHover a noted player's link cuts a 20-line comment to 8 lines ending in an ellipsis; chat_hover_spec: ChatHover a noted player's link wraps at 40 characters a line: eight lines of 40 fit, eight of 41 are cut +1 more |
| CH27 | MAX_LINES is 7 | KILLED (2024 / 3 / 0) | chat_hover_spec: ChatHover a noted player's link cuts a 20-line comment to 8 lines ending in an ellipsis; chat_hover_spec: ChatHover a noted player's link wraps at 40 characters a line: eight lines of 40 fit, eight of 41 are cut +1 more |
| CH28 | LINE_CHARS is 41 | KILLED (2025 / 2 / 0) | chat_hover_spec: ChatHover a noted player's link wraps at 40 characters a line: eight lines of 40 fit, eight of 41 are cut; chat_hover_spec: ChatHover a noted player's link shows the name and comment as typed: pipes doubled after the cut |
| CH29 | LINE_CHARS is 39 | KILLED (2025 / 2 / 0) | chat_hover_spec: ChatHover a noted player's link wraps at 40 characters a line: eight lines of 40 fit, eight of 41 are cut; chat_hover_spec: ChatHover a noted player's link shows the name and comment as typed: pipes doubled after the cut |
| CH30 | Show: the name in the comment's place | KILLED (2021 / 6 / 0) | chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on forever; chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on retail +4 more |
| CH31 | Show: no source line | KILLED (2024 / 3 / 0) | chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on forever; chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on retail +1 more |
| CH32 | the codex icon at 13 | KILLED (2024 / 3 / 0) | chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on forever; chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on retail +1 more |
| CH33 | Show: the source line in Warm Muted | KILLED (2025 / 2 / 0) | chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on forever; chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on retail |
| CH34 | Show: the tooltip is filled but never shown | KILLED (2022 / 5 / 0) | chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on forever; chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on retail +3 more |
| CH35 | Hide: hides a tooltip another owner took over | KILLED (2025 / 1 / 1) | chat_hover_spec: ChatHover leave leaves alone a tooltip it did not show, and one that another owner took over; chat_hover_spec: ChatHover containment (DR-005) contains a failing leave and hands its arguments back |
| CH36 | Hide: asks GameTooltip even when nothing of ours is up | KILLED (2026 / 1 / 0) | chat_hover_spec: ChatHover leave leaves alone a tooltip it did not show, and one that another owner took over |
| CH37 | Hide: never forgets its tooltip | KILLED (2026 / 1 / 0) | chat_hover_spec: ChatHover leave forgets its tooltip once hidden |
| CH38 | enter (EventRegistry): the registry owner taken for the chat frame | KILLED (2024 / 3 / 0) | chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on forever; chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on retail +1 more |
| CH39 | enter (EventRegistry): hands nothing back | KILLED (2026 / 1 / 0) | chat_hover_spec: ChatHover while chat is locked (SAFE-009) each entry point reads none of its secret arguments and hands them back |
| CH40 | enter (script): hands nothing back | KILLED (2025 / 2 / 0) | chat_hover_spec: ChatHover while chat is locked (SAFE-009) each entry point reads none of its secret arguments and hands them back; chat_hover_spec: ChatHover registration hands a registered source its Safe script handlers, which show and hide the note |
| CH41 | leave: hands nothing back | KILLED (2026 / 1 / 0) | chat_hover_spec: ChatHover while chat is locked (SAFE-009) each entry point reads none of its secret arguments and hands them back |
| CH42 | enter (EventRegistry): a failure hands nothing back | KILLED (2024 / 3 / 0) | chat_hover_spec: ChatHover containment (DR-005) contains a failing hover (Store.Get) and hands its arguments back; chat_hover_spec: ChatHover containment (DR-005) contains a failing hover (Names.FromLink) and hands its arguments back +1 more |
| CH43 | enter (script): a failure hands nothing back | KILLED (2026 / 1 / 0) | chat_hover_spec: ChatHover containment (DR-005) contains a failing hover through a source's enter handler and hands its arguments back |
| CH44 | leave: a failure hands nothing back | KILLED (2026 / 1 / 0) | chat_hover_spec: ChatHover containment (DR-005) contains a failing leave and hands its arguments back |
| CH45 | enter (script): frame and link swapped | KILLED (2025 / 1 / 1) | chat_hover_spec: ChatHover containment (DR-005) contains a failing hover through a source's enter handler and hands its arguments back; chat_hover_spec: ChatHover registration hands a registered source its Safe script handlers, which show and hide the note |
| CH46 | RegisterSource: accepts a non-function | KILLED (2026 / 1 / 1) | chat_hover_spec: ChatHover registration refuses a source that is not a function, and one already registered; guard_ring: suite after_each |
| CH47 | RegisterSource: accepts a source twice | KILLED (2025 / 2 / 1) | chat_hover_spec: ChatHover registration refuses a source that is not a function, and one already registered; chat_hover_spec: ChatHover registration runs a source once even when its install registers it again +1 more |
| CH48 | RegisterSource: never marks a source registered | KILLED (2025 / 2 / 1) | chat_hover_spec: ChatHover registration refuses a source that is not a function, and one already registered; chat_hover_spec: ChatHover registration runs a source once even when its install registers it again +1 more |
| CH49 | RegisterSource: runs the source unguarded | KILLED (2026 / 0 / 1) | chat_hover_spec: ChatHover registration contains a failing source |
| CH50 | RegisterSource: hands the EventRegistry-shaped enter to a script source | KILLED (2025 / 1 / 1) | chat_hover_spec: ChatHover containment (DR-005) contains a failing hover through a source's enter handler and hands its arguments back; chat_hover_spec: ChatHover registration hands a registered source its Safe script handlers, which show and hide the note |
| CH51 | registers the enter handler for clicks | KILLED (2003 / 8 / 16) | chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on forever; chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on retail +22 more |
| CH52 | no leave callback | KILLED (2019 / 5 / 3) | chat_hover_spec: ChatHover leave hides the Player Codex tooltip; chat_hover_spec: ChatHover leave still hides a tooltip shown before a restriction began +6 more |
| CH53 | the enter callback without an owner (a generated number) | KILLED (2026 / 1 / 0) | chat_hover_spec: ChatHover registration registers one Safe callback per hover event at PLAYER_LOGIN, owned by ChatHover |
| CH54 | the enter callback is not a Guard wrapper | KILLED (2003 / 8 / 70) | chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on forever; guard_ring: suite after_each +75 more |
| CH55 | registers at file load, not through Init at PLAYER_LOGIN | KILLED (2018 / 9 / 0) | chat_hover_spec: ChatHover registration registers one Safe callback per hover event at PLAYER_LOGIN, owned by ChatHover; init_spec: Init at load (nothing registers at file load) hooks nothing, calls no API, writes no global and starts nothing +7 more |
| CH56 | RegisterSource: marks a source only after running it (a re-entrant register runs it again) | KILLED (2026 / 1 / 1) | chat_hover_spec: ChatHover registration runs a source once even when its install registers it again; guard_ring: suite after_each |
| CH60 | StatusLabel: positive reads Neutral | KILLED (2025 / 2 / 0) | chat_hover_spec: ChatHover a noted player's link shows the positive label in its lifted hue, never the fill hue; note_tooltip_spec: NoteTooltip labels the three statuses, through L at call time |
| CH61 | StatusLabel: neutral reads Positive | KILLED (2025 / 2 / 0) | chat_hover_spec: ChatHover a noted player's link shows the neutral label in its lifted hue, never the fill hue; note_tooltip_spec: NoteTooltip labels the three statuses, through L at call time |
| CH62 | StatusLabel: negative reads Neutral | KILLED (2022 / 5 / 0) | chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on forever; chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on retail +3 more |
| CH63 | StatusLabel: anything else is its own label | KILLED (2026 / 1 / 0) | note_tooltip_spec: NoteTooltip has no label for anything that is not a status |
| CH64 | Comment: escaped before the cut (a || pair can be cut in two) | KILLED (2025 / 2 / 0) | chat_hover_spec: ChatHover a noted player's link shows the name and comment as typed: pipes doubled after the cut; note_tooltip_spec: NoteTooltip trims a short comment, cuts a long one with an ellipsis and doubles pipes after the cut |
| CH65 | Comment: not escaped | KILLED (2025 / 2 / 0) | chat_hover_spec: ChatHover a noted player's link shows the name and comment as typed: pipes doubled after the cut; note_tooltip_spec: NoteTooltip trims a short comment, cuts a long one with an ellipsis and doubles pipes after the cut |
| CH66 | Comment: a blank comment is an empty line | KILLED (2024 / 3 / 0) | chat_hover_spec: ChatHover a noted player's link leaves the details line out when nothing is known, and the comment line when it is blank; note_tooltip_spec: NoteTooltip has no comment for a blank text or one Truncate refuses +1 more |
| CH67 | AddComment: the comment in gold | KILLED (2024 / 3 / 0) | chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on forever; chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on retail +1 more |
| CH68 | AddComment: the comment does not wrap | KILLED (2023 / 4 / 0) | chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on forever; chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on retail +2 more |
| CH69 | AddComment: a line even for no comment | KILLED (2025 / 2 / 0) | chat_hover_spec: ChatHover a noted player's link leaves the details line out when nothing is known, and the comment line when it is blank; note_tooltip_spec: NoteTooltip adds the comment in white, wrapping, and nothing for a blank one |
| CH70 | AddGap: an empty line, not a blank one | KILLED (2023 / 4 / 0) | chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on forever; chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on retail +2 more |
| CH80 | GameTooltip fake: SetOwner keeps the old lines | KILLED (2026 / 1 / 0) | ui_spec: ui fake client GameTooltip keeps the anchor and offsets, and starts a new tooltip with no lines and no minimum width |
| CH81 | GameTooltip fake: SetOwner keeps the minimum width | KILLED (2026 / 1 / 0) | ui_spec: ui fake client GameTooltip keeps the anchor and offsets, and starts a new tooltip with no lines and no minimum width |
| CH82 | GameTooltip fake: SetOwner drops the offsets | KILLED (2026 / 1 / 0) | ui_spec: ui fake client GameTooltip keeps the anchor and offsets, and starts a new tooltip with no lines and no minimum width |
| CH83 | GameTooltip fake: AddLine drops wrap | KILLED (2022 / 5 / 0) | ui_spec: ui fake client GameTooltip keeps each line's texts, colours, wrap and offset as Blizzard passes them; chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on forever +3 more |
| CH84 | GameTooltip fake: AddDoubleLine keeps the left colour for the right text | KILLED (2024 / 3 / 0) | ui_spec: ui fake client GameTooltip keeps each line's texts, colours, wrap and offset as Blizzard passes them; chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on forever +1 more |
| CH85 | GameTooltip fake: SetMinimumWidth ignores force | KILLED (2026 / 1 / 0) | ui_spec: ui fake client GameTooltip keeps the minimum width and whether it is forced |
| CH86 | hyperlinkEnter: the chat frame is not passed | KILLED (2008 / 8 / 11) | ui_spec: API fakes EventRegistry hears a chat frame's hyperlink enter and leave with the frame's arguments; chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on forever +17 more |
| CH87 | hyperlinkLeave: the chat frame is not passed | KILLED (2026 / 1 / 0) | ui_spec: API fakes EventRegistry hears a chat frame's hyperlink enter and leave with the frame's arguments |
| CH89 | Hide: forgets its tooltip only when it hid it (a later tooltip of the same frame is hidden) | KILLED (358 / 1 / 0) | chat_hover_spec: ChatHover leave leaves alone a tooltip it did not show, and one that another owner took over |
| CH90 | Show: an offset on the anchor | KILLED (357 / 2 / 0) | chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on forever; chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on retail |
| CH91 | Show: the minimum width forced | KILLED (357 / 2 / 0) | chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on forever; chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on retail |
| CH92 | enterEvent: compares the chat frame to nil before Show (a read ahead of the lock check) | KILLED (572 / 1 / 0, scoped) | static_spec: lock first enterEvent evaluates the lock check before any argument is touched (SAFE-009) |
| CH93 | enterScript: types the link before Show (a read ahead of the lock check) | KILLED (572 / 1 / 0, scoped) | static_spec: lock first enterScript evaluates the lock check before any argument is touched (SAFE-009) |
| CH94 | leave: tests the first argument for truth before Hide (a read ahead of the lock check) | KILLED (572 / 1 / 0, scoped) | static_spec: lock first leave evaluates the lock check before any argument is touched (SAFE-009) |
| CH95 | Show: records the hover's owner before it knows there is a note to show | KILLED (571 / 2 / 0, scoped) | chat_hover_spec: ChatHover leave leaves another tooltip the chat frame owns after hovering an unnoted player; ... after hovering an item link |
| CH96 | Show: compares linkData to nil before the lock check | KILLED (571 / 2 / 0, scoped) | static_spec: vetOrder ChatHover.Show vets linkData with Guard.CanRead before any other use; lock first ChatHover.Show evaluates the lock check before any argument is touched (SAFE-009) |
| CH97 | Show: tests owner for truth before the lock check | KILLED (571 / 2 / 0, scoped) | static_spec: vetOrder ChatHover.Show vets owner with Guard.CanRead before any other use; lock first ChatHover.Show evaluates the lock check before any argument is touched (SAFE-009) |

### Fresh probes (the plan's self-review and the executor's)

Applied as an ad hoc catalog, each in a copy, with the specs that cover the mutated file run
as TAP (the whole suite when none of those failed). P01-P12 are the plan's (§8.5), P13-P22 the
executor's. P14, P15 and P21 survived: each is a real change the specs did not pin, so each
got a behavioural assertion and a catalog entry (P14 is CH89, P15 CH90, P21 CH91), all KILLED.

| Probe | Bug | Result | Killed by |
| --- | --- | --- | --- |
| P01 | Show: FromChatSender instead of FromLink | KILLED, 26 failing | chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on forever; chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on retail +24 more |
| P02 | Hide: ClearLines instead of Hide | KILLED, 5 failing | chat_hover_spec: ChatHover leave hides the Player Codex tooltip; chat_hover_spec: ChatHover leave still hides a tooltip shown before a restriction began +3 more |
| P03 | Show: active recorded after Show | KILLED, 6 failing | chat_hover_spec: ChatHover leave hides the Player Codex tooltip; chat_hover_spec: ChatHover leave still hides a tooltip shown before a restriction began +4 more |
| P04 | Show: minimum width set before SetOwner | KILLED, 2 failing | chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on forever; chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on retail |
| P05 | edited: CompactAge instead of RelativeDate | KILLED, 3 failing | chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on forever; chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on retail +1 more |
| P06 | StatusLabel: case-insensitive | KILLED, 1 failing | note_tooltip_spec: NoteTooltip has no label for anything that is not a status |
| P07 | registration: enter and leave swapped | KILLED, 21 failing | chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on forever; chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on retail +19 more |
| P08 | Comment: a blank comment is the empty string | KILLED, 3 failing | chat_hover_spec: ChatHover a noted player's link leaves the details line out when nothing is known, and the comment line when it is blank; note_tooltip_spec: NoteTooltip has no comment for a blank text or one Truncate refuses +1 more |
| P09 | hyperlinkEnter: link and text swapped | KILLED, 19 failing | ui_spec: API fakes EventRegistry hears a chat frame's hyperlink enter and leave with the frame's arguments; chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on forever +17 more |
| P10 | Show: double-line colours swapped | KILLED, 5 failing | chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on forever; chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on retail +3 more |
| P11 | enterScript: returns link, frame | KILLED, 2 failing | chat_hover_spec: ChatHover while chat is locked (SAFE-009) each entry point reads none of its secret arguments and hands them back; chat_hover_spec: ChatHover registration hands a registered source its Safe script handlers, which show and hide the note |
| P12 | Show: stops before the gap without details | KILLED, 2 failing | chat_hover_spec: ChatHover a noted player's link leaves the details line out when nothing is known, and the comment line when it is blank; globals_spec: global hygiene creates none while ChatHover shows and hides a note and a source registers |
| P13 | enterEvent: the visible text taken for the link | KILLED, 20 failing | chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on forever; chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on retail +18 more |
| P14 | Hide: forgets its tooltip only when it hid it | KILLED, 1 failing (survived first; now CH89) | chat_hover_spec: ChatHover leave leaves alone a tooltip it did not show, and one that another owner took over |
| P15 | Show: an offset on the anchor | KILLED, 2 failing (survived first; now CH90) | chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on forever; chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on retail |
| P16 | Show: the class colour from the race | KILLED, 3 failing | chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on forever; chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on retail +1 more |
| P17 | leave: does not hide | KILLED, 6 failing | chat_hover_spec: ChatHover leave hides the Player Codex tooltip; chat_hover_spec: ChatHover leave still hides a tooltip shown before a restriction began +4 more |
| P18 | AddComment: an indent | KILLED, 3 failing | chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on forever; chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on retail +1 more |
| P19 | Show: no space between icon and name | KILLED, 5 failing | chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on forever; chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on retail +3 more |
| P20 | Show: vets with and (one readable argument is enough) | KILLED, 1 failing | chat_hover_spec: ChatHover containment (DR-005) shows nothing for a secret link or chat frame, records no error and vets both |
| P21 | Show: the minimum width forced | KILLED, 2 failing (survived first; now CH91) | chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on forever; chat_hover_spec: ChatHover a noted player's link shows the five parts in order, owned by the chat frame and 268 wide on retail |
| P22 | RegisterSource: a non-function src is marked before it is refused | KILLED, 1 failing | chat_hover_spec: ChatHover registration refuses a source that is not a function, and one already registered |

### Equivalent mutants (not in the catalog)

- `if key == nil` → `if not key`, and `if note == nil` → `if not note`: Names returns a
  string or nil, Store a table or nil.
- `if active and …` → `if active ~= nil and …`: `active` is a frame or nil.
- Moving `local NoteTooltip, tip = ns.NoteTooltip, GameTooltip` above the gates: it reads an
  addon table and the GameTooltip global, never a value the game passed.
- `Comment`: `if cut == "" then` → `if cut == "" or cut == nil then`: `Escape(nil)` is nil.
- `tip:SetMinimumWidth(ChatHover.WIDTH)` moved after the lines but before `Show()`: the fake
  (and, as far as Blizzard's call order shows, the client) applies it at layout.

### Limits

- The real wrap width, the minimum width's reset per owner, `ANCHOR_TOPLEFT`'s corner and the
  order of leave and enter between adjacent links are C-side. The fakes model them from
  Blizzard's own call order (SharedTooltipTemplates.lua:166-200, FriendsListTemplates.lua:1112
  and :1135-1139, ChatFrame.lua:27-33); the in-game checklist covers them.
- The 40-characters-a-line figure is an estimate (Friz 12 at about 6 units a character inside
  268 units with 10 units of padding a side); CJK width belongs to TASK-020.
- The thinnest kills are CH80-CH82, CH85 and CH87: each fails exactly one harness spec, which
  is the fake's own contract.

## Mutants added by TASK-007

NoteWindow (NW, `PlayerCodex/UI/NoteWindow.lua`), Dialogs (DL, `PlayerCodex/UI/Dialogs.lua`),
`Format.Unescape` (FM98-FM100, `PlayerCodex/Core/Format.lua`) and the note window fakes
(F42-F86: `spec/helpers/ui.lua` and `spec/helpers/apis.lua`). The plan numbered them
FM97-FM99 and F32-F72; TASK-006 (FM97) and TASK-005's review (F32-F41) took those ids first,
so they are FM98-FM100 and F42-F82 here. NW189-NW190, DL26 and F83-F86 are executor probes
that first SURVIVED (see the probes below). F08 was re-anchored: its `old` now quotes the
raising line of `StaticPopup_Show` (an undefined dialog raises, as `StaticPopup.lua` does).

How they were run: three other executors shared the machine (load 20-34 on 10 cores), so a
full-suite run cost several minutes per mutant. Each family was run with `tools/mutate.sh
--catalog spec/mutants.lua ...` on a copy of the worktree holding only the specs that load
this task's code or fakes: note_window, dialogs, format, globals, purity, locale_keys, init,
the ui and strict_safe harness specs, static and sanity (740 tests, 745 once DG14 and HF30-HF33 were in;
two parallel groups, each with a passing baseline). A test that fails in that subset fails the same way in the full
suite, so a kill there is a kill in the full suite. The reruns of the families whose helpers
this task edited ran on a copy without `spec/tools` (the shell-out tool specs touch neither the
helpers nor Init). The summary column is that run's busted summary (successes / failures /
errors); the killing tests come from a TAP run of the specs that cover the mutated file, "+N
more" counting the other failing tests.

| Mutant | Bug | After | Killed by |
| --- | --- | --- | --- |
| NW01 | the frame has another global name | KILLED (641 / 1 / 98) | note_window_spec: NoteWindow building (lazy, from the note flow only) NB2 builds the window once, on the first Open, and lists it once in UISpecialFrames; note_window_spec: NoteWindow building (lazy, from the note flow only) NB3 is a movable 340x326 PortraitFrameTemplate titled Codex Note with the codex icon as portrait +95 more |
| NW02 | the window is 340x300 | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow building (lazy, from the note flow only) NB3 is a movable 340x326 PortraitFrameTemplate titled Codex Note with the codex icon as portrait |
| NW03 | the counter turns amber from 901 | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow comment field (NOTE-006, NOTE-007, NOTE-008, Amber Means Caution) NC3 shows the counter in Warm Muted at 899 letters and Lifted Amber from 900 |
| NW04 | the counter turns amber only above 900 | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow comment field (NOTE-006, NOTE-007, NOTE-008, Amber Means Caution) NC3 shows the counter in Warm Muted at 899 letters and Lifted Amber from 900 |
| NW05 | buttons at least 80 wide | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow buttons (Blizzard Order, LOC-006) NL2 sizes each button to its text, at least 84 wide |
| NW06 | a 15-unit line (the field shows 75 units) | KILLED (738 / 2 / 0) | note_window_spec: NoteWindow building (lazy, from the note flow only) NB6 lays out the labels, field and dates at DESIGN.md's positions; note_window_spec: NoteWindow comment field (NOTE-006, NOTE-007, NOTE-008, Amber Means Caution) NC7 pairs a MinimalScrollBar with the field, shown only when the text overflows |
| NW07 | dates joined by a hyphen | KILLED (738 / 2 / 0) | note_window_spec: NoteWindow an existing note (NOTE-005, NOTE-011) NE1 shows its status, comment, Delete and the added and edited dates; note_window_spec: NoteWindow an existing note (NOTE-005, NOTE-011) NE2 says edited today for a note saved today |
| NW08 | the positive button is labelled Neutral | KILLED (737 / 3 / 0) | note_window_spec: NoteWindow status buttons (NOTE-003, NOTE-016, Checked-Plate, Two-Tone Status) NS1 shows three 88-wide buttons, positive, neutral, negative, each a 28-unit icon over its label; note_window_spec: NoteWindow status buttons (NOTE-003, NOTE-016, Checked-Plate, Two-Tone Status) NS7 shows a GameTooltip naming the status on hover, and hides it on leave +1 more |
| NW09 | a saved TOPLEFT point is not restored | KILLED (738 / 2 / 0) | note_window_spec: NoteWindow position (NOTE-014) NP4 restores any anchor point the client used |
| NW10 | the plate is not Blizzard Gold | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow status buttons (NOTE-003, NOTE-016, Checked-Plate, Two-Tone Status) NS5 makes the plate a selected-plate fill with a 1-unit selected-outline |
| NW11 | the hover label stays Warm Muted | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow status buttons (NOTE-003, NOTE-016, Checked-Plate, Two-Tone Status) NS8 lifts an idle icon part way on hover and greys it again on leave |
| NW12 | idle icons at vertex 0.5 | KILLED (738 / 2 / 0) | note_window_spec: NoteWindow status buttons (NOTE-003, NOTE-016, Checked-Plate, Two-Tone Status) NS4 greys out the idle ones: desaturated, vertex 0.55, no plate, label Warm Muted; note_window_spec: NoteWindow status buttons (NOTE-003, NOTE-016, Checked-Plate, Two-Tone Status) NS8 lifts an idle icon part way on hover and greys it again on leave |
| NW13 | hover does not lift the brightness | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow status buttons (NOTE-003, NOTE-016, Checked-Plate, Two-Tone Status) NS8 lifts an idle icon part way on hover and greys it again on leave |
| NW14 | hover keeps the icon fully grey | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow status buttons (NOTE-003, NOTE-016, Checked-Plate, Two-Tone Status) NS8 lifts an idle icon part way on hover and greys it again on leave |
| NW15 | readableText: the name is not vetted | KILLED (738 / 1 / 1) | note_window_spec: NoteWindow header (NOTE-002) NH4 vets every context value: an unreadable name or detail is never shown; static_spec: vet order readableText vets v with Guard.CanRead before any other use |
| NW16 | readableText: an empty name is used | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow opening an unnoted key (NOTE-001, NOTE-004) NO4 opens without a context or with an empty name: the name falls back to the key |
| NW17 | the box's escaped text is stored as it is | KILLED (737 / 3 / 0) | note_window_spec: NoteWindow an existing note (NOTE-005, NOTE-011) NE5 shows a stored comment's pipes literally and keeps them byte for byte; note_window_spec: NoteWindow Save (NOTE-009, DATA-005/006/007) NV2 stores the text the player sees: the box's escaped pipes come back single |
| NW18 | a changed status is not unsaved | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow opening another key (NOTE-013) NK2 asks for a changed status too |
| NW19 | a changed comment is not unsaved | KILLED (736 / 3 / 1) | note_window_spec: NoteWindow opening another key (NOTE-013) NK1 asks before discarding typed changes, keeping the window on the first note; note_window_spec: NoteWindow opening another key (NOTE-013) NK4 keeps editing on Keep editing +2 more |
| NW20 | the plate shows on every button | KILLED (733 / 7 / 0) | note_window_spec: NoteWindow opening an unnoted key (NOTE-001, NOTE-004) NO1 shows Neutral selected, an empty field with the caret, no Delete and no dates; note_window_spec: NoteWindow an existing note (NOTE-005, NOTE-011) NE1 shows its status, comment, Delete and the added and edited dates +5 more |
| NW21 | the selected icon stays desaturated | KILLED (738 / 2 / 0) | note_window_spec: NoteWindow status buttons (NOTE-003, NOTE-016, Checked-Plate, Two-Tone Status) NS3 draws the selected one in full colour on the plate, with its label in the lifted hue; note_window_spec: NoteWindow status buttons (NOTE-003, NOTE-016, Checked-Plate, Two-Tone Status) NS9 keeps the selected one in full colour on hover; a click under the mouse selects it |
| NW22 | the selected icon is tinted | KILLED (738 / 2 / 0) | note_window_spec: NoteWindow status buttons (NOTE-003, NOTE-016, Checked-Plate, Two-Tone Status) NS3 draws the selected one in full colour on the plate, with its label in the lifted hue; note_window_spec: NoteWindow status buttons (NOTE-003, NOTE-016, Checked-Plate, Two-Tone Status) NS9 keeps the selected one in full colour on hover; a click under the mouse selects it |
| NW23 | the selected label takes the fill hue (Two-Tone Status) | KILLED (737 / 2 / 1) | note_window_spec: NoteWindow status buttons (NOTE-003, NOTE-016, Checked-Plate, Two-Tone Status) NS3 draws the selected one in full colour on the plate, with its label in the lifted hue; note_window_spec: NoteWindow status buttons (NOTE-003, NOTE-016, Checked-Plate, Two-Tone Status) NS9 keeps the selected one in full colour on hover; a click under the mouse selects it +1 more |
| NW24 | hover is never shown | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow status buttons (NOTE-003, NOTE-016, Checked-Plate, Two-Tone Status) NS8 lifts an idle icon part way on hover and greys it again on leave |
| NW25 | hover greys the icon fully | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow status buttons (NOTE-003, NOTE-016, Checked-Plate, Two-Tone Status) NS8 lifts an idle icon part way on hover and greys it again on leave |
| NW26 | hover keeps the idle brightness | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow status buttons (NOTE-003, NOTE-016, Checked-Plate, Two-Tone Status) NS8 lifts an idle icon part way on hover and greys it again on leave |
| NW27 | hover keeps the label Warm Muted | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow status buttons (NOTE-003, NOTE-016, Checked-Plate, Two-Tone Status) NS8 lifts an idle icon part way on hover and greys it again on leave |
| NW28 | idle icons are not desaturated | KILLED (738 / 2 / 0) | note_window_spec: NoteWindow status buttons (NOTE-003, NOTE-016, Checked-Plate, Two-Tone Status) NS4 greys out the idle ones: desaturated, vertex 0.55, no plate, label Warm Muted; note_window_spec: NoteWindow status buttons (NOTE-003, NOTE-016, Checked-Plate, Two-Tone Status) NS8 lifts an idle icon part way on hover and greys it again on leave |
| NW29 | idle icons at full brightness | KILLED (738 / 2 / 0) | note_window_spec: NoteWindow status buttons (NOTE-003, NOTE-016, Checked-Plate, Two-Tone Status) NS4 greys out the idle ones: desaturated, vertex 0.55, no plate, label Warm Muted; note_window_spec: NoteWindow status buttons (NOTE-003, NOTE-016, Checked-Plate, Two-Tone Status) NS8 lifts an idle icon part way on hover and greys it again on leave |
| NW30 | idle labels white | KILLED (738 / 2 / 0) | note_window_spec: NoteWindow status buttons (NOTE-003, NOTE-016, Checked-Plate, Two-Tone Status) NS4 greys out the idle ones: desaturated, vertex 0.55, no plate, label Warm Muted; note_window_spec: NoteWindow status buttons (NOTE-003, NOTE-016, Checked-Plate, Two-Tone Status) NS8 lifts an idle icon part way on hover and greys it again on leave |
| NW31 | a click selects nothing | KILLED (734 / 6 / 0) | note_window_spec: NoteWindow status buttons (NOTE-003, NOTE-016, Checked-Plate, Two-Tone Status) NS2 keeps exactly one selected through every click; note_window_spec: NoteWindow status buttons (NOTE-003, NOTE-016, Checked-Plate, Two-Tone Status) NS3 draws the selected one in full colour on the plate, with its label in the lifted hue +4 more |
| NW32 | hover is not remembered on enter | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow status buttons (NOTE-003, NOTE-016, Checked-Plate, Two-Tone Status) NS8 lifts an idle icon part way on hover and greys it again on leave |
| NW33 | the tooltip anchors left | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow status buttons (NOTE-003, NOTE-016, Checked-Plate, Two-Tone Status) NS7 shows a GameTooltip naming the status on hover, and hides it on leave |
| NW34 | the tooltip shows the status id, not its label | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow status buttons (NOTE-003, NOTE-016, Checked-Plate, Two-Tone Status) NS7 shows a GameTooltip naming the status on hover, and hides it on leave |
| NW35 | the tooltip is never shown | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow status buttons (NOTE-003, NOTE-016, Checked-Plate, Two-Tone Status) NS7 shows a GameTooltip naming the status on hover, and hides it on leave |
| NW36 | hover is not cleared on leave | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow status buttons (NOTE-003, NOTE-016, Checked-Plate, Two-Tone Status) NS8 lifts an idle icon part way on hover and greys it again on leave |
| NW37 | leave hides another owner's tooltip | KILLED (738 / 1 / 1) | note_window_spec: NoteWindow status buttons (NOTE-003, NOTE-016, Checked-Plate, Two-Tone Status) NS10 leaves another owner's tooltip alone on leave; note_window_spec: NoteWindow containment (DR-005) NZ3 a status button's OnLeave |
| NW38 | leave keeps the tooltip | KILLED (738 / 1 / 1) | note_window_spec: NoteWindow status buttons (NOTE-003, NOTE-016, Checked-Plate, Two-Tone Status) NS7 shows a GameTooltip naming the status on hover, and hides it on leave; note_window_spec: NoteWindow containment (DR-005) NZ3 a status button's OnLeave |
| NW39 | the outline at alpha 0.5 | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow status buttons (NOTE-003, NOTE-016, Checked-Plate, Two-Tone Status) NS5 makes the plate a selected-plate fill with a 1-unit selected-outline |
| NW40 | every edge is a horizontal one | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow status buttons (NOTE-003, NOTE-016, Checked-Plate, Two-Tone Status) NS5 makes the plate a selected-plate fill with a 1-unit selected-outline |
| NW41 | status hit areas 80 wide | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow status buttons (NOTE-003, NOTE-016, Checked-Plate, Two-Tone Status) NS1 shows three 88-wide buttons, positive, neutral, negative, each a 28-unit icon over its label |
| NW42 | no gap between the status buttons | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow status buttons (NOTE-003, NOTE-016, Checked-Plate, Two-Tone Status) NS1 shows three 88-wide buttons, positive, neutral, negative, each a 28-unit icon over its label |
| NW43 | the plate fill at alpha 0.2 | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow status buttons (NOTE-003, NOTE-016, Checked-Plate, Two-Tone Status) NS5 makes the plate a selected-plate fill with a 1-unit selected-outline |
| NW44 | the plate fill is not stretched over the button | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow status buttons (NOTE-003, NOTE-016, Checked-Plate, Two-Tone Status) NS5 makes the plate a selected-plate fill with a 1-unit selected-outline |
| NW45 | the top edge is vertical | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow status buttons (NOTE-003, NOTE-016, Checked-Plate, Two-Tone Status) NS5 makes the plate a selected-plate fill with a 1-unit selected-outline |
| NW46 | the status icon at 22 | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow status buttons (NOTE-003, NOTE-016, Checked-Plate, Two-Tone Status) NS1 shows three 88-wide buttons, positive, neutral, negative, each a 28-unit icon over its label |
| NW47 | every button shows the neutral icon | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow status buttons (NOTE-003, NOTE-016, Checked-Plate, Two-Tone Status) NS1 shows three 88-wide buttons, positive, neutral, negative, each a 28-unit icon over its label |
| NW48 | the label 6 below the icon | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow status buttons (NOTE-003, NOTE-016, Checked-Plate, Two-Tone Status) NS1 shows three 88-wide buttons, positive, neutral, negative, each a 28-unit icon over its label |
| NW49 | status labels in gold | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow status buttons (NOTE-003, NOTE-016, Checked-Plate, Two-Tone Status) NS1 shows three 88-wide buttons, positive, neutral, negative, each a 28-unit icon over its label |
| NW50 | a status button takes no click | KILLED (733 / 6 / 1) | note_window_spec: NoteWindow status buttons (NOTE-003, NOTE-016, Checked-Plate, Two-Tone Status) NS2 keeps exactly one selected through every click; note_window_spec: NoteWindow status buttons (NOTE-003, NOTE-016, Checked-Plate, Two-Tone Status) NS3 draws the selected one in full colour on the plate, with its label in the lifted hue +5 more |
| NW51 | a status button has no hover | KILLED (737 / 2 / 1) | note_window_spec: NoteWindow status buttons (NOTE-003, NOTE-016, Checked-Plate, Two-Tone Status) NS7 shows a GameTooltip naming the status on hover, and hides it on leave; note_window_spec: NoteWindow status buttons (NOTE-003, NOTE-016, Checked-Plate, Two-Tone Status) NS8 lifts an idle icon part way on hover and greys it again on leave +1 more |
| NW52 | a status button never leaves | KILLED (737 / 2 / 1) | note_window_spec: NoteWindow status buttons (NOTE-003, NOTE-016, Checked-Plate, Two-Tone Status) NS7 shows a GameTooltip naming the status on hover, and hides it on leave; note_window_spec: NoteWindow status buttons (NOTE-003, NOTE-016, Checked-Plate, Two-Tone Status) NS8 lifts an idle icon part way on hover and greys it again on leave +1 more |
| NW53 | the counter counts bytes | KILLED (737 / 2 / 1) | note_window_spec: NoteWindow comment field (NOTE-006, NOTE-007, NOTE-008, Amber Means Caution) NC2 counts letters, not bytes; note_window_spec: NoteWindow comment field (NOTE-006, NOTE-007, NOTE-008, Amber Means Caution) NC4 counts 0 when the client gives no letter count +1 more |
| NW54 | no letter count raises | KILLED (739 / 1 / 1) | note_window_spec: NoteWindow comment field (NOTE-006, NOTE-007, NOTE-008, Amber Means Caution) NC4 counts 0 when the client gives no letter count; guard_ring: suite after_each |
| NW55 | the counter reads 104/1000 | KILLED (733 / 7 / 0) | note_window_spec: NoteWindow opening an unnoted key (NOTE-001, NOTE-004) NO1 shows Neutral selected, an empty field with the caret, no Delete and no dates; note_window_spec: NoteWindow an existing note (NOTE-005, NOTE-011) NE1 shows its status, comment, Delete and the added and edited dates +5 more |
| NW56 | the counter turns the amber fill hue | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow comment field (NOTE-006, NOTE-007, NOTE-008, Amber Means Caution) NC3 shows the counter in Warm Muted at 899 letters and Lifted Amber from 900 |
| NW57 | the counter never returns to Warm Muted | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow comment field (NOTE-006, NOTE-007, NOTE-008, Amber Means Caution) NC3 shows the counter in Warm Muted at 899 letters and Lifted Amber from 900 |
| NW58 | typing does not update the counter | KILLED (732 / 7 / 1) | note_window_spec: NoteWindow opening an unnoted key (NOTE-001, NOTE-004) NO1 shows Neutral selected, an empty field with the caret, no Delete and no dates; note_window_spec: NoteWindow an existing note (NOTE-005, NOTE-011) NE1 shows its status, comment, Delete and the added and edited dates +6 more |
| NW59 | the placeholder always shows | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow opening an unnoted key (NOTE-001, NOTE-004) NO2 shows the placeholder in Placeholder Ink while the field is empty |
| NW60 | datesText: a new note has dates | KILLED (678 / 1 / 63) | note_window_spec: NoteWindow building (lazy, from the note flow only) NB2 builds the window once, on the first Open, and lists it once in UISpecialFrames; note_window_spec: NoteWindow building (lazy, from the note flow only) NB3 is a movable 340x326 PortraitFrameTemplate titled Codex Note with the codex icon as portrait +60 more |
| NW61 | an unknown (0) added time is shown | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow an existing note (NOTE-005, NOTE-011) NE3 leaves out an unknown (0) time, and shows no dates line when neither is known |
| NW62 | an added part without a date | KILLED (738 / 2 / 0) | note_window_spec: NoteWindow an existing note (NOTE-005, NOTE-011) NE3 leaves out an unknown (0) time, and shows no dates line when neither is known; note_window_spec: NoteWindow an existing note (NOTE-005, NOTE-011) NE4 leaves out the added date when no calendar date can be formed |
| NW63 | the added date reads Added: ... | KILLED (736 / 4 / 0) | note_window_spec: NoteWindow an existing note (NOTE-005, NOTE-011) NE1 shows its status, comment, Delete and the added and edited dates; note_window_spec: NoteWindow an existing note (NOTE-005, NOTE-011) NE2 says edited today for a note saved today +2 more |
| NW64 | an unknown (0) edited time is shown | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow an existing note (NOTE-005, NOTE-011) NE3 leaves out an unknown (0) time, and shows no dates line when neither is known |
| NW65 | an edited part without a time | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow an existing note (NOTE-005, NOTE-011) NE3 leaves out an unknown (0) time, and shows no dates line when neither is known |
| NW66 | place: no store raises | KILLED (739 / 0 / 1) | note_window_spec: NoteWindow position (NOTE-014) NP6 opens, moves and saves nothing without a loaded store |
| NW67 | place: a saved position that is not a table is indexed | KILLED (739 / 0 / 1) | note_window_spec: NoteWindow position (NOTE-014) NP5 centres the window for a saved position with a number |
| NW68 | place: any point is restored | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow position (NOTE-014) NP5 centres the window for a saved position with an unknown point |
| NW69 | place: any relative point is restored | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow position (NOTE-014) NP5 centres the window for a saved position with an unknown relative point |
| NW70 | place: x is not checked | KILLED (738 / 2 / 0) | note_window_spec: NoteWindow position (NOTE-014) NP5 centres the window for a saved position with a string x; note_window_spec: NoteWindow position (NOTE-014) NP5 centres the window for a saved position with an infinite x |
| NW71 | place: y is not checked | KILLED (737 / 3 / 0) | note_window_spec: NoteWindow position (NOTE-014) NP5 centres the window for a saved position with a NaN y; note_window_spec: NoteWindow position (NOTE-014) NP5 centres the window for a saved position with a negative infinite y +1 more |
| NW72 | finite: -inf passes | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow position (NOTE-014) NP5 centres the window for a saved position with a negative infinite y |
| NW73 | finite: +inf passes | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow position (NOTE-014) NP5 centres the window for a saved position with an infinite x |
| NW74 | the default position is TOP | KILLED (728 / 12 / 0) | note_window_spec: NoteWindow position (NOTE-014) NP1 centres the window when nothing is saved; note_window_spec: NoteWindow position (NOTE-014) NP2 saves the dragged position in the windows setting +10 more |
| NW75 | the saved x and y are restored swapped | KILLED (737 / 3 / 0) | note_window_spec: NoteWindow position (NOTE-014) NP3 restores the saved position after a reload; note_window_spec: NoteWindow position (NOTE-014) NP4 restores any anchor point the client used |
| NW76 | savePosition: no store raises | KILLED (739 / 1 / 1) | note_window_spec: NoteWindow position (NOTE-014) NP6 opens, moves and saves nothing without a loaded store; guard_ring: suite after_each |
| NW77 | the position is saved swapped | KILLED (737 / 3 / 0) | note_window_spec: NoteWindow position (NOTE-014) NP2 saves the dragged position in the windows setting; note_window_spec: NoteWindow position (NOTE-014) NP3 restores the saved position after a reload |
| NW78 | the second anchor is saved | KILLED (737 / 3 / 0) | note_window_spec: NoteWindow position (NOTE-014) NP2 saves the dragged position in the windows setting; note_window_spec: NoteWindow position (NOTE-014) NP3 restores the saved position after a reload |
| NW79 | the frame keeps moving after the drag | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow position (NOTE-014) NP2 saves the dragged position in the windows setting |
| NW80 | the dragged position is not saved | KILLED (736 / 3 / 1) | note_window_spec: NoteWindow position (NOTE-014) NP2 saves the dragged position in the windows setting; note_window_spec: NoteWindow position (NOTE-014) NP3 restores the saved position after a reload +1 more |
| NW81 | a drag does not move the frame | KILLED (739 / 0 / 1) | note_window_spec: NoteWindow containment (DR-005) NZ10 OnDragStart |
| NW82 | Close before any Open raises | KILLED (739 / 0 / 1) | note_window_spec: NoteWindow building (lazy, from the note flow only) NB1 builds nothing at load: no frame, no global, no special frame, no popup definition |
| NW83 | Save does not store the name | KILLED (738 / 2 / 0) | note_window_spec: NoteWindow Save (NOTE-009, DATA-005/006/007) NV1 stores the status, comment, name and the context's details, then closes; note_window_spec: NoteWindow Save (NOTE-009, DATA-005/006/007) NV4 stores no unreadable detail |
| NW84 | Save stores the loaded status | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow Save (NOTE-009, DATA-005/006/007) NV1 stores the status, comment, name and the context's details, then closes |
| NW85 | Save stores none of the context's details | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow Save (NOTE-009, DATA-005/006/007) NV1 stores the status, comment, name and the context's details, then closes |
| NW86 | the guild is not a detail | KILLED (736 / 4 / 0) | note_window_spec: NoteWindow header (NOTE-002) NH1 shows the name in its class colour and the details line in Warm Muted; note_window_spec: NoteWindow header (NOTE-002) NH3 takes each detail from the context, else from the stored note +2 more |
| NW87 | Save closes when Store refuses | KILLED (738 / 2 / 0) | note_window_spec: NoteWindow Save (NOTE-009, DATA-005/006/007) NV5 stays open, keeping what was typed, when Store refuses; note_window_spec: NoteWindow position (NOTE-014) NP6 opens, moves and saves nothing without a loaded store |
| NW88 | Save does not close | KILLED (738 / 2 / 0) | note_window_spec: NoteWindow Save (NOTE-009, DATA-005/006/007) NV1 stores the status, comment, name and the context's details, then closes; note_window_spec: NoteWindow in combat and during restrictions (NOTE-015, SAFE-009) NR1 opens, saves, deletes, moves and closes in combat, without a blocked action |
| NW89 | Delete keeps the focus (Esc closes the window, not the popup) | KILLED (738 / 2 / 0) | note_window_spec: NoteWindow Delete (NOTE-011, NOTE-012) ND1 asks first: the Delete popup names the player and the note stays; note_window_spec: NoteWindow Delete (NOTE-011, NOTE-012) ND4 Esc closes the popup first, keeping the note; the next Esc closes the window |
| NW90 | Delete closes even when nothing was deleted | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow Delete (NOTE-011, NOTE-012) ND6 stays open when Store deletes nothing |
| NW91 | Delete closes the window on another key | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow Delete (NOTE-011, NOTE-012) ND5 deletes the asked note even when the window has moved on, and leaves the window there |
| NW92 | the Delete popup names the key | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow Delete (NOTE-011, NOTE-012) ND1 asks first: the Delete popup names the player and the note stays |
| NW93 | detail: an unreadable context value wins over the note | KILLED (738 / 2 / 0) | note_window_spec: NoteWindow header (NOTE-002) NH4 vets every context value: an unreadable name or detail is never shown; static_spec: vet order detail vets v with Guard.CanRead before any other use |
| NW94 | detail: a missing context value hides the note's | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow header (NOTE-002) NH3 takes each detail from the context, else from the stored note |
| NW95 | detail: the note's value is never used | KILLED (738 / 2 / 0) | note_window_spec: NoteWindow header (NOTE-002) NH3 takes each detail from the context, else from the stored note; note_window_spec: NoteWindow header (NOTE-002) NH4 vets every context value: an unreadable name or detail is never shown |
| NW96 | the name skips the stored name | KILLED (738 / 2 / 0) | note_window_spec: NoteWindow header (NOTE-002) NH3 takes each detail from the context, else from the stored note; note_window_spec: NoteWindow header (NOTE-002) NH4 vets every context value: an unreadable name or detail is never shown |
| NW97 | the name has no last fallback | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow opening an unnoted key (NOTE-001, NOTE-004) NO4 opens without a context or with an empty name: the name falls back to the key |
| NW98 | a stored status is not shown | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow an existing note (NOTE-005, NOTE-011) NE1 shows its status, comment, Delete and the added and edited dates |
| NW99 | a stored comment is not shown | KILLED (735 / 5 / 0) | note_window_spec: NoteWindow an existing note (NOTE-005, NOTE-011) NE1 shows its status, comment, Delete and the added and edited dates; note_window_spec: NoteWindow an existing note (NOTE-005, NOTE-011) NE5 shows a stored comment's pipes literally and keeps them byte for byte +2 more |
| NW100 | every note counts as existing | KILLED (738 / 2 / 0) | note_window_spec: NoteWindow opening an unnoted key (NOTE-001, NOTE-004) NO1 shows Neutral selected, an empty field with the caret, no Delete and no dates; note_window_spec: NoteWindow Delete (NOTE-011, NOTE-012) ND7 offers no Delete for a new note, even after typing |
| NW101 | the loaded status is not selected | KILLED (738 / 2 / 0) | note_window_spec: NoteWindow an existing note (NOTE-005, NOTE-011) NE1 shows its status, comment, Delete and the added and edited dates; note_window_spec: NoteWindow Cancel, Esc and the close button (NOTE-010) NX5 a closed window opens fresh: nothing typed survives |
| NW102 | the header name is not escaped | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow header (NOTE-002) NH5 shows a name's pipes literally (escaped) |
| NW103 | the header name has no class colour | KILLED (737 / 0 / 3) | note_window_spec: NoteWindow header (NOTE-002) NH1 shows the name in its class colour and the details line in Warm Muted; note_window_spec: NoteWindow header (NOTE-002) NH2 shows a name of unknown class in white +1 more |
| NW104 | no details line | KILLED (737 / 3 / 0) | note_window_spec: NoteWindow header (NOTE-002) NH1 shows the name in its class colour and the details line in Warm Muted; note_window_spec: NoteWindow header (NOTE-002) NH3 takes each detail from the context, else from the stored note +1 more |
| NW105 | the dates are relative to time 0 | KILLED (735 / 5 / 0) | note_window_spec: NoteWindow an existing note (NOTE-005, NOTE-011) NE1 shows its status, comment, Delete and the added and edited dates; note_window_spec: NoteWindow an existing note (NOTE-005, NOTE-011) NE2 says edited today for a note saved today +3 more |
| NW106 | Delete shows for a new note | KILLED (738 / 2 / 0) | note_window_spec: NoteWindow opening an unnoted key (NOTE-001, NOTE-004) NO1 shows Neutral selected, an empty field with the caret, no Delete and no dates; note_window_spec: NoteWindow Delete (NOTE-011, NOTE-012) ND7 offers no Delete for a new note, even after typing |
| NW107 | the comment is not escaped in the box | KILLED (738 / 2 / 0) | note_window_spec: NoteWindow an existing note (NOTE-005, NOTE-011) NE5 shows a stored comment's pipes literally and keeps them byte for byte |
| NW108 | opening does not paint the status buttons | KILLED (736 / 4 / 0) | note_window_spec: NoteWindow opening an unnoted key (NOTE-001, NOTE-004) NO1 shows Neutral selected, an empty field with the caret, no Delete and no dates; note_window_spec: NoteWindow an existing note (NOTE-005, NOTE-011) NE1 shows its status, comment, Delete and the added and edited dates +2 more |
| NW109 | opening does not show the window | KILLED (700 / 24 / 16) | note_window_spec: NoteWindow opening an unnoted key (NOTE-001, NOTE-004) NO1 shows Neutral selected, an empty field with the caret, no Delete and no dates; note_window_spec: NoteWindow status buttons (NOTE-003, NOTE-016, Checked-Plate, Two-Tone Status) NS2 keeps exactly one selected through every click +38 more |
| NW110 | opening does not focus the field | KILLED (736 / 3 / 1) | note_window_spec: NoteWindow opening an unnoted key (NOTE-001, NOTE-004) NO1 shows Neutral selected, an empty field with the caret, no Delete and no dates; note_window_spec: NoteWindow Cancel, Esc and the close button (NOTE-010) NX3 one Esc closes without storing while the field has the focus +2 more |
| NW111 | labels 2 lower | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow building (lazy, from the note flow only) NB6 lays out the labels, field and dates at DESIGN.md's positions |
| NW112 | labels in white (Gold Label rule) | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow building (lazy, from the note flow only) NB6 lays out the labels, field and dates at DESIGN.md's positions |
| NW113 | buttons do not fit their text | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow buttons (Blizzard Order, LOC-006) NL3 widens a button whose text needs more than 84 |
| NW114 | buttons have no minimum width | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow buttons (Blizzard Order, LOC-006) NL2 sizes each button to its text, at least 84 wide |
| NW115 | the window keeps the template's size | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow building (lazy, from the note flow only) NB3 is a movable 340x326 PortraitFrameTemplate titled Codex Note with the codex icon as portrait |
| NW116 | the title is not localized | KILLED (737 / 3 / 0) | note_window_spec: NoteWindow building (lazy, from the note flow only) NB4 takes its title from L; locale_keys_spec: Locale keys in the addon show no user-visible literal outside L / Locale.format / Locale.plural +1 more |
| NW117 | no portrait | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow building (lazy, from the note flow only) NB3 is a movable 340x326 PortraitFrameTemplate titled Codex Note with the codex icon as portrait |
| NW118 | not toplevel | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow building (lazy, from the note flow only) NB3 is a movable 340x326 PortraitFrameTemplate titled Codex Note with the codex icon as portrait |
| NW119 | not movable | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow building (lazy, from the note flow only) NB3 is a movable 340x326 PortraitFrameTemplate titled Codex Note with the codex icon as portrait |
| NW120 | no mouse | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow building (lazy, from the note flow only) NB3 is a movable 340x326 PortraitFrameTemplate titled Codex Note with the codex icon as portrait |
| NW121 | not clamped to the screen | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow building (lazy, from the note flow only) NB3 is a movable 340x326 PortraitFrameTemplate titled Codex Note with the codex icon as portrait |
| NW122 | the client saves the position too | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow building (lazy, from the note flow only) NB3 is a movable 340x326 PortraitFrameTemplate titled Codex Note with the codex icon as portrait |
| NW123 | not draggable | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow building (lazy, from the note flow only) NB3 is a movable 340x326 PortraitFrameTemplate titled Codex Note with the codex icon as portrait |
| NW124 | closing keeps the field's focus | KILLED (737 / 2 / 1) | note_window_spec: NoteWindow Cancel, Esc and the close button (NOTE-010) NX1 Cancel closes without storing; note_window_spec: NoteWindow Cancel, Esc and the close button (NOTE-010) NX2 the close button closes without storing +1 more |
| NW125 | the close button keeps the template's HideUIPanel | KILLED (737 / 2 / 1) | note_window_spec: NoteWindow in combat and during restrictions (NOTE-015, SAFE-009) NR1 opens, saves, deletes, moves and closes in combat, without a blocked action; note_window_spec: NoteWindow in combat and during restrictions (NOTE-015, SAFE-009) NR2 still closes from the close button in combat, where the template's own close is blocked +1 more |
| NW126 | not in UISpecialFrames | KILLED (736 / 4 / 0) | note_window_spec: NoteWindow building (lazy, from the note flow only) NB2 builds the window once, on the first Open, and lists it once in UISpecialFrames; note_window_spec: NoteWindow Cancel, Esc and the close button (NOTE-010) NX4 Esc closes it through UISpecialFrames when the field has no focus +2 more |
| NW127 | the header name at 12 | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow header (NOTE-002) NH1 shows the name in its class colour and the details line in Warm Muted |
| NW128 | the header at x60 | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow building (lazy, from the note flow only) NB6 lays out the labels, field and dates at DESIGN.md's positions |
| NW129 | the header name wraps | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow header (NOTE-002) NH6 truncates a long name or details line on one line, inside the frame |
| NW130 | the header name runs to 4 from the edge | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow header (NOTE-002) NH6 truncates a long name or details line on one line, inside the frame |
| NW131 | the details line in a white font | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow header (NOTE-002) NH1 shows the name in its class colour and the details line in Warm Muted |
| NW132 | the details line keeps the font's colour | KILLED (739 / 0 / 1) | note_window_spec: NoteWindow header (NOTE-002) NH1 shows the name in its class colour and the details line in Warm Muted |
| NW133 | the details line wraps | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow header (NOTE-002) NH6 truncates a long name or details line on one line, inside the frame |
| NW134 | the details line 4 below the name | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow building (lazy, from the note flow only) NB6 lays out the labels, field and dates at DESIGN.md's positions |
| NW135 | Standing at y80 | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow building (lazy, from the note flow only) NB6 lays out the labels, field and dates at DESIGN.md's positions |
| NW136 | the status buttons in reverse order | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow status buttons (NOTE-003, NOTE-016, Checked-Plate, Two-Tone Status) NS1 shows three 88-wide buttons, positive, neutral, negative, each a 28-unit icon over its label |
| NW137 | Note at y150 | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow building (lazy, from the note flow only) NB6 lays out the labels, field and dates at DESIGN.md's positions |
| NW138 | the counter 14 from the edge | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow building (lazy, from the note flow only) NB6 lays out the labels, field and dates at DESIGN.md's positions |
| NW139 | the counter in gold | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow comment field (NOTE-006, NOTE-007, NOTE-008, Amber Means Caution) NC3 shows the counter in Warm Muted at 899 letters and Lifted Amber from 900 |
| NW140 | the field in a plain frame (no inset) | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow building (lazy, from the note flow only) NB6 lays out the labels, field and dates at DESIGN.md's positions |
| NW141 | the inset from y170 | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow building (lazy, from the note flow only) NB6 lays out the labels, field and dates at DESIGN.md's positions |
| NW142 | the inset 90 high | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow building (lazy, from the note flow only) NB6 lays out the labels, field and dates at DESIGN.md's positions |
| NW143 | the field 6 from the inset's edge | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow building (lazy, from the note flow only) NB6 lays out the labels, field and dates at DESIGN.md's positions |
| NW144 | the field shows six lines | KILLED (738 / 2 / 0) | note_window_spec: NoteWindow building (lazy, from the note flow only) NB6 lays out the labels, field and dates at DESIGN.md's positions; note_window_spec: NoteWindow comment field (NOTE-006, NOTE-007, NOTE-008, Amber Means Caution) NC6 shows five lines: a sixth line scrolls |
| NW145 | the field takes 1001 letters | KILLED (738 / 2 / 0) | note_window_spec: NoteWindow comment field (NOTE-006, NOTE-007, NOTE-008, Amber Means Caution) NC1 stops typing at Store.MAX_COMMENT (1000) letters; note_window_spec: NoteWindow NC9 takes Store's comment limit for the field and the counter (one number) |
| NW146 | the field reports no change | KILLED (731 / 8 / 1) | note_window_spec: NoteWindow opening an unnoted key (NOTE-001, NOTE-004) NO1 shows Neutral selected, an empty field with the caret, no Delete and no dates; note_window_spec: NoteWindow opening an unnoted key (NOTE-001, NOTE-004) NO2 shows the placeholder in Placeholder Ink while the field is empty +7 more |
| NW147 | Esc in the field only clears its focus | KILLED (737 / 2 / 1) | note_window_spec: NoteWindow Cancel, Esc and the close button (NOTE-010) NX3 one Esc closes without storing while the field has the focus; note_window_spec: NoteWindow in combat and during restrictions (NOTE-015, SAFE-009) NR1 opens, saves, deletes, moves and closes in combat, without a blocked action +1 more |
| NW148 | the scroll bar is bound to nothing | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow comment field (NOTE-006, NOTE-007, NOTE-008, Amber Means Caution) NC7 pairs a MinimalScrollBar with the field, shown only when the text overflows |
| NW149 | the scroll bar is always shown | KILLED (507 / 0 / 233) | note_window_spec: NoteWindow before_each; note_window_spec: NoteWindow before_each +130 more |
| NW150 | the bar takes 18 units of the field | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow comment field (NOTE-006, NOTE-007, NOTE-008, Amber Means Caution) NC7 pairs a MinimalScrollBar with the field, shown only when the text overflows |
| NW151 | the scroll bar is a plain frame | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow comment field (NOTE-006, NOTE-007, NOTE-008, Amber Means Caution) NC7 pairs a MinimalScrollBar with the field, shown only when the text overflows |
| NW152 | the bar 6 from the inset's edge | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow comment field (NOTE-006, NOTE-007, NOTE-008, Amber Means Caution) NC7 pairs a MinimalScrollBar with the field, shown only when the text overflows |
| NW153 | the placeholder keeps the font's colour | KILLED (739 / 0 / 1) | note_window_spec: NoteWindow opening an unnoted key (NOTE-001, NOTE-004) NO2 shows the placeholder in Placeholder Ink while the field is empty |
| NW154 | the dates line at y256 | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow building (lazy, from the note flow only) NB6 lays out the labels, field and dates at DESIGN.md's positions |
| NW155 | the dates line keeps the font's colour | KILLED (739 / 0 / 1) | note_window_spec: NoteWindow an existing note (NOTE-005, NOTE-011) NE1 shows its status, comment, Delete and the added and edited dates |
| NW156 | Delete 12 from the bottom | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow buttons (Blizzard Order, LOC-006) NL1 puts Delete bottom left, Cancel bottom right and Save 8 to the left of Cancel |
| NW157 | Delete takes no click | KILLED (733 / 4 / 3) | note_window_spec: NoteWindow Delete (NOTE-011, NOTE-012) ND1 asks first: the Delete popup names the player and the note stays; note_window_spec: NoteWindow Delete (NOTE-011, NOTE-012) ND2 removes the note and closes once the player confirms +5 more |
| NW158 | Cancel 10 from the edge | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow buttons (Blizzard Order, LOC-006) NL1 puts Delete bottom left, Cancel bottom right and Save 8 to the left of Cancel |
| NW159 | Cancel takes no click | KILLED (737 / 2 / 1) | note_window_spec: NoteWindow Cancel, Esc and the close button (NOTE-010) NX1 Cancel closes without storing; note_window_spec: NoteWindow Cancel, Esc and the close button (NOTE-010) NX5 a closed window opens fresh: nothing typed survives +1 more |
| NW160 | Save 6 left of Cancel | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow buttons (Blizzard Order, LOC-006) NL1 puts Delete bottom left, Cancel bottom right and Save 8 to the left of Cancel |
| NW161 | Save takes no click | KILLED (731 / 2 / 7) | note_window_spec: NoteWindow comment field (NOTE-006, NOTE-007, NOTE-008, Amber Means Caution) NC1 stops typing at Store.MAX_COMMENT (1000) letters; note_window_spec: NoteWindow NC9 takes Store's comment limit for the field and the counter (one number) +7 more |
| NW162 | the window is never placed | KILLED (726 / 14 / 0) | note_window_spec: NoteWindow position (NOTE-014) NP1 centres the window when nothing is saved; note_window_spec: NoteWindow position (NOTE-014) NP2 saves the dragged position in the windows setting +11 more |
| NW163 | the window is built shown | KILLED (640 / 0 / 100) | note_window_spec: NoteWindow building (lazy, from the note flow only) NB2 builds the window once, on the first Open, and lists it once in UISpecialFrames; note_window_spec: NoteWindow building (lazy, from the note flow only) NB3 is a movable 340x326 PortraitFrameTemplate titled Codex Note with the codex icon as portrait +96 more |
| NW164 | Open: an empty key opens | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow opening an unnoted key (NOTE-001, NOTE-004) NO3 refuses a key that is not readable text and opens nothing |
| NW165 | Open: a non-string key opens | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow opening an unnoted key (NOTE-001, NOTE-004) NO3 refuses a key that is not readable text and opens nothing |
| NW166 | Open: the key is not vetted | KILLED (738 / 2 / 0) | note_window_spec: NoteWindow opening an unnoted key (NOTE-001, NOTE-004) NO3 refuses a key that is not readable text and opens nothing; static_spec: vet order NoteWindow.Open vets key with Guard.CanRead before any other use |
| NW167 | Open: a missing context is indexed | KILLED (735 / 0 / 5) | note_window_spec: NoteWindow opening an unnoted key (NOTE-001, NOTE-004) NO4 opens without a context or with an empty name: the name falls back to the key; note_window_spec: NoteWindow an existing note (NOTE-005, NOTE-011) NE2 says edited today for a note saved today +3 more |
| NW168 | Open builds every time | KILLED (733 / 6 / 1) | note_window_spec: NoteWindow building (lazy, from the note flow only) NB2 builds the window once, on the first Open, and lists it once in UISpecialFrames; note_window_spec: NoteWindow opening another key (NOTE-013) NK1 asks before discarding typed changes, keeping the window on the first note +5 more |
| NW169 | the same key reloads (asking when dirty) | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow opening another key (NOTE-013) NK6 keeps what is typed when the same key opens again, raising it and focusing the field |
| NW170 | the same key is not raised | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow opening another key (NOTE-013) NK6 keeps what is typed when the same key opens again, raising it and focusing the field |
| NW171 | the same key does not focus the field | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow opening another key (NOTE-013) NK6 keeps what is typed when the same key opens again, raising it and focusing the field |
| NW172 | unsaved changes are discarded without asking | KILLED (735 / 4 / 1) | note_window_spec: NoteWindow opening another key (NOTE-013) NK1 asks before discarding typed changes, keeping the window on the first note; note_window_spec: NoteWindow opening another key (NOTE-013) NK2 asks for a changed status too +3 more |
| NW173 | the discard question keeps the focus | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow opening another key (NOTE-013) NK1 asks before discarding typed changes, keeping the window on the first note |
| NW174 | the Discard popup names the key | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow opening another key (NOTE-013) NK1 asks before discarding typed changes, keeping the window on the first note |
| NW175 | Discard opens nothing | KILLED (737 / 2 / 1) | note_window_spec: NoteWindow opening another key (NOTE-013) NK3 opens the other key on Discard, storing nothing for the first; note_window_spec: NoteWindow opening another key (NOTE-013) NK8 opens only the newest key when a second switch replaces the first question +1 more |
| NW176 | a pending question reports the key open | KILLED (738 / 2 / 0) | note_window_spec: NoteWindow opening another key (NOTE-013) NK1 asks before discarding typed changes, keeping the window on the first note; note_window_spec: NoteWindow opening another key (NOTE-013) NK2 asks for a changed status too |
| NW177 | Open reports a shown key as not open | KILLED (734 / 6 / 0) | note_window_spec: NoteWindow opening an unnoted key (NOTE-001, NOTE-004) NO1 shows Neutral selected, an empty field with the caret, no Delete and no dates; note_window_spec: NoteWindow opening an unnoted key (NOTE-001, NOTE-004) NO4 opens without a context or with an empty name: the name falls back to the key +3 more |
| NW178 | the TOC loads NoteWindow before Dialogs | KILLED (726 / 4 / 19) | globals_spec: global hygiene creates only the note window's names while it builds, saves, deletes, moves and asks; note_window_spec: NoteWindow Delete (NOTE-011, NOTE-012) ND1 asks first: the Delete popup names the player and the note stays +21 more |
| NW179 | the header name centred | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow building (lazy, from the note flow only) NB6 lays out the labels, field and dates at DESIGN.md's positions |
| NW180 | the details line centred | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow building (lazy, from the note flow only) NB6 lays out the labels, field and dates at DESIGN.md's positions |
| NW181 | the counter left-aligned | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow building (lazy, from the note flow only) NB6 lays out the labels, field and dates at DESIGN.md's positions |
| NW182 | the placeholder 4 in from the caret | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow building (lazy, from the note flow only) NB6 lays out the labels, field and dates at DESIGN.md's positions |
| NW183 | the placeholder centred | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow building (lazy, from the note flow only) NB6 lays out the labels, field and dates at DESIGN.md's positions |
| NW184 | the placeholder in the disabled font | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow building (lazy, from the note flow only) NB6 lays out the labels, field and dates at DESIGN.md's positions |
| NW185 | the details line runs to 4 from the edge | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow header (NOTE-002) NH6 truncates a long name or details line on one line, inside the frame |
| NW186 | the placeholder stops 4 short of the field's right edge | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow building (lazy, from the note flow only) NB6 lays out the labels, field and dates at DESIGN.md's positions |
| NW187 | the counter's limit is a literal 1000, not Store's | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow NC9 takes Store's comment limit for the field and the counter (one number) |
| NW188 | the field's limit is a literal 1000, not Store's | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow NC9 takes Store's comment limit for the field and the counter (one number) |
| DL01 | accept: data is not checked | KILLED (739 / 1 / 1) | dialogs_spec: Dialogs DG13 ignores a confirm with no callback in its data; guard_ring: suite after_each |
| DL02 | accept: confirm is not checked | KILLED (739 / 1 / 1) | dialogs_spec: Dialogs DG13 ignores a confirm with no callback in its data; guard_ring: suite after_each |
| DL03 | the popups are defined again on every show | KILLED (739 / 1 / 0) | dialogs_spec: Dialogs DG12 defines both popups once, on first use |
| DL04 | the popups are never marked defined | KILLED (739 / 1 / 0) | dialogs_spec: Dialogs DG12 defines both popups once, on first use |
| DL05 | the Delete popup has its own text (the message is not shown as it is) | KILLED (734 / 6 / 0) | note_window_spec: NoteWindow Delete (NOTE-011, NOTE-012) ND1 asks first: the Delete popup names the player and the note stays; dialogs_spec: Dialogs ConfirmDelete DG2 shows the fixed text with the name, the confirm button first, and closes on Esc +4 more |
| DL06 | Delete's confirm reads Cancel | KILLED (738 / 2 / 0) | dialogs_spec: Dialogs ConfirmDelete DG2 shows the fixed text with the name, the confirm button first, and closes on Esc; dialogs_spec: Dialogs ConfirmDelete DG3 takes its text and buttons from the locale (L / Locale.format) |
| DL07 | Delete's second button reads Delete | KILLED (738 / 2 / 0) | dialogs_spec: Dialogs ConfirmDelete DG2 shows the fixed text with the name, the confirm button first, and closes on Esc; dialogs_spec: Dialogs ConfirmDelete DG3 takes its text and buttons from the locale (L / Locale.format) |
| DL08 | the Delete popup has no OnAccept | KILLED (731 / 6 / 3) | note_window_spec: NoteWindow Delete (NOTE-011, NOTE-012) ND2 removes the note and closes once the player confirms; note_window_spec: NoteWindow Delete (NOTE-011, NOTE-012) ND5 deletes the asked note even when the window has moved on, and leaves the window there +7 more |
| DL09 | the Delete popup stays on Esc | KILLED (737 / 3 / 0) | note_window_spec: NoteWindow Delete (NOTE-011, NOTE-012) ND4 Esc closes the popup first, keeping the note; the next Esc closes the window; dialogs_spec: Dialogs ConfirmDelete DG2 shows the fixed text with the name, the confirm button first, and closes on Esc +1 more |
| DL10 | the Delete popup is refused while dead | KILLED (739 / 1 / 0) | dialogs_spec: Dialogs ConfirmDelete DG6 shows while the player is dead or a ghost (whileDead) |
| DL11 | the Discard popup has its own text | KILLED (734 / 6 / 0) | note_window_spec: NoteWindow opening another key (NOTE-013) NK1 asks before discarding typed changes, keeping the window on the first note; dialogs_spec: Dialogs ConfirmDiscard DG2 shows the fixed text with the name, the confirm button first, and closes on Esc +4 more |
| DL12 | Discard's confirm reads Keep editing | KILLED (737 / 3 / 0) | dialogs_spec: Dialogs ConfirmDiscard DG2 shows the fixed text with the name, the confirm button first, and closes on Esc; dialogs_spec: Dialogs ConfirmDiscard DG3 takes its text and buttons from the locale (L / Locale.format) +1 more |
| DL13 | Discard's second button reads Cancel | KILLED (737 / 3 / 0) | dialogs_spec: Dialogs ConfirmDiscard DG2 shows the fixed text with the name, the confirm button first, and closes on Esc; dialogs_spec: Dialogs ConfirmDiscard DG3 takes its text and buttons from the locale (L / Locale.format) +1 more |
| DL14 | the Discard popup has no OnAccept | KILLED (733 / 5 / 2) | note_window_spec: NoteWindow opening another key (NOTE-013) NK3 opens the other key on Discard, storing nothing for the first; note_window_spec: NoteWindow opening another key (NOTE-013) NK8 opens only the newest key when a second switch replaces the first question +5 more |
| DL15 | the Discard popup stays on Esc | KILLED (738 / 2 / 0) | dialogs_spec: Dialogs ConfirmDiscard DG2 shows the fixed text with the name, the confirm button first, and closes on Esc; dialogs_spec: Dialogs ConfirmDiscard DG5 runs nothing on the second button or on Esc |
| DL16 | the Discard popup is refused while dead | KILLED (739 / 1 / 0) | dialogs_spec: Dialogs ConfirmDiscard DG6 shows while the player is dead or a ghost (whileDead) |
| DL17 | shownName: the name is not vetted | KILLED (737 / 1 / 2) | dialogs_spec: Dialogs ConfirmDelete DG8 shows an unreadable or non-text name as unknown, vetting it first; dialogs_spec: Dialogs ConfirmDiscard DG8 shows an unreadable or non-text name as unknown, vetting it first +1 more |
| DL18 | shownName: a non-string name is escaped | KILLED (738 / 2 / 0) | dialogs_spec: Dialogs ConfirmDelete DG8 shows an unreadable or non-text name as unknown, vetting it first; dialogs_spec: Dialogs ConfirmDiscard DG8 shows an unreadable or non-text name as unknown, vetting it first |
| DL19 | shownName: the name is not escaped | KILLED (738 / 2 / 0) | dialogs_spec: Dialogs ConfirmDelete DG7 shows the name's pipes literally; dialogs_spec: Dialogs ConfirmDiscard DG7 shows the name's pipes literally |
| DL20 | shownName: another word than unknown | KILLED (738 / 2 / 0) | dialogs_spec: Dialogs ConfirmDelete DG8 shows an unreadable or non-text name as unknown, vetting it first; dialogs_spec: Dialogs ConfirmDiscard DG8 shows an unreadable or non-text name as unknown, vetting it first |
| DL21 | the callback is passed as the data itself | KILLED (727 / 9 / 4) | note_window_spec: NoteWindow Delete (NOTE-011, NOTE-012) ND2 removes the note and closes once the player confirms; note_window_spec: NoteWindow Delete (NOTE-011, NOTE-012) ND5 deletes the asked note even when the window has moved on, and leaves the window there +11 more |
| DL22 | shown is inverted | KILLED (734 / 6 / 0) | dialogs_spec: Dialogs ConfirmDelete DG2 shows the fixed text with the name, the confirm button first, and closes on Esc; dialogs_spec: Dialogs ConfirmDelete DG6 shows while the player is dead or a ghost (whileDead) +4 more |
| DL23 | the Delete message is not localized | KILLED (737 / 3 / 0) | dialogs_spec: Dialogs ConfirmDelete DG3 takes its text and buttons from the locale (L / Locale.format); locale_keys_spec: Locale keys in the addon show no user-visible literal outside L / Locale.format / Locale.plural +1 more |
| DL24 | the Discard message is not localized | KILLED (737 / 3 / 0) | dialogs_spec: Dialogs ConfirmDiscard DG3 takes its text and buttons from the locale (L / Locale.format); locale_keys_spec: Locale keys in the addon show no user-visible literal outside L / Locale.format / Locale.plural +1 more |
| DL25 | ConfirmDelete shows the Discard popup | KILLED (738 / 2 / 0) | note_window_spec: NoteWindow Delete (NOTE-011, NOTE-012) ND1 asks first: the Delete popup names the player and the note stays; dialogs_spec: Dialogs ConfirmDelete DG2 shows the fixed text with the name, the confirm button first, and closes on Esc |
| FM98 | Unescape returns the text as it is | KILLED (734 / 6 / 0) | note_window_spec: NoteWindow an existing note (NOTE-005, NOTE-011) NE5 shows a stored comment's pipes literally and keeps them byte for byte; note_window_spec: NoteWindow Save (NOTE-009, DATA-005/006/007) NV2 stores the text the player sees: the box's escaped pipes come back single +3 more |
| FM99 | Unescape drops every pipe | KILLED (734 / 6 / 0) | note_window_spec: NoteWindow an existing note (NOTE-005, NOTE-011) NE5 shows a stored comment's pipes literally and keeps them byte for byte; note_window_spec: NoteWindow Save (NOTE-009, DATA-005/006/007) NV2 stores the text the player sees: the box's escaped pipes come back single +3 more |
| FM100 | Unescape indexes a non-string | KILLED (739 / 1 / 0) | format_spec: Format Unescape UE4 is nil for a non-string |
| F42 | capLetters: keeps one letter too few | KILLED (735 / 5 / 0) | ui_spec: note window fakes edit boxes HF2 refuse typed letters past SetMaxLetters, never cutting one; ui_spec: note window fakes edit boxes HF3 insert at the end within the limit and report the change +3 more |
| F43 | capLetters: counts bytes | KILLED (739 / 1 / 0) | ui_spec: note window fakes edit boxes HF2 refuse typed letters past SetMaxLetters, never cutting one |
| F44 | capLetters: a 0 limit refuses everything | KILLED (739 / 1 / 0) | ui_spec: note window fakes edit boxes HF2 refuse typed letters past SetMaxLetters, never cutting one |
| F45 | letters: counts bytes | KILLED (738 / 2 / 0) | ui_spec: note window fakes edit boxes HF1 count letters, not bytes; note_window_spec: NoteWindow comment field (NOTE-006, NOTE-007, NOTE-008, Amber Means Caution) NC2 counts letters, not bytes |
| F46 | Insert ignores the letter limit | KILLED (739 / 1 / 0) | ui_spec: note window fakes edit boxes HF3 insert at the end within the limit and report the change |
| F47 | Insert reports no change | KILLED (739 / 1 / 0) | ui_spec: note window fakes edit boxes HF3 insert at the end within the limit and report the change |
| F48 | SetFocus leaves another box focused | KILLED (739 / 1 / 0) | ui_spec: note window fakes edit boxes HF4 give the keyboard focus to one box at a time |
| F49 | typing ignores the letter limit | KILLED (737 / 3 / 0) | ui_spec: note window fakes edit boxes HF2 refuse typed letters past SetMaxLetters, never cutting one; note_window_spec: NoteWindow comment field (NOTE-006, NOTE-007, NOTE-008, Amber Means Caution) NC1 stops typing at Store.MAX_COMMENT (1000) letters +1 more |
| F50 | SetDesaturated(true) desaturates half way | KILLED (737 / 3 / 0) | ui_spec: note window fakes HF6 desaturate a texture fully or part way; note_window_spec: NoteWindow status buttons (NOTE-003, NOTE-016, Checked-Plate, Two-Tone Status) NS4 greys out the idle ones: desaturated, vertex 0.55, no plate, label Warm Muted +1 more |
| F51 | IsDesaturated only when fully grey | KILLED (739 / 1 / 0) | ui_spec: note window fakes HF6 desaturate a texture fully or part way |
| F52 | GetTextWidth is 0 | KILLED (738 / 2 / 0) | ui_spec: note window fakes templates HF9 UIPanelButtonTemplate: 40x22, .Text, FitToText = text width + 40, may shrink; note_window_spec: NoteWindow buttons (Blizzard Order, LOC-006) NL3 widens a button whose text needs more than 84 |
| F53 | FitToText adds no padding | KILLED (738 / 2 / 0) | ui_spec: note window fakes templates HF9 UIPanelButtonTemplate: 40x22, .Text, FitToText = text width + 40, may shrink; note_window_spec: NoteWindow buttons (Blizzard Order, LOC-006) NL3 widens a button whose text needs more than 84 |
| F54 | UIPanelButtonTemplate never shrinks | KILLED (739 / 1 / 0) | ui_spec: note window fakes templates HF9 UIPanelButtonTemplate: 40x22, .Text, FitToText = text width + 40, may shrink |
| F55 | UIPanelCloseButton hides its parent in combat too | KILLED (738 / 2 / 0) | ui_spec: note window fakes templates HF8 UIPanelCloseButton hides its parent out of combat; in combat HideUIPanel refuses; note_window_spec: NoteWindow in combat and during restrictions (NOTE-015, SAFE-009) NR2 still closes from the close button in combat, where the template's own close is blocked |
| F56 | HideUIPanel never refuses | KILLED (738 / 2 / 0) | ui_spec: note window fakes templates HF8 UIPanelCloseButton hides its parent out of combat; in combat HideUIPanel refuses; note_window_spec: NoteWindow in combat and during restrictions (NOTE-015, SAFE-009) NR2 still closes from the close button in combat, where the template's own close is blocked |
| F57 | PortraitFrameTemplate's close button has no name | KILLED (738 / 2 / 0) | ui_spec: note window fakes templates HF7 PortraitFrameTemplate: 338x424, a title, a portrait and a named close button; globals_spec: global hygiene creates only the note window's names while it builds, saves, deletes, moves and asks |
| F58 | PortraitFrameTemplate:SetTitle does nothing | KILLED (737 / 3 / 0) | ui_spec: note window fakes templates HF7 PortraitFrameTemplate: 338x424, a title, a portrait and a named close button; note_window_spec: NoteWindow building (lazy, from the note flow only) NB3 is a movable 340x326 PortraitFrameTemplate titled Codex Note with the codex icon as portrait +1 more |
| F59 | Enter inserts a newline into a single-line box | KILLED (739 / 1 / 0) | ui_spec: note window fakes templates ScrollingEditBoxTemplate HF14 inserts a new line on Enter when multi-line, and nothing when not |
| F60 | Escape keeps the template box's focus | KILLED (739 / 1 / 0) | ui_spec: note window fakes templates ScrollingEditBoxTemplate HF15 clears the focus on Escape and still calls the owner's callback |
| F61 | RegisterCallback is not checked under strict_safe | KILLED (738 / 2 / 0) | ui_spec: note window fakes templates ScrollingEditBoxTemplate HF18 checks each registration under strict_safe; strict_safe_spec: strict_safe ScrollingEditBox:RegisterCallback(OnTextChanged) raises for an unwrapped handler, naming where |
| F62 | an owner can register twice | KILLED (739 / 1 / 0) | ui_spec: note window fakes templates ScrollingEditBoxTemplate HF17 keeps one callback per owner, and reports a failing one to the error handler |
| F63 | a failing callback escapes TriggerEvent | KILLED (739 / 0 / 1) | ui_spec: note window fakes templates ScrollingEditBoxTemplate HF17 keeps one callback per owner, and reports a failing one to the error handler |
| F64 | HasScrollableExtent at exactly the height | KILLED (738 / 2 / 0) | ui_spec: note window fakes templates ScrollingEditBoxTemplate HF16 scrolls once its lines pass its height; note_window_spec: NoteWindow comment field (NOTE-006, NOTE-007, NOTE-008, Amber Means Caution) NC6 shows five lines: a sixth line scrolls |
| F65 | OnTextChanged never says the player typed | KILLED (739 / 1 / 0) | ui_spec: note window fakes templates ScrollingEditBoxTemplate HF13 hands its callbacks the owner, the edit box and whether the player typed |
| F66 | a scroll bar binds to a second box | KILLED (739 / 1 / 0) | ui_spec: note window fakes ScrollUtil and CreateAnchor HF19 bind a scroll bar to one scroll box, and record a managed visibility |
| F67 | Escape skips a focused edit box | KILLED (737 / 2 / 1) | ui_spec: note window fakes templates ScrollingEditBoxTemplate HF15 clears the focus on Escape and still calls the owner's callback; note_window_spec: NoteWindow Cancel, Esc and the close button (NOTE-010) NX3 one Esc closes without storing while the field has the focus +1 more |
| F68 | Escape skips the popups | KILLED (738 / 2 / 0) | ui_spec: note window fakes Escape HF21 closes the shown popups first, then the special frames, else opens the game menu; note_window_spec: NoteWindow Delete (NOTE-011, NOTE-012) ND4 Esc closes the popup first, keeping the note; the next Esc closes the window |
| F69 | Escape counts a hidden special frame as closed | KILLED (738 / 2 / 0) | ui_spec: note window fakes Escape HF21 closes the shown popups first, then the special frames, else opens the game menu; note_window_spec: NoteWindow Cancel, Esc and the close button (NOTE-010) NX4 Esc closes it through UISpecialFrames when the field has no focus |
| F70 | drag does not move the frame | KILLED (736 / 4 / 0) | ui_spec: note window fakes HF23 drags a frame: OnDragStart, the first point moves, OnDragStop; note_window_spec: NoteWindow position (NOTE-014) NP2 saves the dragged position in the windows setting +1 more |
| F71 | a hidden button takes clicks | KILLED (738 / 2 / 0) | ui_spec: ui fake client widgets does not click a hidden button, or one whose parent is hidden; note_window_spec: NoteWindow Delete (NOTE-011, NOTE-012) ND7 offers no Delete for a new note, even after typing |
| F72 | StaticPopup_Show returns nil for an undefined dialog | KILLED (739 / 1 / 0) | ui_spec: API fakes StaticPopup_Show raises for an unknown dialog and shows nothing, as the client does (StaticPopup.lua:309-313) |
| F73 | a dead player gets every popup | KILLED (739 / 1 / 0) | ui_spec: note window fakes StaticPopup HF28 refuses a popup without whileDead while the player is dead, cancelling it with no dialog |
| F74 | a popup of the same kind is not replaced | KILLED (736 / 4 / 0) | ui_spec: note window fakes StaticPopup HF27 replaces a shown popup of the same kind, cancelling it with override; note_window_spec: NoteWindow opening another key (NOTE-013) NK8 opens only the newest key when a second switch replaces the first question +2 more |
| F75 | an empty text is formatted | KILLED (729 / 11 / 0) | ui_spec: note window fakes StaticPopup HF24 formats its text with the arguments, or shows the first as it is for empty text; note_window_spec: NoteWindow Delete (NOTE-011, NOTE-012) ND1 asks first: the Delete popup names the player and the note stays +9 more |
| F76 | OnAccept's result never keeps the popup open | KILLED (739 / 1 / 0) | ui_spec: note window fakes StaticPopup HF25 accepts on button 1 with data and data2, closing unless OnAccept returns true |
| F77 | a closed popup takes clicks | KILLED (735 / 5 / 0) | ui_spec: note window fakes StaticPopup HF26 cancels on button 2 with the reason clicked; a closed popup takes no click; dialogs_spec: Dialogs ConfirmDelete DG4 runs the confirm callback once, on the confirm button, and then closes +3 more |
| F78 | a failing button handler escapes | KILLED (739 / 0 / 1) | ui_spec: note window fakes StaticPopup HF29 reports a failing button handler to the error handler, as the client's script |
| F79 | Esc closes a popup without hideOnEscape | KILLED (739 / 1 / 0) | ui_spec: note window fakes Escape HF22 leaves a popup without hideOnEscape open |
| F80 | Esc cancels with another reason | KILLED (739 / 1 / 0) | ui_spec: note window fakes Escape HF21 closes the shown popups first, then the special frames, else opens the game menu |
| F81 | a replaced popup is not cancelled | KILLED (739 / 1 / 0) | ui_spec: note window fakes StaticPopup HF27 replaces a shown popup of the same kind, cancelling it with override |
| F82 | a refused popup is not cancelled | KILLED (739 / 1 / 0) | ui_spec: note window fakes StaticPopup HF28 refuses a popup without whileDead while the player is dead, cancelling it with no dialog |
| NW189 | unsaved changes compare the box's escaped text with the stored comment | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow opening another key (NOTE-013) NK9 does not ask for a stored comment with pipes that nobody changed |
| NW190 | the saved relative point is the point | KILLED (739 / 1 / 0) | note_window_spec: NoteWindow position (NOTE-014) NP7 saves the relative point the client reports, which may differ from the point |
| DL26 | the confirm data is shared between popups (a Delete confirm runs the Discard callback) | KILLED (744 / 1 / 0) | dialogs_spec: Dialogs DG14 keeps each popup's own callback while a Delete and a Discard popup show together |
| F83 | a popup's text drops its second argument | KILLED (744 / 0 / 1) | ui_spec: note window fakes StaticPopup HF30 formats a text with two conversions with both arguments (GameDialog.lua:120-129) |
| F84 | capLetters counts the last continuation byte (0xBF) as a letter | KILLED (744 / 1 / 0) | ui_spec: note window fakes edit boxes HF31 count a letter whose last byte is 0xBF (Cyrillic pe, D0 BF) once |
| F85 | Escape reaches a focused edit box in a hidden frame | KILLED (744 / 1 / 0) | ui_spec: note window fakes Escape HF32 skips a focused edit box whose frame is hidden (a hidden frame takes no key) |
| F86 | Esc cancels the popups oldest first | KILLED (744 / 1 / 0) | ui_spec: note window fakes Escape HF33 cancels the shown popups newest first (StaticPopup_EscapePressed: ipairs_reverse) |

Rerun after the helper edits (`spec/helpers/ui.lua`, `apis.lua`), on the copy without
`spec/tools` (1955 tests), all KILLED: F01-F31 and F39-F41 (the helpers' own families, F08
re-anchored), IN01-IN54 (init_spec's at-load group loads the whole TOC, now with the UI files),
FM85-FM96 (Escape, next to Unescape) and H01-H02: 102 / 102.

### Fresh probes (the executor's)

Applied as an ad hoc catalog with a TAP run of the covering specs, falling back to the full
suite when they found nothing (so SURVIVED means the full suite passed). Seven survived; each
got a behavioural spec and a catalog entry, and is KILLED since. The plan's own probes P01-P28
(its section 9.5) were run on its prototype; the three of them it called equivalent and that
apply to this code were re-applied to the final code (below).

| Probe | Bug | After | Killed by |
| --- | --- | --- | --- |
| Q01 | unsaved changes compare the box's escaped text with the stored comment | SURVIVED (full suite) | since killed by NK9 (catalog NW189) |
| Q02 | the hover tooltip is owned by the window, not the button | KILLED (1 failing) | note_window_spec: NoteWindow status buttons (NOTE-003, NOTE-016, Checked-Plate, Two-Tone Status) NS7 shows a GameTooltip naming the status on hover, and hides it on leave |
| Q03 | a closed window still asks about the last note's changes | KILLED (98 failing) | note_window_spec: NoteWindow building (lazy, from the note flow only) NB2 builds the window once, on the first Open, and lists it once in UISpecialFrames; note_window_spec: NoteWindow building (lazy, from the note flow only) NB3 is a movable 340x326 PortraitFrameTemplate titled Codex Note with the codex icon as portrait +96 more |
| Q04 | the stored name wins over the context's | KILLED (1 failing) | note_window_spec: NoteWindow header (NOTE-002) NH4 vets every context value: an unreadable name or detail is never shown |
| Q05 | the selected label is always amber | KILLED (1 failing) | note_window_spec: NoteWindow status buttons (NOTE-003, NOTE-016, Checked-Plate, Two-Tone Status) NS3 draws the selected one in full colour on the plate, with its label in the lifted hue |
| Q06 | the placeholder never returns once hidden | KILLED (1 failing) | note_window_spec: NoteWindow opening an unnoted key (NOTE-001, NOTE-004) NO2 shows the placeholder in Placeholder Ink while the field is empty |
| Q07 | the left plate edge is drawn as a horizontal line | KILLED (1 failing) | note_window_spec: NoteWindow status buttons (NOTE-003, NOTE-016, Checked-Plate, Two-Tone Status) NS5 makes the plate a selected-plate fill with a 1-unit selected-outline |
| Q08 | the scroll bar is four lines high | KILLED (1 failing) | note_window_spec: NoteWindow comment field (NOTE-006, NOTE-007, NOTE-008, Amber Means Caution) NC7 pairs a MinimalScrollBar with the field, shown only when the text overflows |
| Q09 | the saved relative point is the point | SURVIVED (full suite) | since killed by NP7 (catalog NW190) |
| Q10 | the discard confirm opens the old key again | KILLED (2 failing) | note_window_spec: NoteWindow opening another key (NOTE-013) NK3 opens the other key on Discard, storing nothing for the first; note_window_spec: NoteWindow opening another key (NOTE-013) NK8 opens only the newest key when a second switch replaces the first question |
| Q11 | a popup's text drops its second argument | SURVIVED (full suite) | since killed by HF30 (catalog F83) |
| Q12 | an idle button's hover lifts it to full colour | KILLED (1 failing) | note_window_spec: NoteWindow status buttons (NOTE-003, NOTE-016, Checked-Plate, Two-Tone Status) NS8 lifts an idle icon part way on hover and greys it again on leave |
| Q13 | the shown result is always true | KILLED (2 failing) | dialogs_spec: Dialogs ConfirmDelete DG10 reports false when the client shows no popup; dialogs_spec: Dialogs ConfirmDiscard DG10 reports false when the client shows no popup |
| Q14 | the confirm data is shared between popups | SURVIVED (full suite) | since killed by DG14 (catalog DL26) |
| Q15 | Unescape collapses any run of pipes | KILLED (4 failing) | note_window_spec: NoteWindow an existing note (NOTE-005, NOTE-011) NE5 shows a stored comment's pipes literally and keeps them byte for byte; format_spec: Format Unescape UE1 turns every doubled pipe back into one +2 more |
| Q16 | capLetters counts the last continuation byte (0xBF) as a letter | SURVIVED (full suite) | since killed by HF31 (catalog F84) |
| Q17 | Escape reaches a focused edit box in a hidden window | SURVIVED (full suite) | since killed by HF32 (catalog F85) |
| Q18 | Esc closes the popups oldest first | SURVIVED (full suite) | since killed by HF33 (catalog F86) |
| Q19 | ScrollingEditBox:HasFocus reads the frame, not its edit box | KILLED (1 failing) | ui_spec: note window fakes templates ScrollingEditBoxTemplate HF12 holds a multi-line, white edit box in its scroll box |

Why the seven matter: Q01 made a stored comment with a pipe count as unsaved the moment it
opened (the box shows it escaped), so opening another player asked to discard nothing; Q09
saved a position the client reports with two different points as if they were one; Q14 let a
Delete confirm run a Discard callback when both popups are up; Q11, Q16, Q17 and Q18 are fake
fidelity gaps (a popup text formats with both arguments, `SetFormattedText(text, text_arg1,
text_arg2)`; a Cyrillic letter ending in byte 0xBF is one letter; a hidden frame takes no key;
`StaticPopup_EscapePressed` walks the shown dialogs with `ipairs_reverse`, read from
Gethe/wow-ui-source `forever` `Blizzard_StaticPopup/StaticPopup.lua`).

### Equivalent mutants (not in the catalog)

Re-applied to the final code; each SURVIVED the full suite, as expected:

| Mutant | Why it is equivalent |
| --- | --- |
| Open: `#key == 0` for `key == ""` (P10) | the same test for a string, and the type is checked first |
| the field's two callbacks registered without the `frame` owner (P21) | the registry makes up an owner; each callback still runs once |
| a `state.exists` guard in Delete's handler (P28) | the button is hidden for a new note and the client sends a hidden button no click (the fake models that, F61) |

Also left out as equivalent during the plan's prototype (so not in the code): `state = nil` in
OnHide, `state ~= nil` in `dirty`, `and state` in `Open`, `if not state` in Save and Delete, a
type check on the `windows` setting (always a table once Store is loaded, nil before), `or ""`
after `field:GetText()` (the text is set before it is read) and `timeout = 0` in the popups
(unset is no timeout). `field:ClearFocus()` vs `editBox:ClearFocus()` in OnHide (P22) is the
same widget; NZ12 happens to kill it.

### TASK-007 validation, iteration 1 (test-quality review)

The reviewer's fresh mutants left four majors alive. Each was first judged defect or unpinned:

| Finding | Reviewer's survivors | Verdict | Fix |
| --- | --- | --- | --- |
| 1: a new note's changes | R45 (`state.exists and dirty()`) | unpinned: the code was right, every NK spec started from a stored note | NK10-NK12 start from an unnoted key (NW191) |
| 2: drag-stop order | R53 (`savePosition()` before `StopMovingOrSizing()`) | unpinned in the specs, but the fake was unfaithful: `fake.drag` moved the point before `OnDragStop` | the fake commits the move at `StopMovingOrSizing` (F87-F91), HF23, HF36-HF38 pin it, NP2/NP3/NP7 now kill R53 (NW197) |
| 3: multi-line and whitespace | N20-N22 (flatten, strip leading, strip trailing newline), S17 (`typed()` trims), N23 (baseline flattens) | unpinned: Store does not trim and the window passes the text through | NV6, NV7, NK13, NK14 (NW192-NW196) |
| 4: escaped length against 1000 | none (a probe: 600 stored pipes read `1200 / 1000`) | a defect: the counter and `SetMaxLetters` counted the box's escaped letters while `Store.MAX_COMMENT` counts the comment | the box's limit is 1000 plus one per doubled pipe, set before the text; the counter subtracts those pipes; NC10-NC15 were written first and failed on the counter and the limit, NC11 once the fake cut `SetText` at the limit (NW198-NW203, F92) |

Fidelity: `EditBox:SetText` now keeps at most `SetMaxLetters` letters in the fake. The client's own
behaviour is not documented (`SimpleEditBoxAPIDocumentation.lua:759-767` lists the argument only),
so this is the stricter reading and an in-game check (DR-010). The same goes for the anchors
`GetPoint` reports while a frame moves: the fake reports the old ones until the stop, as
Blizzard's own drag handlers read them after it (`ClickToDragMixin`,
`Blizzard_SharedXML/Mainline/SharedUIPanelTemplates.lua:1523-1535`).

Re-anchored (the code they quote moved): NW53, NW54, NW107, NW145 (now 1001 characters) and NW188 (the
field's limit moved into `fit`), and F70 (the drag's move moved into `moveBy`).

| Mutant | What it breaks | Result | Killed by |
| --- | --- | --- | --- |
| NW191 | a new note's changes are not unsaved changes | KILLED (592 / 2 / 0) | NK10, NK11 |
| NW192 | Save flattens new lines to spaces | KILLED (592 / 2 / 0) | NV6, NV7 |
| NW193 | Save strips leading whitespace | KILLED (593 / 1 / 0) | NV6 |
| NW194 | Save strips a trailing new line | KILLED (593 / 1 / 0) | NV6 |
| NW195 | the typed comment is trimmed of trailing whitespace | KILLED (591 / 3 / 0) | NV6, NV7, NK13, NK14 |
| NW196 | the baseline flattens a stored comment's new lines | KILLED (592 / 2 / 0) | NV7, NK13 |
| NW197 | the position is saved before the move stops | KILLED (591 / 3 / 0) | NP2, NP3, NP7 |
| NW198 | the box's limit ignores the doubled pipes | KILLED (590 / 4 / 0) | NC10, NC11, NC12, NC13 |
| NW199 | the counter counts the box's escaped letters | KILLED (590 / 4 / 0) | NC10, NC12, NC13, NC14 |
| NW200 | the box's limit never falls back once raised | KILLED (593 / 1 / 0) | NC13 |
| NW201 | opening raises the limit after setting the text | KILLED (592 / 2 / 0) | NC10, NC11 (after the first run SURVIVED: the window had no limit yet, so both now open another note first) |
| NW202 | typing does not refit the limit | KILLED (592 / 2 / 0) | NC12, NC13 |
| NW203 | every pipe, not every doubled pair, is taken for escaping | KILLED (590 / 4 / 0) | NC10, NC12, NC13, NC14 |
| F87 | `StopMovingOrSizing` does not commit the move | KILLED (589 / 5 / 0) | HF23, HF38, NP2, NP3, NP7 |
| F88 | a drag moves a frame that never started moving | KILLED (593 / 1 / 0) | HF37 |
| F89 | a committed move is applied again at the next stop | KILLED (593 / 1 / 0) | HF38 |
| F90 | the move commits swapped | KILLED (589 / 5 / 0) | HF23, HF38, NP2, NP3, NP7 |
| F91 | `StopMovingOrSizing` leaves the frame moving | KILLED (591 / 3 / 0) | HF23, HF37, NP2 |
| F92 | an edit box's `SetText` keeps every letter | KILLED (593 / 1 / 0) | HF34 |
| F93 | fake SetFocus: OnEditFocusGained is not run | KILLED (956 / 2 / 0) | ui_spec: list window fakes HL3c, HL3d |
| F94 | fake SetFocus: the box that had the focus is not told it lost it | KILLED (957 / 1 / 0) | ui_spec: list window fakes HL3d |
| F95 | fake SetFocus: the box that had the focus keeps it | KILLED (956 / 2 / 0) | ui_spec: list window fakes HL3d, HL3c |
| F96 | fake ClearFocus: OnEditFocusLost is not run | KILLED (957 / 1 / 0) | ui_spec: list window fakes HL3c |
| F97 | fake ClearFocus: OnEditFocusLost runs on a box without the focus | KILLED (957 / 1 / 0) | ui_spec: list window fakes HL3c |
| F98 | fake SetFocus: OnEditFocusGained runs again on a box that has the focus | KILLED (957 / 1 / 0) | ui_spec: list window fakes HL3c |
| F99 | fake search box: the clear button needs focus and text | KILLED (957 / 1 / 0) | ui_spec: list window fakes HL2b |
| F100 | fake search box: the clear button follows the text only | KILLED (957 / 1 / 0) | ui_spec: list window fakes HL2b |
| F101 | fake search box: the clear button follows the focus only | KILLED (957 / 1 / 0) | ui_spec: list window fakes HL2b |
| F102 | fake hover: the frame under the cursor is left again when hovered again | KILLED (957 / 1 / 0) | ui_spec: list window fakes HL4b |
| F103 | fake hover: the frame under the cursor is entered again when hovered again | KILLED (957 / 1 / 0) | ui_spec: list window fakes HL4b |
| F104 | fake pool: the first released frame is reused first | KILLED (957 / 1 / 0) | ui_spec: list window fakes HL8b |
| F105 | fake: the row under a resting cursor does not take the mouse focus | KILLED (958 / 1 / 0) | ui_spec: list window fakes HL13 |
| F106 | fake Hide: a frame hidden under the cursor keeps the mouse focus | KILLED (958 / 1 / 0) | ui_spec: list window fakes HL4c, HL13 |

Run with `MUTATE_SPECS` (note_window, dialogs, format, ui, strict_safe: 594 tests, baseline passing).
Rerun on the final specs because the code they touch changed: NW53, NW54, NW79-NW81, NW107, NW145,
NW188, F42-F46, F65-F67, F70, all KILLED. The whole NW family (NW01-NW203, 203 mutants, two
parallel runs) was run again on the final code: 203 / 203 KILLED.

### TASK-007 validation, iteration 2 (test-quality review)

The review's one major: fresh mutant B12, `fit(state.comment)` instead of `fit(text)` in
`show`, sized the box's limit from the raw comment (a run of n pipes counts n/2 doubled pairs)
instead of the escaped text. NC10 and NC11 store 600 pipes, where the raw sizing (1300
letters) still holds the 1200 letters, so it survived. It is not a defect of the code (a probe
of 1000 pipes, 500 letters + 500 pipes and a mixed comment passes on the real code, counter
`1000 / 1000`, Save byte for byte); it is a gap in the specs. NC16 and NC17 close it: each of
four stored comments of exactly 1000 characters (1000 pipes, 500 letters + 500 pipes, 500
pipes + 500 letters, `a|` 500 times) opens whole (box text, limit 2000 / 1500 / 1500 / 1500,
counter `1000 / 1000` in Lifted Amber) and saves byte for byte after a status flip, both as the
first note and after another note. Verified RED: with NC16/NC17 removed, NW204 SURVIVED (114 / 0
on the note window spec); with them, KILLED (16 failures).

| ID | Mutation | Result | Killed by |
|----|----------|--------|-----------|
| NW204 | opening sizes the box's limit from the raw comment, not the escaped text (B12) | KILLED (114 / 16 / 0) | NC16, NC17 |
| NW205 | opening sizes the box's limit from the text the box held before | KILLED (112 / 18 / 0) | NC16, NC17 and others (18 failures) |

NW204 and NW205 were run with `MUTATE_SPECS` on spec/addon/note_window_spec.lua alone.

Main (TASK-010, TASK-011, TASK-022) was merged first. The merge changed spec/helpers/ui.lua
and apis.lua (the GameTooltip fake, hyperlink events), so the fake mutants were rerun with
`MUTATE_SPECS` on the 9 addon specs and the harness specs that load the UI fakes (996 tests,
baseline passing, two parallel runs): F42-F92 (51) and CH80-CH87 (8), 59 / 59 KILLED. The
whole suite (2537 tests) passes on the merged tree.

### Limits

Not testable in the fakes (in-game checklist, TASK-021): whether the template's own close
handler is tainted on an addon frame (the fake refuses `HideUIPanel` in combat
conservatively), the client's letter count of escape sequences and of a typed `|`, real word
wrapping in the field and the labels, and StaticPopup's four dialog frames (frame IDs with
gaps) and timeouts.
## Mutants added by TASK-012

The unit tooltip (UT01-UT37, UT52, UT53, UT55, UT56, UT62, `PlayerCodex/Integrations/Tooltip.lua`)
and the fakes it relies on (UT38-UT44 the GameTooltip `SetUnit`/`GetUnit`/`SetOwner` fake in
`spec/helpers/ui.lua`; UT47-UT51 and UT57-UT61 the unit APIs over `fake.units` in
`spec/helpers/apis.lua`). No id collided with main.
- UT45, UT46 and UT54 are not used. The plan wrote them before TASK-011 merged. CH83, CH84
  (the fake's `AddLine` wrap and `AddDoubleLine` right colour) and CH70 (`NoteTooltip.AddGap`'s
  blank line) now cover the same lines.
- Since TASK-011's `UI/NoteTooltip.lua` was on main, Tooltip.lua calls `NoteTooltip.StatusLabel`,
  `Comment` and `AddGap` instead of the plan's local copies (plan §7). UT15, UT16, UT19-UT21,
  UT28, UT29, UT32 and UT33 are re-anchored to those calls. NoteTooltip's own internals stay
  CH60-CH70's.
- UT55 (a truth test of the argument before the lock check) and UT56 (a closure wrapper that
  reads the argument first) are the untrappable SAFE-009 reads. No sentinel can see them. They
  are killed by the static rows in static_spec: `rules.lockFirst` on `onUnitTooltip`, and the
  file's only `Guard.Safe` call being `Guard.Safe(onUnitTooltip)`.

They ran in two parallel `tools/mutate.sh --catalog spec/mutants.lua ...` groups, scoped with
`MUTATE_SPECS` to the tooltip, ui, static, purity, globals, init and locale_keys specs (a
358-test baseline; 357 / 1 for UT62 after its spec gained a case). Every one is KILLED, so
no scoped survivor needed a whole-suite rerun. The summary is that scope with the mutant applied
(successes / failures / errors). The killing tests were read off a TAP run of the specs that
cover the mutated file; "+N more" counts the other failing tests of that run.

The SAFE-009 probes are UT02 and UT03 (the lock check moved below `tooltip:GetUnit()` and
below `type(tooltip.GetUnit)`) and UT52 (the setting read first).
- With chat locked, the registered post-call gets a typed secret sentinel (string, number,
  boolean) for both arguments.
- `Guard.CanRead`/`CanReadAll`, `Store.Get`/`Setting`, every `Names.*` and every
  `NoteTooltip.*` function are spied and must see zero calls.
- The fake's `canaccessvalue`/`issecretvalue` counters must not move, the post-call must
  return nothing (the client ignores post-call results), and the Guard ring must stay empty.
- Indexing a sentinel raises inside Guard.Safe, so UT03 leaves a ring entry and the
  global empty-ring check fails as well.

The family re-checks: the F mutants on `ui.lua` and `apis.lua` (F01-F03, F07-F31, F39, F40)
and CH80-CH87 (the GameTooltip and hyperlink fakes next to the edited block) ran scoped to
the harness specs plus the init, tooltip, chat_hover, chatdecor, client and globals specs (a
656-test baseline): 38 / 38 killed. The IN family was not rerun: init_spec already boots the
core files only (TASK-005), so the new registration never enters its counts.

| Mutant | Bug | After | Killed by |
| --- | --- | --- | --- |
| UT01 | no lock check: the unit is read while restricted | KILLED (346 / 12 / 3, scoped) | tooltip_spec: Tooltip while a restricted state is active (TIP-005, SAFE-001..004) adds nothing and never calls GetUnit during Encounter, and shows the note once it ends; tooltip_spec: Tooltip while a restricted state is active (TIP-005, SAFE-001..004) adds nothing and never calls GetUnit during ChallengeMode, and shows the note once it ends +13 more |
| UT02 | SAFE-009 probe: the lock check below the first GetUnit call | KILLED (347 / 11 / 3, scoped) | tooltip_spec: Tooltip while a restricted state is active (TIP-005, SAFE-001..004) adds nothing and never calls GetUnit during Encounter, and shows the note once it ends; tooltip_spec: Tooltip while a restricted state is active (TIP-005, SAFE-001..004) adds nothing and never calls GetUnit during ChallengeMode, and shows the note once it ends +12 more |
| UT03 | SAFE-009 probe: the lock check below the first argument read (tooltip.GetUnit) | KILLED (353 / 5 / 3, scoped) | tooltip_spec: Tooltip locked short-circuit proof (SAFE-009) reads no argument, vets nothing, keys nothing and returns nothing (string sentinels); guard_ring: suite after_each +6 more |
| UT04 | the lock check inverted | KILLED (319 / 27 / 15, scoped) | tooltip_spec: Tooltip a noted player (TIP-001, TIP-002) gains a gap, the positive status line and the comment, after Blizzard's lines; tooltip_spec: Tooltip a noted player (TIP-001, TIP-002) gains a gap, the neutral status line and the comment, after Blizzard's lines +40 more |
| UT05 | tooltip notes off is ignored | KILLED (356 / 2 / 0, scoped) | tooltip_spec: Tooltip a noted player (TIP-001, TIP-002) reads the setting and the note on every hover; tooltip_spec: Tooltip leaves the tooltip unchanged (TIP-003, TIP-004, SET-002) with tooltip notes off, without reading the unit |
| UT06 | the setting is checked after the unit is read | KILLED (357 / 1 / 0, scoped) | tooltip_spec: Tooltip leaves the tooltip unchanged (TIP-003, TIP-004, SET-002) with tooltip notes off, without reading the unit |
| UT07 | a tooltip without GetUnit is called anyway (raises) | KILLED (357 / 1 / 1, scoped) | tooltip_spec: Tooltip leaves the tooltip unchanged (TIP-003, TIP-004, SET-002) on a tooltip without GetUnit (ShoppingTooltipTemplate), recording nothing; guard_ring: suite after_each |
| UT08 | the unit token is not vetted | KILLED (355 / 3 / 2, scoped) | tooltip_spec: Tooltip a secret unit identity (TIP-003) as the unit token: vetted, never keyed, the line count unchanged; guard_ring: suite after_each +3 more |
| UT09 | the player flag is not vetted | KILLED (356 / 2 / 0, scoped) | tooltip_spec: Tooltip a secret unit identity (TIP-003) as the player flag: vetted, never keyed, the line count unchanged; static_spec: vet order onUnitTooltip vets isPlayer with Guard.CanRead before any other use |
| UT10 | NPCs pass (no player check) | KILLED (357 / 1 / 0, scoped) | tooltip_spec: Tooltip leaves the tooltip unchanged (TIP-003, TIP-004, SET-002) for an NPC, even one whose name keys to a note |
| UT11 | the name is not vetted | KILLED (356 / 2 / 0, scoped) | tooltip_spec: Tooltip a secret unit identity (TIP-003) as the name: vetted, never keyed, the line count unchanged; static_spec: vet order onUnitTooltip vets name with Guard.CanRead before any other use |
| UT12 | the surname or realm is not vetted | KILLED (356 / 2 / 0, scoped) | tooltip_spec: Tooltip a secret unit identity (TIP-003) as the surname: vetted, never keyed, the line count unchanged; static_spec: vet order onUnitTooltip vets second with Guard.CanRead before any other use |
| UT13 | the key drops the surname or realm | KILLED (333 / 17 / 8, scoped) | tooltip_spec: Tooltip a noted player (TIP-001, TIP-002) gains a gap, the positive status line and the comment, after Blizzard's lines; tooltip_spec: Tooltip a noted player (TIP-001, TIP-002) gains a gap, the neutral status line and the comment, after Blizzard's lines +23 more |
| UT14 | the note is looked up by the bare name, not the key | KILLED (333 / 16 / 9, scoped) | tooltip_spec: Tooltip a noted player (TIP-001, TIP-002) gains a gap, the positive status line and the comment, after Blizzard's lines; tooltip_spec: Tooltip a noted player (TIP-001, TIP-002) gains a gap, the neutral status line and the comment, after Blizzard's lines +23 more |
| UT15 | no gap line | KILLED (339 / 16 / 3, scoped) | tooltip_spec: Tooltip a noted player (TIP-001, TIP-002) gains a gap, the positive status line and the comment, after Blizzard's lines; tooltip_spec: Tooltip a noted player (TIP-001, TIP-002) gains a gap, the neutral status line and the comment, after Blizzard's lines +17 more |
| UT16 | the gap after the status line | KILLED (351 / 6 / 2, scoped) | tooltip_spec: Tooltip a noted player (TIP-001, TIP-002) gains a gap, the positive status line and the comment, after Blizzard's lines; tooltip_spec: Tooltip a noted player (TIP-001, TIP-002) gains a gap, the neutral status line and the comment, after Blizzard's lines +6 more |
| UT17 | status text in the icon fill hue (Two-Tone Status) | KILLED (351 / 6 / 1, scoped) | tooltip_spec: Tooltip a noted player (TIP-001, TIP-002) gains a gap, the positive status line and the comment, after Blizzard's lines; tooltip_spec: Tooltip a noted player (TIP-001, TIP-002) gains a gap, the neutral status line and the comment, after Blizzard's lines +5 more |
| UT18 | the icon at the row size (16), not the tooltip size (13) | KILLED (352 / 6 / 0, scoped) | tooltip_spec: Tooltip a noted player (TIP-001, TIP-002) gains a gap, the positive status line and the comment, after Blizzard's lines; tooltip_spec: Tooltip a noted player (TIP-001, TIP-002) gains a gap, the neutral status line and the comment, after Blizzard's lines +4 more |
| UT19 | status as text alone, no icon (Shape-First) | KILLED (351 / 6 / 1, scoped) | tooltip_spec: Tooltip a noted player (TIP-001, TIP-002) gains a gap, the positive status line and the comment, after Blizzard's lines; tooltip_spec: Tooltip a noted player (TIP-001, TIP-002) gains a gap, the neutral status line and the comment, after Blizzard's lines +5 more |
| UT20 | every status shows the neutral label | KILLED (353 / 5 / 0, scoped) | tooltip_spec: Tooltip a noted player (TIP-001, TIP-002) gains a gap, the positive status line and the comment, after Blizzard's lines; tooltip_spec: Tooltip a noted player (TIP-001, TIP-002) gains a gap, the negative status line and the comment, after Blizzard's lines +3 more |
| UT21 | the raw status key instead of its label | KILLED (351 / 6 / 1, scoped) | tooltip_spec: Tooltip a noted player (TIP-001, TIP-002) gains a gap, the positive status line and the comment, after Blizzard's lines; tooltip_spec: Tooltip a noted player (TIP-001, TIP-002) gains a gap, the neutral status line and the comment, after Blizzard's lines +5 more |
| UT22 | the source label in the status hue, not Source Ink | KILLED (352 / 6 / 0, scoped) | tooltip_spec: Tooltip a noted player (TIP-001, TIP-002) gains a gap, the positive status line and the comment, after Blizzard's lines; tooltip_spec: Tooltip a noted player (TIP-001, TIP-002) gains a gap, the neutral status line and the comment, after Blizzard's lines +4 more |
| UT23 | no source label | KILLED (352 / 6 / 0, scoped) | tooltip_spec: Tooltip a noted player (TIP-001, TIP-002) gains a gap, the positive status line and the comment, after Blizzard's lines; tooltip_spec: Tooltip a noted player (TIP-001, TIP-002) gains a gap, the neutral status line and the comment, after Blizzard's lines +4 more |
| UT24 | five comment lines | KILLED (355 / 3 / 0, scoped) | tooltip_spec: Tooltip a noted player (TIP-001, TIP-002) cuts the comment to 4 lines with an ellipsis (newlines end lines); tooltip_spec: Tooltip a noted player (TIP-001, TIP-002) wraps at 34 characters a line: a full fourth line gives up its last character for the ellipsis +1 more |
| UT25 | three comment lines | KILLED (355 / 3 / 0, scoped) | tooltip_spec: Tooltip a noted player (TIP-001, TIP-002) cuts the comment to 4 lines with an ellipsis (newlines end lines); tooltip_spec: Tooltip a noted player (TIP-001, TIP-002) wraps at 34 characters a line: a full fourth line gives up its last character for the ellipsis +1 more |
| UT26 | 35 characters a line | KILLED (356 / 2 / 0, scoped) | tooltip_spec: Tooltip a noted player (TIP-001, TIP-002) wraps at 34 characters a line: a full fourth line gives up its last character for the ellipsis; tooltip_spec: Tooltip a noted player (TIP-001, TIP-002) shows escape sequences as typed: every \| doubled, after the cut (never \|…) |
| UT27 | 33 characters a line | KILLED (356 / 2 / 0, scoped) | tooltip_spec: Tooltip a noted player (TIP-001, TIP-002) wraps at 34 characters a line: a full fourth line gives up its last character for the ellipsis; tooltip_spec: Tooltip a noted player (TIP-001, TIP-002) shows escape sequences as typed: every \| doubled, after the cut (never \|…) |
| UT28 | the comment is not escaped (\|c, \|H, \|T run) | KILLED (354 / 2 / 2, scoped) | tooltip_spec: Tooltip a noted player (TIP-001, TIP-002) gains the gap and the status line only for an empty or blank comment; tooltip_spec: Tooltip a noted player (TIP-001, TIP-002) shows escape sequences as typed: every \| doubled, after the cut (never \|…) +2 more |
| UT29 | escaped before the cut (a pipe pair can be cut to \|…) | KILLED (357 / 1 / 0, scoped) | tooltip_spec: Tooltip a noted player (TIP-001, TIP-002) shows escape sequences as typed: every \| doubled, after the cut (never \|…) |
| UT30 | the comment does not wrap | KILLED (350 / 8 / 0, scoped) | tooltip_spec: Tooltip a noted player (TIP-001, TIP-002) gains a gap, the positive status line and the comment, after Blizzard's lines; tooltip_spec: Tooltip a noted player (TIP-001, TIP-002) gains a gap, the neutral status line and the comment, after Blizzard's lines +6 more |
| UT31 | the comment in Warm Muted, not white | KILLED (350 / 8 / 0, scoped) | tooltip_spec: Tooltip a noted player (TIP-001, TIP-002) gains a gap, the positive status line and the comment, after Blizzard's lines; tooltip_spec: Tooltip a noted player (TIP-001, TIP-002) gains a gap, the neutral status line and the comment, after Blizzard's lines +6 more |
| UT32 | a blank comment still adds a line | KILLED (357 / 1 / 0, scoped) | tooltip_spec: Tooltip a noted player (TIP-001, TIP-002) gains the gap and the status line only for an empty or blank comment |
| UT33 | lines added before the comment is worked out (a failure leaves half a note) | KILLED (355 / 0 / 6, scoped) | tooltip_spec: Tooltip containment (DR-005) adds no line when Format.Truncate fails, and records the failure once; guard_ring: suite after_each +4 more |
| UT34 | the post-call is registered unwrapped | KILLED (320 / 22 / 70, scoped) | tooltip_spec: Tooltip a noted player (TIP-001, TIP-002) gains a gap, the positive status line and the comment, after Blizzard's lines; guard_ring: suite after_each +90 more |
| UT35 | the post-call is registered for every tooltip type | KILLED (352 / 2 / 4, scoped) | tooltip_spec: Tooltip locked short-circuit proof (SAFE-009) reads no argument, vets nothing, keys nothing and returns nothing (string sentinels); tooltip_spec: Tooltip locked short-circuit proof (SAFE-009) reads no argument, vets nothing, keys nothing and returns nothing (number sentinels) +4 more |
| UT36 | registered at file load, not through Init | KILLED (348 / 10 / 0, scoped) | tooltip_spec: Tooltip registration (NFR-003) adds one wrapped unit post-call at PLAYER_LOGIN, through Init, and nothing at file load; tooltip_spec: Tooltip registration (NFR-003) adds nothing on an unsupported client (NFR-013) +8 more |
| UT37 | a note is never shown | KILLED (333 / 16 / 9, scoped) | tooltip_spec: Tooltip a noted player (TIP-001, TIP-002) gains a gap, the positive status line and the comment, after Blizzard's lines; tooltip_spec: Tooltip a noted player (TIP-001, TIP-002) gains a gap, the neutral status line and the comment, after Blizzard's lines +23 more |
| UT38 | fake SetUnit: post-calls run before Blizzard's lines | KILLED (339 / 19 / 0, scoped) | ui_spec: ui fake client GameTooltip unit data adds Blizzard's lines, runs the unit post-calls with the unit's data, then shows; tooltip_spec: Tooltip a noted player (TIP-001, TIP-002) gains a gap, the positive status line and the comment, after Blizzard's lines +17 more |
| UT39 | fake SetUnit: shows before the post-calls | KILLED (357 / 1 / 0, scoped) | ui_spec: ui fake client GameTooltip unit data adds Blizzard's lines, runs the unit post-calls with the unit's data, then shows |
| UT40 | fake SetUnit: keeps the old lines | KILLED (357 / 1 / 0, scoped) | ui_spec: ui fake client GameTooltip unit data adds Blizzard's lines, runs the unit post-calls with the unit's data, then shows |
| UT41 | fake SetUnit: an unknown unit leaves the tooltip shown | KILLED (357 / 1 / 0, scoped) | ui_spec: ui fake client GameTooltip unit data hides for a unit the client does not know, and runs no post-call |
| UT42 | fake GetUnit: answers for any primary data | KILLED (357 / 1 / 0, scoped) | ui_spec: ui fake client GameTooltip unit data reads nothing back when the primary data is another type's |
| UT43 | fake GetUnit: the token is the unit table's key, not UnitTokenFromGUID's | KILLED (354 / 4 / 0, scoped) | ui_spec: ui fake client GameTooltip unit data gives the guid alone for a unit without a token, and a secret token as it is; tooltip_spec: Tooltip leaves the tooltip unchanged (TIP-003, TIP-004, SET-002) for a unit the client has no token for +2 more |
| UT44 | fake SetOwner: the old unit data stays | KILLED (357 / 1 / 0, scoped) | ui_spec: ui fake client GameTooltip unit data reads back name, token and guid, and nothing once the tooltip is owned anew |
| UT47 | fake unit APIs: a secret argument from the addon is accepted where only untainted code may pass one | KILLED (357 / 1 / 0, scoped) | ui_spec: API fakes units refuse a secret argument where only untainted code may pass one |
| UT48 | fake UnitName: no surname or realm | KILLED (331 / 19 / 8, scoped) | ui_spec: API fakes units answer for the unit a token names; tooltip_spec: Tooltip a noted player (TIP-001, TIP-002) gains a gap, the positive status line and the comment, after Blizzard's lines +25 more |
| UT49 | fake UnitTokenFromGUID: ignores the token override | KILLED (353 / 5 / 0, scoped) | ui_spec: ui fake client GameTooltip unit data gives the guid alone for a unit without a token, and a secret token as it is; ui_spec: API fakes units find a token by guid (a secret guid too), or its override, or nothing +3 more |
| UT50 | fake UnitIsPlayer: an unknown unit is a player | KILLED (357 / 1 / 0, scoped) | ui_spec: API fakes units know nothing of an unknown or nil unit, nor a class, race or guild not set |
| UT51 | fake UnitName: a secret unit gives a readable name | KILLED (356 / 2 / 0, scoped) | ui_spec: ui fake client GameTooltip unit data gives the guid alone for a unit without a token, and a secret token as it is; ui_spec: API fakes units refuse a secret argument where only untainted code may pass one |
| UT52 | the setting is read before the lock check (SAFE-009: the lock comes first) | KILLED (353 / 5 / 0, scoped) | tooltip_spec: Tooltip locked short-circuit proof (SAFE-009) reads no argument, vets nothing, keys nothing and returns nothing (string sentinels); tooltip_spec: Tooltip locked short-circuit proof (SAFE-009) reads no argument, vets nothing, keys nothing and returns nothing (number sentinels) +3 more |
| UT53 | the tooltipNotes setting is not the one read | KILLED (356 / 2 / 0, scoped) | tooltip_spec: Tooltip a noted player (TIP-001, TIP-002) reads the setting and the note on every hover; tooltip_spec: Tooltip leaves the tooltip unchanged (TIP-003, TIP-004, SET-002) with tooltip notes off, without reading the unit |
| UT55 | SAFE-009 probe: an untrappable read of the argument (a truth test) before the lock check | KILLED (357 / 1 / 0, scoped) | static_spec: vet order onUnitTooltip evaluates the lock check before any argument is touched (SAFE-009) |
| UT56 | SAFE-009 probe: a closure wrapper reads the argument before the post-call runs | KILLED (357 / 1 / 0, scoped) | static_spec: vet order the unit tooltip's only Guard.Safe wrapper is onUnitTooltip itself (SAFE-009) |
| UT57 | fake UnitIsUnit: any two known units are the same | KILLED (357 / 1 / 0, scoped) | ui_spec: API fakes units tell whether two tokens name the same unit, secretly when either identity is |
| UT58 | fake UnitIsUnit: a restricted identity compares readably | KILLED (357 / 1 / 0, scoped) | ui_spec: API fakes units tell whether two tokens name the same unit, secretly when either identity is |
| UT59 | fake UnitLevel: nil, not 0, for no unit | KILLED (357 / 1 / 0, scoped) | ui_spec: API fakes units know nothing of an unknown or nil unit, nor a class, race or guild not set |
| UT60 | fake UnitClass: answers the race | KILLED (356 / 2 / 0, scoped) | ui_spec: API fakes units answer for the unit a token names; ui_spec: API fakes units hand back secret fields as they are |
| UT61 | fake GetGuildInfo: the record table, not its values | KILLED (356 / 2 / 0, scoped) | ui_spec: API fakes units answer for the unit a token names; ui_spec: API fakes units know nothing of an unknown or nil unit, nor a class, race or guild not set |
| UT62 | a nil tooltipNotes setting (store unbound) counts as on | KILLED (357 / 1 / 0, scoped) | tooltip_spec: Tooltip leaves the tooltip unchanged (TIP-003, TIP-004, SET-002) when Store is unbound (no saved notes loaded), a nil setting being off: the unit is not read |

### Fresh probes (the plan's §8.5 and the executor's)

Applied as an ad hoc catalog with `tools/mutate.sh --catalog <probes>`, scoped as above.
P5-P14 are KILLED. P1-P4 survived as the plan predicted: they are equivalent (below).
P15 (a nil `tooltipNotes` counts as on) survived first. It is a real change: with the store
unbound, the post-call would read the unit. So the unbound-store spec now also asserts that
`GetUnit` is never called. The probe is in the catalog as UT62, KILLED.

| Probe | Bug | Result |
| --- | --- | --- |
| P5 | the Truncate arguments swapped (34 lines of 4) | KILLED (340 / 3 / 0) |
| P6 | `Init.Register("", ...)`: refused, nothing hooked | KILLED (306 / 21 / 16) |
| P7 | the double line's left and right colours swapped | KILLED (337 / 6 / 0) |
| P8 | the note's name shown as the comment | KILLED (333 / 10 / 0) |
| P9 | the icon at the chat size, not 13 | KILLED (337 / 6 / 0) |
| P10 | the gap after the comment | KILLED (332 / 10 / 2) |
| P11 | label and "Player Codex" swapped | KILLED (337 / 6 / 0) |
| P12 | `UnitName("mouseover")`, not the shown unit's | KILLED (340 / 1 / 2): "reads the unit of the token the tooltip shows" |
| P13 | a second post-call for `AllTypes` | KILLED (318 / 15 / 20) |
| P14 | GetUnit's name taken as the token | KILLED (312 / 19 / 12) |
| P15 | a nil setting counts as on | SURVIVED (scoped), now UT62: KILLED |

### Equivalent mutants (not in the catalog)

- `isPlayer ~= true` → `not isPlayer` (P1): UnitIsPlayer returns a boolean
  (UnitDocumentation.lua:2283, `Type = "bool"`, Nilable false), and the value is vetted first.
- `Store.Get(key)` → `key and Store.Get(key)` (P2): `Store.Get(nil)` is nil (noteOf refuses a
  non-string key).
- `if comment then` → `if comment and comment ~= "" then` (P3): `NoteTooltip.Comment` returns
  nil for a blank text, never "".
- `type(tooltip.GetUnit) ~= "function"` → `tooltip.GetUnit == nil` (P4): on every client,
  GetUnit is a mixin function or absent.

### Limits

- The 34-characters-a-line figure is an estimate: GameTooltipText at 12 in a unit tooltip about
  230 units wide. The real wrap is C-side. The in-game checklist records the count, and
  TASK-020 tunes it.
- The fake's `SetUnit` models one `ProcessInfo` pass: no pre-calls, no `append`, and no
  `tooltipPostCall` from the info. Blizzard's unit lines are plain text, and the health bar
  and the world-cursor path (`SetWorldCursor`) are not modelled. The post-call reads only
  `tooltip:GetUnit()`, which they all share (TooltipUtil.GetDisplayedUnit).
- `UnitLevel`'s 0 for a unit the client does not know, and `UnitName`'s empty answer for one,
  are not in the generated docs. The fake follows common client behaviour, and no TASK-012
  spec depends on either.
- The thinnest kills are UT39-UT42, UT44, UT47, UT50, UT57-UT59. Each fails exactly one
  harness spec, which is the fake's own contract.

## Mutants added by TASK-014

SettingsPanel (SP01-SP54, SP78-SP84, SP85-SP121, `PlayerCodex/UI/SettingsPanel.lua`; SP54 its TOC line),
`Format.RestrictionName` (SP55-SP58, `PlayerCodex/Core/Format.lua`) and the Settings and
checkbox fakes (SP59-SP73 `spec/helpers/apis.lua`, SP74-SP77 and SP122-SP123 `spec/helpers/ui.lua`).
SP78 and SP79 pin the panel's SAFE-009 rows in `spec/static_spec.lua`. SP80-SP84 are executor
probes that first SURVIVED (see the probes below). SP85-SP123 come from validation iteration 1
(see its section below).

How they were run: `MUTATE_SPECS` scoped to settings, format, the ui and strict_safe harness
specs, purity, globals, init, sanity, static and locale_keys (baseline 732 green), in two
parallel groups. SP36, SP45, SP54, SP59 and F11 (whose Settings section was rewritten
around its anchor line, kept verbatim) were rerun on the whole suite (2624 tests): all
killed. The After column is the scoped run's busted summary (successes / failures /
errors). SP85-SP123 ran on the same scope (baseline 812 green), in two parallel groups; SP01-SP84 were rerun on it after the changes (SP44's text follows the new `started` flag): 84 / 84 killed. The killing tests come from a TAP run of the covering specs.

| Mutant | Bug | After | Killed by |
| --- | --- | --- | --- |
| SP01 | status: never paused (SET-004) | KILLED (722 / 10 / 0) | settings_spec: SettingsPanel registration RG6 registers during a PvP match too, and shows Paused; settings_spec: SettingsPanel status line ST3 Paused: PvP match in Lifted Amber during a match, Active in white after +8 more |
| SP02 | status: Active keeps the last colour (amber after a pause) | KILLED (730 / 2 / 0) | settings_spec: SettingsPanel status line ST1 reads Status Active · N notes: gold label, white Active, Warm Muted count; settings_spec: SettingsPanel status line ST3 Paused: PvP match in Lifted Amber during a match, Active in white after |
| SP03 | status: names the second active restriction | KILLED (724 / 8 / 0) | settings_spec: SettingsPanel registration RG6 registers during a PvP match too, and shows Paused; settings_spec: SettingsPanel status line ST3 Paused: PvP match in Lifted Amber during a match, Active in white after +6 more |
| SP04 | status: Paused in the icon fill hue (Two-Tone) | KILLED (729 / 3 / 0) | settings_spec: SettingsPanel status line ST3 Paused: PvP match in Lifted Amber during a match, Active in white after; settings_spec: SettingsPanel status line ST6 a provisional lock names nothing: the generic pause in amber +1 more |
| SP05 | status: never names the restriction | KILLED (724 / 8 / 0) | settings_spec: SettingsPanel registration RG6 registers during a PvP match too, and shows Paused; settings_spec: SettingsPanel status line ST3 Paused: PvP match in Lifted Amber during a match, Active in white after +6 more |
| SP06 | status: the generic pause in white | KILLED (730 / 2 / 0) | settings_spec: SettingsPanel status line ST6 a provisional lock names nothing: the generic pause in amber; settings_spec: SettingsPanel status line ST7 an unknown restriction state: the generic pause |
| SP07 | askSource: a failing State enables the button | KILLED (731 / 1 / 0) | settings_spec: SettingsPanel import block IM8 a failing State leaves the button off and the line empty; the rest refreshes |
| SP08 | refreshImport: the block never shows | KILLED (728 / 3 / 1) | settings_spec: SettingsPanel import block IM3 an enabled state: the line in Lifted Green, a click starts the import; settings_spec: SettingsPanel import block IM7 a source set while shown appears one frame later +2 more |
| SP09 | refreshImport: shown without a source (raises later) | KILLED (730 / 2 / 30) | guard_ring: suite after_each; guard_ring: suite after_each +30 more |
| SP10 | refreshImport: the lock is ignored (source asked, button live: SAFE-009) | KILLED (731 / 1 / 0) | settings_spec: SettingsPanel import block IM5 locked: the source is not asked, the button off with the amber paused line |
| SP11 | refreshImport: locked leaves the button enabled | KILLED (731 / 1 / 0) | settings_spec: SettingsPanel import block IM5 locked: the source is not asked, the button off with the amber paused line |
| SP12 | refreshImport: the locked line in the fill hue | KILLED (731 / 1 / 0) | settings_spec: SettingsPanel import block IM5 locked: the source is not asked, the button off with the amber paused line |
| SP13 | refreshImport: locked still asks the source | KILLED (731 / 1 / 0) | settings_spec: SettingsPanel import block IM5 locked: the source is not asked, the button off with the amber paused line |
| SP14 | refreshImport: any truthy State enables | KILLED (731 / 1 / 0) | settings_spec: SettingsPanel import block IM10 only true enables, only a string is shown |
| SP15 | refreshImport: the button ignores State | KILLED (729 / 3 / 0) | settings_spec: SettingsPanel import block IM4 a disabled state: the line in Warm Muted (any tone but positive), a click starts nothing; settings_spec: SettingsPanel import block IM8 a failing State leaves the button off and the line empty; the rest refreshes +1 more |
| SP16 | refreshImport: a line that is not a string is shown | KILLED (731 / 1 / 0) | settings_spec: SettingsPanel import block IM10 only true enables, only a string is shown |
| SP17 | refreshImport: the tones swapped | KILLED (730 / 2 / 0) | settings_spec: SettingsPanel import block IM3 an enabled state: the line in Lifted Green, a click starts the import; settings_spec: SettingsPanel import block IM4 a disabled state: the line in Warm Muted (any tone but positive), a click starts nothing |
| SP18 | refreshImport: the positive tone in the fill hue | KILLED (731 / 1 / 0) | settings_spec: SettingsPanel import block IM3 an enabled state: the line in Lifted Green, a click starts the import |
| SP19 | refresh: the chat box shows tooltipNotes | KILLED (729 / 3 / 0) | settings_spec: SettingsPanel toggles TG4 shows a stored chatIcons = false; settings_spec: SettingsPanel toggles TG5 a changed toggle survives a reload (SET-003) +1 more |
| SP20 | refresh: the tooltip box shows chatIcons | KILLED (730 / 2 / 0) | settings_spec: SettingsPanel toggles TG4 shows a stored chatIcons = false; settings_spec: SettingsPanel toggles TG5 a changed toggle survives a reload (SET-003) |
| SP21 | refresh: the state colour is not set | KILLED (728 / 0 / 4) | settings_spec: SettingsPanel status line ST1 reads Status Active · N notes: gold label, white Active, Warm Muted count; settings_spec: SettingsPanel status line ST3 Paused: PvP match in Lifted Amber during a match, Active in white after +2 more |
| SP22 | refresh: the count without its separator | KILLED (725 / 7 / 0) | settings_spec: SettingsPanel status line ST1 reads Status Active · N notes: gold label, white Active, Warm Muted count; settings_spec: SettingsPanel status line ST2 counts in the plural form and follows a deletion +5 more |
| SP23 | refresh: the import block is never refreshed | KILLED (723 / 7 / 2) | settings_spec: SettingsPanel import block IM3 an enabled state: the line in Lifted Green, a click starts the import; settings_spec: SettingsPanel import block IM4 a disabled state: the line in Warm Muted (any tone but positive), a click starts nothing +7 more |
| SP24 | flush: pending never clears (one refresh ever) | KILLED (728 / 4 / 0) | settings_spec: SettingsPanel status line ST3 Paused: PvP match in Lifted Amber during a match, Active in white after; settings_spec: SettingsPanel status line ST5 names the first restriction in Guard's order (PvPMatch before Map) +2 more |
| SP25 | changed: no coalescing (a timer per change) | KILLED (731 / 1 / 0) | settings_spec: SettingsPanel status line ST8 50 saves in one frame cost one refresh and one Count |
| SP26 | changed: works while hidden | KILLED (730 / 2 / 1) | settings_spec: SettingsPanel toggles TG6 follows a store change one frame later while shown, on the next display while closed; settings_spec: SettingsPanel status line ST9 a closed panel does no work and catches up on its next display +1 more |
| SP27 | changed: pending set before the timer call (a failed call stops every later refresh) | KILLED (731 / 1 / 0) | settings_spec: SettingsPanel containment and non-interference CT4 a failing C_Timer.After is contained and does not stop later refreshes |
| SP28 | changed: refreshes at once, per change | KILLED (726 / 4 / 2) | settings_spec: SettingsPanel toggles TG6 follows a store change one frame later while shown, on the next display while closed; settings_spec: SettingsPanel status line ST8 50 saves in one frame cost one refresh and one Count +4 more |
| SP29 | toggle: the box keeps the click's state, not the store's | KILLED (730 / 2 / 0) | settings_spec: SettingsPanel toggles TG7 a store that never loaded: the box shows off and a click stores nothing; settings_spec: SettingsPanel toggles TG9 a click handler reads none of its arguments (secrets in, nothing vetted) |
| SP30 | toggle: always writes false | KILLED (731 / 1 / 0) | settings_spec: SettingsPanel toggles TG2 unchecking chat icons stores false at once, the tooltip box untouched |
| SP31 | toggle: the chat box writes tooltipNotes | KILLED (730 / 2 / 0) | settings_spec: SettingsPanel toggles TG2 unchecking chat icons stores false at once, the tooltip box untouched; settings_spec: SettingsPanel toggles TG9 a click handler reads none of its arguments (secrets in, nothing vetted) |
| SP32 | toggle: the tooltip box writes chatIcons | KILLED (730 / 2 / 0) | settings_spec: SettingsPanel toggles TG3 the tooltip box switches tooltipNotes only; settings_spec: SettingsPanel toggles TG5 a changed toggle survives a reload (SET-003) |
| SP33 | startImport: starts under a lock no refresh has shown (SAFE-009) | KILLED (730 / 2 / 0) | settings_spec: SettingsPanel import block IM6 a provisional lock no refresh has shown still blocks the click; static_spec: vet order startImport evaluates the lock check before anything else (SAFE-009) |
| SP34 | startImport: never starts | KILLED (730 / 1 / 1) | settings_spec: SettingsPanel import block IM3 an enabled state: the line in Lifted Green, a click starts the import; settings_spec: SettingsPanel import block IM9 a failing Start is contained |
| SP35 | checkbox: the label keeps the template's small font (Gold Label) | KILLED (731 / 1 / 0) | settings_spec: SettingsPanel toggles TG8 native UICheckButtonTemplate boxes with gold GameFontNormal labels |
| SP36 | checkbox: OnClick unwrapped (DR-005) | KILLED (692 / 8 / 74) | settings_spec: SettingsPanel registration RG3 shows the canvas inside the panel's canvas, built once; guard_ring: suite after_each +80 more |
| SP37 | import button at the 84 minimum, not 210 (DESIGN.md Buttons) | KILLED (731 / 1 / 0) | settings_spec: SettingsPanel import block IM1 without a source: built hidden, the 210-wide button disabled, the reason line wraps |
| SP38 | import button enabled before any state | KILLED (731 / 1 / 0) | settings_spec: SettingsPanel import block IM1 without a source: built hidden, the 210-wide button disabled, the reason line wraps |
| SP39 | reason line does not wrap | KILLED (731 / 1 / 0) | settings_spec: SettingsPanel import block IM1 without a source: built hidden, the 210-wide button disabled, the reason line wraps |
| SP40 | reason line under the description, not the button | KILLED (726 / 0 / 6) | settings_spec: SettingsPanel import block IM1 without a source: built hidden, the 210-wide button disabled, the reason line wraps; settings_spec: SettingsPanel import block IM3 an enabled state: the line in Lifted Green, a click starts the import +4 more |
| SP41 | the block is shown before a source exists | KILLED (730 / 2 / 0) | settings_spec: SettingsPanel import block IM1 without a source: built hidden, the 210-wide button disabled, the reason line wraps; settings_spec: SettingsPanel import block IM7 a source set while shown appears one frame later |
| SP42 | the title in a body font | KILLED (731 / 1 / 0) | settings_spec: SettingsPanel registration RG3 shows the canvas inside the panel's canvas, built once |
| SP43 | the tooltip toggle anchored to the canvas, not under the chat toggle | KILLED (731 / 1 / 0) | settings_spec: SettingsPanel toggles TG8 native UICheckButtonTemplate boxes with gold GameFontNormal labels |
| SP44 | onShow builds on every display | KILLED (729 / 3 / 0) | settings_spec: SettingsPanel registration RG3 shows the canvas inside the panel's canvas, built once; settings_spec: SettingsPanel toggles TG6 follows a store change one frame later while shown, on the next display while closed +1 more |
| SP45 | the canvas starts shown (its first display fires no OnShow) | KILLED (692 / 1 / 50) | settings_spec: SettingsPanel registration RG2 registers one hidden anonymous canvas and lists it under AddOns, nothing else; settings_spec: SettingsPanel registration RG3 shows the canvas inside the panel's canvas, built once +49 more |
| SP46 | the category is never listed under AddOns (SET-001) | KILLED (688 / 2 / 42) | settings_spec: SettingsPanel registration RG1 registers through Init and touches Settings only at PLAYER_LOGIN; settings_spec: SettingsPanel registration RG2 registers one hidden anonymous canvas and lists it under AddOns, nothing else +42 more |
| SP47 | CategoryID is never kept | KILLED (730 / 1 / 1) | settings_spec: SettingsPanel registration RG2 registers one hidden anonymous canvas and lists it under AddOns, nothing else; settings_spec: SettingsPanel registration RG4 opens on our canvas through Settings.OpenToCategory(CategoryID()) |
| SP48 | no Guard.OnChange subscription (the status line goes stale) | KILLED (724 / 8 / 0) | settings_spec: SettingsPanel status line ST3 Paused: PvP match in Lifted Amber during a match, Active in white after; settings_spec: SettingsPanel status line ST4 names Encounter +6 more |
| SP49 | no Store.OnChange subscription (the count goes stale) | KILLED (727 / 3 / 2) | settings_spec: SettingsPanel toggles TG6 follows a store change one frame later while shown, on the next display while closed; settings_spec: SettingsPanel status line ST2 counts in the plural form and follows a deletion +3 more |
| SP50 | registers at file load instead of through Init | KILLED (722 / 9 / 1) | settings_spec: SettingsPanel registration RG1 registers through Init and touches Settings only at PLAYER_LOGIN; settings_spec: SettingsPanel registration RG5 a failed registration is contained: no category, no ID, no refresh work +8 more |
| SP51 | SetImportSource: a second source replaces the first | KILLED (731 / 1 / 0) | settings_spec: SettingsPanel import block IM2 takes one source with State and Start functions |
| SP52 | SetImportSource: a source without Start is taken | KILLED (731 / 1 / 0) | settings_spec: SettingsPanel import block IM2 takes one source with State and Start functions |
| SP53 | SetImportSource: a source set while shown waits for the next display | KILLED (731 / 1 / 0) | settings_spec: SettingsPanel import block IM7 a source set while shown appears one frame later |
| SP54 | SettingsPanel is not in the TOC | KILLED (730 / 1 / 1) | globals_spec: global hygiene creates only its named widgets while the settings panel registers, shows, toggles and refreshes; sanity_spec: the addon TOC reports no problems for the real addon tree |
| SP55 | RestrictionName: PvPMatch unnamed | KILLED (725 / 7 / 0) | settings_spec: SettingsPanel registration RG6 registers during a PvP match too, and shows Paused; settings_spec: SettingsPanel status line ST3 Paused: PvP match in Lifted Amber during a match, Active in white after +5 more |
| SP56 | RestrictionName: Map and Chat swapped | KILLED (730 / 2 / 0) | settings_spec: SettingsPanel status line ST4 names Map; format_spec: Format RestrictionName names each locking restriction Guard lists |
| SP57 | RestrictionName: translated once at load | KILLED (731 / 1 / 0) | format_spec: Format RestrictionName translates at call time |
| SP58 | RestrictionName: any other value echoed | KILLED (731 / 1 / 0) | format_spec: Format RestrictionName names nothing else, Combat included |
| SP59 | Settings fake: the canvas is never shown on display | KILLED (689 / 4 / 39) | ui_spec: API fakes Settings displays a listed canvas in its canvas and clears the last one; ui_spec: API fakes Settings reopening clears the canvas on display and refreshes every listed canvas, errors to the handler +41 more |
| SP60 | Settings fake: the canvas stays outside the panel | KILLED (727 / 5 / 0) | ui_spec: API fakes Settings displays a listed canvas in its canvas and clears the last one; ui_spec: API fakes Settings reopening clears the canvas on display and refreshes every listed canvas, errors to the handler +3 more |
| SP61 | Settings fake: the last canvas is not hidden | KILLED (728 / 4 / 0) | ui_spec: API fakes Settings displays a listed canvas in its canvas and clears the last one; ui_spec: API fakes Settings reopening clears the canvas on display and refreshes every listed canvas, errors to the handler +2 more |
| SP62 | Settings fake: the last canvas keeps its parent | KILLED (731 / 1 / 0) | ui_spec: API fakes Settings displays a listed canvas in its canvas and clears the last one |
| SP63 | Settings fake: display keeps old anchors | KILLED (731 / 1 / 0) | ui_spec: API fakes Settings displays a listed canvas in its canvas and clears the last one |
| SP64 | Settings fake: anchor points ignored | KILLED (731 / 1 / 0) | ui_spec: API fakes Settings displays a listed canvas in its canvas and clears the last one |
| SP65 | Settings fake: reopening keeps the canvas on display | KILLED (731 / 1 / 0) | ui_spec: API fakes Settings reopening clears the canvas on display and refreshes every listed canvas, errors to the handler |
| SP66 | Settings fake: open refreshes again when already open | KILLED (731 / 1 / 0) | ui_spec: API fakes Settings reopening clears the canvas on display and refreshes every listed canvas, errors to the handler |
| SP67 | Settings fake: OnRefresh errors escape the panel | KILLED (731 / 0 / 1) | ui_spec: API fakes Settings reopening clears the canvas on display and refreshes every listed canvas, errors to the handler |
| SP68 | Settings fake: select works on a closed panel | KILLED (731 / 1 / 0) | ui_spec: API fakes Settings refuses to display a category on a closed panel or one not listed |
| SP69 | Settings fake: OpenToCategory displays a category never listed | KILLED (731 / 0 / 1) | ui_spec: API fakes Settings opens nothing for an unregistered or unknown ID, and refuses a non-number |
| SP70 | Settings fake: OpenToCategory refuses a nil ID | KILLED (731 / 0 / 1) | ui_spec: API fakes Settings opens the panel without a category for a nil ID |
| SP71 | Settings fake: function arguments accepted | KILLED (731 / 1 / 0) | ui_spec: API fakes Settings returns the category and its canvas layout, and refuses a function argument |
| SP72 | Settings fake: canvas scripts unchecked at registration | KILLED (729 / 3 / 0) | strict_safe_spec: strict_safe Settings canvas OnRefresh raises for an unwrapped handler, naming where; strict_safe_spec: strict_safe Settings canvas OnCommit raises for an unwrapped handler, naming where +1 more |
| SP73 | Settings fake: canvas scripts unchecked when the panel calls them | KILLED (731 / 1 / 0) | strict_safe_spec: strict_safe Settings canvas OnRefresh (set late, when the panel opens) raises for an unwrapped handler, naming where |
| SP74 | UICheckButtonTemplate: Text has no $parentText name | KILLED (730 / 2 / 0) | ui_spec: ui fake client templates makes UICheckButtonTemplate 32x32 with $parentText (.Text and .text) on its right; globals_spec: global hygiene creates only its named widgets while the settings panel registers, shows, toggles and refreshes |
| SP75 | UICheckButtonTemplate: no .text alias | KILLED (731 / 1 / 0) | ui_spec: ui fake client templates makes UICheckButtonTemplate 32x32 with $parentText (.Text and .text) on its right |
| SP76 | UICheckButtonTemplate: no size | KILLED (731 / 1 / 0) | ui_spec: ui fake client templates makes UICheckButtonTemplate 32x32 with $parentText (.Text and .text) on its right |
| SP77 | UICheckButtonTemplate: Text not on the button's right | KILLED (731 / 1 / 0) | ui_spec: ui fake client templates makes UICheckButtonTemplate 32x32 with $parentText (.Text and .text) on its right |
| SP78 | a click wrapper takes the game's arguments (SAFE-009: a read before any lock check becomes possible) | KILLED (731 / 1 / 0) | static_spec: vet order SettingsPanel's Guard.Safe wrappers all take no parameters (SAFE-009) |
| SP79 | startImport asks the source before the lock check (SAFE-009 order) | KILLED (731 / 1 / 0) | static_spec: vet order startImport evaluates the lock check before anything else (SAFE-009) |
| SP80 | changed: no frame guard (SetImportSource from an earlier Init fn raises) | KILLED (731 / 0 / 1) | settings_spec: SettingsPanel import block IM11 takes a source before the panel registers (an earlier Init fn) and shows it then |
| SP81 | refreshImport: any tone shows Lifted Green | KILLED (731 / 1 / 0) | settings_spec: SettingsPanel import block IM4 a disabled state: the line in Warm Muted (any tone but positive), a click starts nothing |
| SP82 | the import description not in Warm Muted | KILLED (731 / 0 / 1) | settings_spec: SettingsPanel import block IM1 without a source: built hidden, the 210-wide button disabled, the reason line wraps |
| SP83 | the import description does not wrap | KILLED (731 / 1 / 0) | settings_spec: SettingsPanel import block IM1 without a source: built hidden, the 210-wide button disabled, the reason line wraps |
| SP84 | the status state in the gold label font (Gold Label White Body) | KILLED (731 / 1 / 0) | settings_spec: SettingsPanel status line ST1 reads Status Active · N notes: gold label, white Active, Warm Muted count |
| SP85 | layout: the import block 140 right of the centre, not 14 (DESIGN.md two columns 28 apart) | KILLED (811 / 1 / 0) | settings_spec: LY4 |
| SP86 | layout: the import block's right edge 160 from the canvas edge, not 16 | KILLED (811 / 1 / 0) | settings_spec: LY4 |
| SP87 | layout: the import block's top edge 6, not 62, down (no longer level with the toggles) | KILLED (811 / 1 / 0) | settings_spec: LY4 |
| SP88 | layout: the chat toggle 40 from the left edge, not 4 | KILLED (811 / 1 / 0) | settings_spec: LY2 |
| SP89 | layout: the chat toggle 6 down, not 62 (over the rule and title) | KILLED (810 / 2 / 0) | settings_spec: LY2, LY4 |
| SP90 | layout: the title 70 from the left edge, not 7 | KILLED (811 / 1 / 0) | settings_spec: LY1 |
| SP91 | layout: the title 2 down, not 22 | KILLED (811 / 1 / 0) | settings_spec: LY1 |
| SP92 | layout: the rule without the atlas's own size (useAtlasSize false) | KILLED (811 / 1 / 0) | settings_spec: LY1 |
| SP93 | layout: the rule 5 down, not 50 (through the title) | KILLED (811 / 1 / 0) | settings_spec: LY1 |
| SP94 | layout: the import block 15 high, not 150 | KILLED (811 / 1 / 0) | settings_spec: LY4 |
| SP95 | layout: the count touches the state (gap 0, not 10) | KILLED (811 / 1 / 0) | settings_spec: LY3 |
| SP96 | layout: the state touches the Status label (gap 0, not 10) | KILLED (811 / 1 / 0) | settings_spec: LY3 |
| SP97 | layout: the description anchored to the block's left, not its right (no wrap width) | KILLED (811 / 1 / 0) | settings_spec: LY5 |
| SP98 | layout: the description without a right edge (it no longer wraps inside the block) | KILLED (811 / 1 / 0) | settings_spec: LY5 |
| SP99 | layout: the Status label under the chat toggle (it overlaps the tooltip toggle) | KILLED (811 / 1 / 0) | settings_spec: LY3 |
| SP100 | layout: the Status label 60 right of the toggles, not 6 | KILLED (811 / 1 / 0) | settings_spec: LY3 |
| SP101 | layout: the Status label 80 below the toggles, not 8 | KILLED (811 / 1 / 0) | settings_spec: LY3 |
| SP102 | layout: the tooltip toggle 12 below the chat toggle (a gap on top of the touching boxes) | KILLED (811 / 1 / 0) | settings_spec: LY2 |
| SP103 | layout: the count in the gold label font | KILLED (811 / 1 / 0) | settings_spec: LY3 |
| SP104 | layout: the import button 40 high, not 22 | KILLED (811 / 1 / 0) | settings_spec: LY5 |
| SP105 | layout: the heading 30 from the block's left | KILLED (811 / 1 / 0) | settings_spec: LY5 |
| SP106 | layout: the description 40 under the heading, not 4 | KILLED (811 / 1 / 0) | settings_spec: LY5 |
| SP107 | layout: the import button 100 under the description, not 10 | KILLED (811 / 1 / 0) | settings_spec: LY5 |
| SP108 | layout: the reason line 60 under the button, not 6 | KILLED (811 / 1 / 0) | settings_spec: LY5 |
| SP109 | parenting: the check boxes created with no parent (orphans on the player's screen) | KILLED (810 / 2 / 0) | settings_spec: RG7, LY2 |
| SP110 | parenting: the import block created with no parent | KILLED (811 / 1 / 0) | settings_spec: RG7 |
| SP111 | parenting: the import button created under the canvas, not the block | KILLED (807 / 5 / 0) | settings_spec: RG7, LY4, LY5, IM1, IM7 |
| SP112 | parenting: every font string created on the canvas (the import texts show without a source) | KILLED (811 / 1 / 0) | settings_spec: LY5 |
| SP113 | parenting: the rule created on a throwaway frame | KILLED (810 / 2 / 0) | settings_spec: RG7, LY1 |
| SP114 | toggles: a click does nothing while the chat lock is on | KILLED (809 / 3 / 0) | settings_spec: TG10 (both restriction kinds), TG11 |
| SP115 | toggles: only the chat icons click does nothing while the chat lock is on | KILLED (809 / 3 / 0) | settings_spec: TG10 (both restriction kinds), TG11 |
| SP116 | toggles: only the tooltip notes click does nothing while the chat lock is on | KILLED (810 / 2 / 0) | settings_spec: TG10 (both restriction kinds) |
| SP117 | refresh: both boxes stay stale while the chat lock is on | KILLED (810 / 2 / 0) | settings_spec: TG12, TG13 |
| SP118 | refresh: the chat icons box stays stale while the chat lock is on | KILLED (811 / 1 / 0) | settings_spec: TG12 |
| SP119 | refresh: the tooltip notes box stays stale while the chat lock is on | KILLED (810 / 2 / 0) | settings_spec: TG12, TG13 |
| SP120 | build: a failed build is retried on the next display (duplicate title and rule) | KILLED (811 / 1 / 0) | settings_spec: CT5 |
| SP121 | build: refresh runs over a half-built panel (no ready check) | KILLED (811 / 1 / 1) | settings_spec: CT5 and the suite's guard-ring check |
| SP122 | fake: SetAtlas never takes the atlas size | KILLED (810 / 2 / 0) | ui_spec: HF39; settings_spec: LY1 |
| SP123 | fake: SetTexture keeps the atlas size flag | KILLED (811 / 1 / 0) | ui_spec: HF39 |

### Validation review, iteration 1 (the reviewers' fresh mutants)

The code-quality and test-quality reviewers ran their own mutants on a scratch copy and
found these SURVIVING. Each is decided here as a defect or only unpinned. The new specs
are LY1-LY5 (layout), RG7 (parenting), TG10-TG13 (the toggles while restricted) and CT5
(a partial build); the catalog ids are SP85-SP123.

What the toggles do while restricted (T14, T15): they work. `PRD-SET-REQ-003` has no
restriction exemption, and `PRD-SAFE-REQ-009` limits only what reads a value the game
passes (chat decoration, hover, unit tooltip notes, which already return first). A toggle
writes the player's own choice and reads nothing from the game, so it stays usable during
a match and the paused features obey it when the restriction ends. TG10-TG13 pin that.

| Reviewer mutant | Decision | Pinned by (catalog) |
| --- | --- | --- |
| code-quality: block anchor `TOP, 14, -62` to `140` | unpinned (DESIGN.md: two columns 28 apart) | LY4 (SP85) |
| code-quality: chat toggle `4, -62` to `40, -6` | unpinned | LY2 (SP88, SP89) |
| code-quality: title `7, -22` to `70, -22` | unpinned | LY1 (SP90, SP91) |
| code-quality: rule `useAtlasSize` true to false | unpinned; the fake dropped the argument, so it now records it (HF39) | LY1, HF39 (SP92, SP122, SP123) |
| code-quality: `block:SetHeight(150)` to `15` | unpinned (tuning, pinned anyway: the block must hold heading, wrapped text, button, reason) | LY4 (SP94) |
| code-quality: count gap 10 to 0 | unpinned | LY3 (SP95, SP96) |
| code-quality: about `RIGHT` anchor to `LEFT` | unpinned, functional (the paragraph no longer wraps in the block) | LY5 (SP97, SP98) |
| test-quality T01: check boxes created with a nil parent | unpinned (the code parents them); an orphan would draw without the panel | RG7 (SP109) |
| test-quality T02: import block created with a nil parent | unpinned, same | RG7, LY5 (SP110-SP112) |
| test-quality T14: `toggle` returns while locked | unpinned: decided above that the toggles work | TG10, TG11 (SP114-SP116) |
| test-quality T15: `refresh` skips the boxes while locked | unpinned, same | TG12, TG13 (SP117-SP119) |
| test-quality T03: Status label anchored under the chat box | unpinned, functional (overlaps the tooltip toggle) | LY3 (SP99) |
| test-quality T07: count in `GameFontNormalSmall` | unpinned | LY3 (SP103) |
| test-quality T08: about text loses its `RIGHT` anchor | unpinned, functional | LY5 (SP98) |
| test-quality T09 / T10 / T20 / T29-T31: button and block height, title, block, chat and state offsets | unpinned (DESIGN.md numbers) | LY1-LY5 (SP85-SP108) |
| security (minor): a build that fails partway is retried and stacks the title and rule, and `refresh` raises over the half-built panel | **a defect**, fixed test-first: CT5 failed (7 regions instead of 2, and `chat` nil in `refresh`) before the change; `started` is set before the build (never retried) and `refresh` returns until `ready` | CT5 (SP120, SP121) |

Not pinned on purpose: the title's and rule's pixel offsets and the block height are
DESIGN.md's own numbers, now written into LY1-LY5; the in-game checklist still judges how
they look. Left unfixed (minor, not in scope): the import line is not escaped, T04/T05
(non-function `Start`, non-table source), the fake's `OnCommit`/`OnDefault` gaps.

### Fresh probes (the executor's)

An ad hoc catalog run with TAP on the covering specs, falling back to the full suite when
those found nothing (so 0 failing means the full suite passed).

| Probe | Bug | After | Killed by |
| --- | --- | --- | --- |
| Q01 | the count's Warm Muted colour not set | KILLED (1 failing) | settings_spec: ST1 |
| Q02 | the import description's colour not set | SURVIVED | since killed by IM1 (catalog SP82) |
| Q03 | the "Import" heading text missing | KILLED (1 failing) | settings_spec: IM1 |
| Q04 | the "Status" label in the body font | KILLED (1 failing) | settings_spec: ST1 |
| Q05 | the status state in the gold label font | SURVIVED | since killed by ST1 (catalog SP84) |
| Q06 | no `Options_HorizontalDivider` atlas | SURVIVED (full suite) | first left to the in-game checklist; since pinned by LY1 (the rule's atlas, size flag and anchor; catalog SP92, SP93) |
| Q07 | the import button's text missing | KILLED (1 failing) | settings_spec: IM1 |
| Q08 | the reason line not stretched to the block's right | KILLED (1 failing) | settings_spec: IM1 |
| Q09 | no OnShow script | KILLED (52 failing) | settings_spec: RG2 and every display spec |
| Q10 | the reason line shows a non-string raw | KILLED (2 failing) | settings_spec: IM8, IM10 |
| Q11 | SetImportSource without the table check | KILLED (1 failing) | settings_spec: IM2 |
| Q12 | toggle writes `not Setting(name)` instead of `Setting(name) ~= true` | SURVIVED (full suite) | equivalent: Migrate makes both settings booleans and an unbound store refuses `SetSetting` either way |
| Q13 | `changed` without the `not frame` guard | SURVIVED | a defect: `SetImportSource` called from an Init fn that runs before the panel's (TASK-015's `Core/Import.lua` loads first) raised. Killed since by IM11 (catalog SP80); the code already had the guard |
| Q14 | askSource without the `false` fallback | SURVIVED (full suite) | equivalent: no result reads as disabled with an empty line, as `false` does |
| Q15 | any tone shows Lifted Green | SURVIVED | since killed by IM4, now with a "negative" tone (catalog SP81) |
| Q16 | the title text missing | KILLED (1 failing) | settings_spec: RG3 |
| Q17 | the canvas frame named | KILLED (6 failing) | settings_spec: RG2; globals_spec |
| Q18 | the count not pluralized | KILLED (4 failing) | settings_spec: ST2, ST9 |
| Q19 | "Active" as a literal, not through `L` | KILLED (1 failing) | locale_keys_spec: no user-visible literal outside L |
| Q20 | refreshImport hides the block when there is no source | SURVIVED (full suite) | equivalent: the block is built hidden and a source is never unset |
| Q21 | the import description does not wrap | SURVIVED | since killed by IM1 (catalog SP83) |
| Q22 | the checkbox label text missing | KILLED (1 failing) | settings_spec: TG8 |

The plan's harness case "flips a check button before its OnClick runs" passed at once: `fake.click` already
flipped a CheckButton before OnClick. It stays as a pin of that fact.

### Equivalent mutants (not in the catalog)

- `toggle`'s `Store.Setting(name) ~= true` written as `== false` or `not ...` (Q12): the settings are booleans after Migrate, and an unbound store refuses the write either way.
- `SetChecked(Store.Setting(x) == true)` written as `SetChecked(Store.Setting(x))`: SetChecked takes truthiness, so nil shows unchecked.
- askSource's `false` fallback dropped (Q14), and a no-source `block:Hide()` in refreshImport (Q20).
- A "not built" guard in `refresh`: was equivalent while a build could not fail. A build that fails partway (a contained Blizzard API error) makes it matter: SP121 (no `ready` check) and SP120 (a retried build) are killed by CT5.

### Limits

- Forever's `Blizzard_Settings_Shared` Lua is not in the local copy. Forever lists the same files (`ui-code-list.txt:3325-3348`) and documents the same `C_SettingsUtil` (`SettingsUtilDocumentation.lua:15-24`). The fake follows live 12.1.5; the in-game checklist covers Forever.
- The panel defines no `OnDefault`, so Blizzard's Defaults button leaves both boxes as they are. The owner may want it to reset both to on.
- `$parentText` under an anonymous parent is C-side. The check buttons are named, so it does not matter.

## Limits

- Lua 5.1 cannot trap `secret == true`, `if secret then` or a secret used as a table
  key (no `__eq` across types, raw truth tests). G04 and G39 are therefore killed by
  asserting the contract directly: every client value is passed to canaccessvalue
  before use (`fake.secretCalls.vetted`).
- The same limit applies to a comparison made before the vetting (`r ~= ""` ahead of
  `Guard.CanRead(r)`): no sentinel can trap it, so the vet-order rule
  (`rules.vetOrder`, static_spec) reads the source instead (NM80, NM81, CL24, CL26). The
  type-before-vetting orders are caught dynamically: the fake env's `type()` reports a
  secret's kind, so a secret number or boolean goes unvetted if `type()` runs first
  (NM78, NM79, CL25).
- G21 and G22 change no result, only the allocation path; they are killed by the
  zero-allocation measurement after a failure.

## Mutants added by TASK-022

The release tooling: `tools/check-release.sh` (RC), `tools/curseforge-upload.sh` (RU), the
release workflow `.github/workflows/release.yml` (RW), `tools/export-public.sh` (RE) and the
helpers its specs rely on (RH: `spec/helpers/shell.lua`, the stub curl of
`spec/helpers/curseforge.lua`, the workflow runner of `spec/helpers/workflow.lua`). They were
run with `tools/mutate.sh --catalog spec/mutants.lua ...` in six parallel groups, each with
its own copy and a passing baseline of 1804 tests (36 in a first run, the other 105 in a
second after the first was interrupted; both on de406f7). The summary is the full suite with
the mutant applied (successes / failures / errors, 0 pending). The killing tests were read
off a TAP run of the family's specs (RC: check_release + release_workflow; RU: curseforge_upload
+ release_workflow; RW: release_workflow; RE: export_public; RH: the harness spec of the
helper, plus curseforge_upload and release_workflow for the stub and the runner); "+N more"
counts the other failing tests of that run. The export spec's test names quote the words the
export refuses; they are written here as "(a private-looking word)", since this file ships in
the export and the export refuses itself otherwise.

| Mutant | Bug | After | Killed by |
| --- | --- | --- | --- |
| RC01 | two arguments accepted | KILLED (1847 / 1 / 0) | check_release_spec: tools/check-release.sh the tag exits 2 for two arguments |
| RC02 | a missing TOC is not reported | KILLED (1847 / 1 / 0) | check_release_spec: tools/check-release.sh the TOC fails without a TOC |
| RC03 | the last ## Version: line wins | KILLED (1847 / 1 / 0) | check_release_spec: tools/check-release.sh a release that is ready reads the first ## Version: line, trimmed, and accepts any spacing in the interface list |
| RC04 | trailing spaces kept in the TOC fields | KILLED (1847 / 1 / 0) | check_release_spec: tools/check-release.sh a release that is ready reads the first ## Version: line, trimmed, and accepts any spacing in the interface list |
| RC05 | a missing ## Version: line is not reported | KILLED (1846 / 2 / 0) | check_release_spec: tools/check-release.sh the TOC fails without a ## Version: line |
| RC06 | a missing ## Interface: line is not reported | KILLED (1847 / 1 / 0) | check_release_spec: tools/check-release.sh the TOC fails without an ## Interface: line |
| RC07 | the interface list is not checked | KILLED (1842 / 6 / 0) | check_release_spec: tools/check-release.sh the TOC fails for '## Interface: 12.1.5'; check_release_spec: tools/check-release.sh the TOC fails for '## Interface: 120105,' +2 more |
| RC08 | the interface check is not anchored at the end | KILLED (1844 / 4 / 0) | check_release_spec: tools/check-release.sh the TOC fails for '## Interface: 12.1.5'; check_release_spec: tools/check-release.sh the TOC fails for '## Interface: 120105,' +1 more |
| RC09 | the interface check is not anchored at the start | KILLED (1844 / 4 / 0) | check_release_spec: tools/check-release.sh the TOC fails for '## Interface: 12.1.5'; check_release_spec: tools/check-release.sh the TOC fails for '## Interface: 120105 16001' |
| RC10 | a tag without v is accepted | KILLED (1846 / 2 / 0) | check_release_spec: tools/check-release.sh the tag fails for 0.1.0 against TOC version 0.1.0, printing nothing on stdout; check_release_spec: tools/check-release.sh the tag fails for v against TOC version 0.1.0, printing nothing on stdout |
| RC11 | the tag v alone passes the form check | KILLED (1847 / 1 / 0) | check_release_spec: tools/check-release.sh the tag fails for v against TOC version 0.1.0, printing nothing on stdout |
| RC12 | the tag is not compared with the TOC version | KILLED (1844 / 4 / 0) | check_release_spec: tools/check-release.sh the tag fails for v0.2.0 against TOC version 0.1.0, printing nothing on stdout; check_release_spec: tools/check-release.sh the tag fails for v0.1 against TOC version 0.1.0, printing nothing on stdout +2 more |
| RC13 | a tag that prefixes the TOC version matches | KILLED (1847 / 1 / 0) | check_release_spec: tools/check-release.sh the tag fails for v0.1 against TOC version 0.1.0, printing nothing on stdout |
| RC14 | a missing CHANGELOG is not reported | KILLED (1847 / 1 / 0) | check_release_spec: tools/check-release.sh the CHANGELOG fails without a CHANGELOG |
| RC15 | a heading that starts with the version is its section (0.1.10 for 0.1.1) | KILLED (1844 / 4 / 0) | check_release_spec: tools/check-release.sh a release that is ready finds the section of a version that prefixes another heading (0.1.1, not 0.1.10); check_release_spec: tools/check-release.sh the CHANGELOG does not take '## 0.1.0.1' for the 0.1.0 section +2 more |
| RC16 | a bare ## <version> heading is not found | KILLED (1845 / 3 / 0) | check_release_spec: tools/check-release.sh a release that is ready finds a bare '## <version>' heading and stops at the next '## ' heading; check_release_spec: tools/check-release.sh the CHANGELOG ends the last section at the end of the file +1 more |
| RC17 | the section runs past the next ## heading | KILLED (1838 / 10 / 0) | check_release_spec: tools/check-release.sh a release that is ready prints the tag's CHANGELOG section for the matching tag; check_release_spec: tools/check-release.sh a release that is ready checks the TOC's own version without a tag +5 more |
| RC18 | the section stops at a ### subsection | KILLED (1839 / 9 / 0) | check_release_spec: tools/check-release.sh a release that is ready prints the tag's CHANGELOG section for the matching tag; check_release_spec: tools/check-release.sh a release that is ready checks the TOC's own version without a tag +4 more |
| RC19 | leading blank lines kept | KILLED (1837 / 11 / 0) | check_release_spec: tools/check-release.sh a release that is ready prints the tag's CHANGELOG section for the matching tag; check_release_spec: tools/check-release.sh a release that is ready checks the TOC's own version without a tag +6 more |
| RC20 | blank lines inside the section dropped | KILLED (1839 / 9 / 0) | check_release_spec: tools/check-release.sh a release that is ready prints the tag's CHANGELOG section for the matching tag; check_release_spec: tools/check-release.sh a release that is ready checks the TOC's own version without a tag +4 more |
| RC21 | a line of spaces counts as text | KILLED (1847 / 1 / 0) | check_release_spec: tools/check-release.sh the CHANGELOG fails for an empty section |
| RC22 | an empty section is accepted | KILLED (1839 / 9 / 0) | check_release_spec: tools/check-release.sh the CHANGELOG fails without a section for the version; check_release_spec: tools/check-release.sh the CHANGELOG does not take '## 0.1.0.1' for the 0.1.0 section +7 more |
| RC23 | the section goes to stderr | KILLED (1838 / 10 / 0) | check_release_spec: tools/check-release.sh a release that is ready prints the tag's CHANGELOG section for the matching tag; check_release_spec: tools/check-release.sh a release that is ready checks the TOC's own version without a tag +5 more |
| RC24 | messages go to stdout | KILLED (1824 / 24 / 0) | check_release_spec: tools/check-release.sh the tag fails for v0.2.0 against TOC version 0.1.0, printing nothing on stdout; check_release_spec: tools/check-release.sh the tag fails for v0.1 against TOC version 0.1.0, printing nothing on stdout +19 more |
| RC25 | the default addon dir is the repo root | KILLED (1838 / 10 / 0) | check_release_spec: tools/check-release.sh defaults reads PlayerCodex/PlayerCodex_Mainline.toc and CHANGELOG.md of its own repo; check_release_spec: tools/check-release.sh defaults passes the real TOC with a section for its version +8 more |
| RC26 | PC_CHANGELOG is ignored | KILLED (1831 / 17 / 0) | check_release_spec: tools/check-release.sh a release that is ready prints the tag's CHANGELOG section for the matching tag; check_release_spec: tools/check-release.sh a release that is ready checks the TOC's own version without a tag +12 more |
| RU01 | --help prints the key | KILLED (1841 / 7 / 0) | curseforge_upload_spec: tools/curseforge-upload.sh --help documents every variable and the defaults with --help, without the key or curl; curseforge_upload_spec: tools/curseforge-upload.sh --help documents every variable and the defaults with -h, without the key or curl +4 more |
| RU02 | --help goes to stderr with exit 2 | KILLED (1845 / 3 / 0) | curseforge_upload_spec: tools/curseforge-upload.sh --help documents every variable and the defaults with --help, without the key or curl; curseforge_upload_spec: tools/curseforge-upload.sh --help documents every variable and the defaults with -h, without the key or curl +1 more |
| RU03 | --help does not give the default project | KILLED (1846 / 2 / 0) | curseforge_upload_spec: tools/curseforge-upload.sh --help documents every variable and the defaults with --help, without the key or curl; curseforge_upload_spec: tools/curseforge-upload.sh --help documents every variable and the defaults with -h, without the key or curl |
| RU04 | extra arguments accepted | KILLED (1846 / 2 / 0) | curseforge_upload_spec: tools/curseforge-upload.sh usage exits 2 with the usage for arguments ''/var/folders/9c/1_5qql_153ndv2_vcgjznxm00000gn/T/tmp.4l9xfxPTcj/dist/PlayerCodex-0.1.0.zip' extra', calling nothing; curseforge_upload_spec: tools/curseforge-upload.sh usage exits 2 with the usage for arguments '--list-versions extra', calling nothing |
| RU05 | an unknown option is taken for a zip | KILLED (1847 / 1 / 0) | curseforge_upload_spec: tools/curseforge-upload.sh usage exits 2 with the usage for arguments '--list', calling nothing |
| RU06 | the key goes on curl's command line | KILLED (1807 / 41 / 0) | curseforge_upload_spec: tools/curseforge-upload.sh an upload posts the zip with beta, every game version id and the changelog as metadata; curseforge_upload_spec: tools/curseforge-upload.sh an upload sends the metadata with --form-string, so a ';' in the changelog arrives whole +25 more |
| RU07 | the wrong header name | KILLED (1845 / 3 / 0) | curseforge_upload_spec: tools/curseforge-upload.sh an upload hands the key to curl on stdin as the X-Api-Token header of both requests; curseforge_upload_spec: tools/curseforge-upload.sh --list-versions prints id and name, sorted by version, and uploads nothing |
| RU08 | the default project is another one | KILLED (1845 / 3 / 0) | curseforge_upload_spec: tools/curseforge-upload.sh an upload posts the zip with beta, every game version id and the changelog as metadata; curseforge_upload_spec: tools/curseforge-upload.sh an upload takes the defaults for empty variables (an unset repository variable) +1 more |
| RU09 | an empty CF_PROJECT_ID is not defaulted | KILLED (1844 / 4 / 0) | curseforge_upload_spec: tools/curseforge-upload.sh an upload takes the defaults for empty variables (an unset repository variable); release_workflow_spec: the release workflow a pushed tag checks, installs, builds and uploads the zip for every game version, as beta +2 more |
| RU10 | the project id is not checked | KILLED (1846 / 2 / 0) | curseforge_upload_spec: tools/curseforge-upload.sh refuses before any request a project id with a path; curseforge_upload_spec: tools/curseforge-upload.sh refuses before any request a project id that is a word |
| RU11 | the default release type is release | KILLED (1845 / 3 / 0) | curseforge_upload_spec: tools/curseforge-upload.sh an upload posts the zip with beta, every game version id and the changelog as metadata; curseforge_upload_spec: tools/curseforge-upload.sh an upload takes the defaults for empty variables (an unset repository variable) +1 more |
| RU12 | an empty CF_RELEASE_TYPE is not defaulted | KILLED (1844 / 4 / 0) | curseforge_upload_spec: tools/curseforge-upload.sh an upload takes the defaults for empty variables (an unset repository variable); release_workflow_spec: the release workflow a pushed tag checks, installs, builds and uploads the zip for every game version, as beta +2 more |
| RU13 | the release type is not checked | KILLED (1846 / 2 / 0) | curseforge_upload_spec: tools/curseforge-upload.sh refuses before any request a release type in capitals; curseforge_upload_spec: tools/curseforge-upload.sh refuses before any request an unknown release type |
| RU14 | a missing CF_GAME_VERSION is found only after a request | KILLED (1847 / 1 / 0) | curseforge_upload_spec: tools/curseforge-upload.sh refuses before any request an unset CF_GAME_VERSION |
| RU15 | a missing key is not reported | KILLED (1844 / 4 / 0) | curseforge_upload_spec: tools/curseforge-upload.sh refuses before any request an unset CF_API_KEY; curseforge_upload_spec: tools/curseforge-upload.sh refuses before any request an empty CF_API_KEY +1 more |
| RU16 | a missing zip is found only by curl | KILLED (1846 / 2 / 0) | curseforge_upload_spec: tools/curseforge-upload.sh refuses before any request a missing zip |
| RU17 | an HTTP error on the version list is not an error (no -f) | KILLED (1846 / 2 / 0) | curseforge_upload_spec: tools/curseforge-upload.sh an upload reads the game versions first, failing on an HTTP error (-f); curseforge_upload_spec: tools/curseforge-upload.sh refuses without uploading an HTTP error on the version list (a bad key) |
| RU18 | a failed version request is not reported | KILLED (1847 / 1 / 0) | curseforge_upload_spec: tools/curseforge-upload.sh refuses without uploading an HTTP error on the version list (a bad key) |
| RU19 | the version list is not checked to be a list | KILLED (1847 / 1 / 0) | curseforge_upload_spec: tools/curseforge-upload.sh refuses without uploading a version list that is not a JSON list |
| RU20 | the version list is not sorted | KILLED (1847 / 1 / 0) | curseforge_upload_spec: tools/curseforge-upload.sh --list-versions prints id and name, sorted by version, and uploads nothing |
| RU21 | the version list is sorted as text | KILLED (1847 / 1 / 0) | curseforge_upload_spec: tools/curseforge-upload.sh --list-versions prints id and name, sorted by version, and uploads nothing |
| RU22 | the version list prints names only | KILLED (1846 / 2 / 0) | curseforge_upload_spec: tools/curseforge-upload.sh --list-versions prints id and name, sorted by version, and uploads nothing; release_workflow_spec: the release workflow a manual run only lists the game versions with list_versions |
| RU23 | a name matches by prefix | KILLED (1847 / 1 / 0) | curseforge_upload_spec: tools/curseforge-upload.sh refuses without uploading a prefix of a version name |
| RU24 | ids are not accepted | KILLED (1847 / 1 / 0) | curseforge_upload_spec: tools/curseforge-upload.sh an upload takes ids as well as names, trims spaces and skips empty entries, in the given order |
| RU25 | a name listed twice is not refused | KILLED (1847 / 1 / 0) | curseforge_upload_spec: tools/curseforge-upload.sh refuses without uploading a name CurseForge lists twice |
| RU26 | an unknown game version is skipped | KILLED (1847 / 1 / 0) | curseforge_upload_spec: tools/curseforge-upload.sh refuses without uploading an unknown game version, listing the close matches |
| RU27 | close matches by major version without the dot (11.x and 12.x for 1.60.2) | KILLED (1847 / 1 / 0) | curseforge_upload_spec: tools/curseforge-upload.sh refuses without uploading an unknown Forever version, listing only the 1.x versions as close matches |
| RU28 | spaces around names are kept | KILLED (1844 / 4 / 0) | curseforge_upload_spec: tools/curseforge-upload.sh an upload takes ids as well as names, trims spaces and skips empty entries, in the given order; curseforge_upload_spec: tools/curseforge-upload.sh refuses without uploading a CF_GAME_VERSION of commas and spaces |
| RU29 | empty entries are looked up | KILLED (1845 / 3 / 0) | curseforge_upload_spec: tools/curseforge-upload.sh an upload takes ids as well as names, trims spaces and skips empty entries, in the given order; curseforge_upload_spec: tools/curseforge-upload.sh refuses without uploading a CF_GAME_VERSION of commas and spaces |
| RU30 | no game version at all is accepted | KILLED (1846 / 2 / 0) | curseforge_upload_spec: tools/curseforge-upload.sh refuses without uploading a CF_GAME_VERSION of commas and spaces |
| RU31 | only the last game version is sent | KILLED (1843 / 5 / 0) | curseforge_upload_spec: tools/curseforge-upload.sh an upload posts the zip with beta, every game version id and the changelog as metadata; curseforge_upload_spec: tools/curseforge-upload.sh an upload takes ids as well as names, trims spaces and skips empty entries, in the given order +2 more |
| RU32 | the release type is always beta | KILLED (1845 / 3 / 0) | curseforge_upload_spec: tools/curseforge-upload.sh an upload uses CF_PROJECT_ID, CF_RELEASE_TYPE and the default changelog when set or unset; curseforge_upload_spec: tools/curseforge-upload.sh an upload passes release through +1 more |
| RU33 | the changelog is plain text | KILLED (1847 / 1 / 0) | curseforge_upload_spec: tools/curseforge-upload.sh an upload posts the zip with beta, every game version id and the changelog as metadata |
| RU34 | the display name keeps .zip | KILLED (1844 / 4 / 0) | curseforge_upload_spec: tools/curseforge-upload.sh an upload posts the zip with beta, every game version id and the changelog as metadata; curseforge_upload_spec: tools/curseforge-upload.sh an upload uses CF_PROJECT_ID, CF_RELEASE_TYPE and the default changelog when set or unset +2 more |
| RU35 | an empty CF_CHANGELOG is not defaulted | KILLED (1847 / 1 / 0) | curseforge_upload_spec: tools/curseforge-upload.sh an upload takes the defaults for empty variables (an unset repository variable) |
| RU36 | the metadata is sent with -F (cut at ';') | KILLED (1840 / 0 / 8) | curseforge_upload_spec: tools/curseforge-upload.sh an upload posts the zip with beta, every game version id and the changelog as metadata; curseforge_upload_spec: tools/curseforge-upload.sh an upload sends the metadata with --form-string, so a ';' in the changelog arrives whole +5 more |
| RU37 | the file field has another name | KILLED (1846 / 2 / 0) | curseforge_upload_spec: tools/curseforge-upload.sh an upload posts the zip with beta, every game version id and the changelog as metadata; release_workflow_spec: the release workflow a pushed tag checks, installs, builds and uploads the zip for every game version, as beta |
| RU38 | the project id is ignored in the URL | KILLED (1846 / 2 / 0) | curseforge_upload_spec: tools/curseforge-upload.sh an upload uses CF_PROJECT_ID, CF_RELEASE_TYPE and the default changelog when set or unset; release_workflow_spec: the release workflow a pushed tag takes the project and release type from the repository variables |
| RU39 | an HTTP error is a success | KILLED (1843 / 5 / 0) | curseforge_upload_spec: tools/curseforge-upload.sh a failed upload exits 1 on HTTP 400, showing CurseForge's answer; curseforge_upload_spec: tools/curseforge-upload.sh a failed upload exits 1 on HTTP 500, showing CurseForge's answer |
| RU40 | a failed upload request is not named | KILLED (1847 / 1 / 0) | curseforge_upload_spec: tools/curseforge-upload.sh a failed upload exits 1 when CurseForge cannot be reached |
| RU41 | CurseForge's answer is not shown | KILLED (1841 / 7 / 0) | curseforge_upload_spec: tools/curseforge-upload.sh a failed upload exits 1 on HTTP 400, showing CurseForge's answer; curseforge_upload_spec: tools/curseforge-upload.sh a failed upload exits 1 on HTTP 500, showing CurseForge's answer |
| RU42 | the temp file stays | KILLED (1847 / 1 / 0) | curseforge_upload_spec: tools/curseforge-upload.sh a failed upload leaves no temp file behind |
| RU43 | another API host | KILLED (1809 / 39 / 0) | curseforge_upload_spec: tools/curseforge-upload.sh an upload posts the zip with beta, every game version id and the changelog as metadata; curseforge_upload_spec: tools/curseforge-upload.sh an upload sends the metadata with --form-string, so a ';' in the changelog arrives whole +24 more |
| RU44 | the file id is not reported | KILLED (1844 / 4 / 0) | curseforge_upload_spec: tools/curseforge-upload.sh an upload posts the zip with beta, every game version id and the changelog as metadata; curseforge_upload_spec: tools/curseforge-upload.sh an upload succeeds on any 2xx answer |
| RW01 | runs on every tag | KILLED (1847 / 1 / 0) | release_workflow_spec: the release workflow the file runs on v* tags and by hand, with list_versions (default true) and build_only (default false) |
| RW02 | list_versions defaults to false | KILLED (1847 / 1 / 0) | release_workflow_spec: the release workflow the file runs on v* tags and by hand, with list_versions (default true) and build_only (default false) |
| RW03 | build_only defaults to true | KILLED (1847 / 1 / 0) | release_workflow_spec: the release workflow the file runs on v* tags and by hand, with list_versions (default true) and build_only (default false) |
| RW04 | may write to the repository | KILLED (1847 / 1 / 0) | release_workflow_spec: the release workflow the file may only read the repository, and checks out without keeping the token |
| RW05 | checkout keeps the token | KILLED (1847 / 1 / 0) | release_workflow_spec: the release workflow the file may only read the repository, and checks out without keeping the token |
| RW06 | checkout by a moving tag | KILLED (1847 / 1 / 0) | release_workflow_spec: the release workflow the file may only read the repository, and checks out without keeping the token |
| RW07 | no pipefail (bash -e only) | KILLED (1847 / 1 / 0) | release_workflow_spec: the release workflow the file runs on ubuntu-latest with bash -eo pipefail |
| RW08 | lists versions on any manual run | KILLED (1845 / 3 / 0) | release_workflow_spec: the release workflow a manual run checks the TOC version's changelog, installs and builds with build_only, uploading nothing; release_workflow_spec: the release workflow a manual run fails a build_only run whose TOC version has no CHANGELOG section, before building +1 more |
| RW09 | lists versions on a manual run without list_versions | KILLED (1845 / 3 / 0) | release_workflow_spec: the release workflow a manual run checks the TOC version's changelog, installs and builds with build_only, uploading nothing; release_workflow_spec: the release workflow a manual run fails a build_only run whose TOC version has no CHANGELOG section, before building +1 more |
| RW10 | the check is skipped on a tag | KILLED (1845 / 3 / 0) | release_workflow_spec: the release workflow a pushed tag checks, installs, builds and uploads the zip for every game version, as beta; release_workflow_spec: the release workflow a pushed tag fails at the check, building and uploading nothing, when the tag differs from the TOC version +1 more |
| RW11 | the check ignores the tag | KILLED (1847 / 1 / 0) | release_workflow_spec: the release workflow a pushed tag fails at the check, building and uploading nothing, when the tag differs from the TOC version |
| RW12 | the check passes the tag on a manual run | KILLED (1845 / 3 / 0) | release_workflow_spec: the release workflow a pushed tag fails at the check, building and uploading nothing, when the tag differs from the TOC version; release_workflow_spec: the release workflow a manual run checks the TOC version's changelog, installs and builds with build_only, uploading nothing +1 more |
| RW13 | busted is not installed | KILLED (1847 / 1 / 0) | release_workflow_spec: the release workflow a pushed tag installs LuaJIT, LuaRocks, busted and the tools the suite and scripts use |
| RW14 | LuaJIT is not installed | KILLED (1847 / 1 / 0) | release_workflow_spec: the release workflow a pushed tag installs LuaJIT, LuaRocks, busted and the tools the suite and scripts use |
| RW15 | the build is skipped on a tag | KILLED (1842 / 6 / 0) | release_workflow_spec: the release workflow a pushed tag checks, installs, builds and uploads the zip for every game version, as beta; release_workflow_spec: the release workflow a pushed tag sends the tag's CHANGELOG section as the changelog +4 more |
| RW16 | uploads on a build_only run | KILLED (1846 / 2 / 0) | release_workflow_spec: the release workflow a manual run checks the TOC version's changelog, installs and builds with build_only, uploading nothing; release_workflow_spec: the release workflow the API key reaches only the steps that call CurseForge |
| RW17 | the key reaches every step (job env) | KILLED (1847 / 1 / 0) | release_workflow_spec: the release workflow the API key reaches only the steps that call CurseForge |
| RW18 | the upload step has no key | KILLED (1843 / 5 / 0) | release_workflow_spec: the release workflow a pushed tag checks, installs, builds and uploads the zip for every game version, as beta; release_workflow_spec: the release workflow a pushed tag sends the tag's CHANGELOG section as the changelog +3 more |
| RW19 | the game versions are not passed | KILLED (1844 / 4 / 0) | release_workflow_spec: the release workflow a pushed tag checks, installs, builds and uploads the zip for every game version, as beta; release_workflow_spec: the release workflow a pushed tag sends the tag's CHANGELOG section as the changelog +2 more |
| RW20 | the project variable is not passed | KILLED (1847 / 1 / 0) | release_workflow_spec: the release workflow a pushed tag takes the project and release type from the repository variables |
| RW21 | the release type variable is not passed | KILLED (1847 / 1 / 0) | release_workflow_spec: the release workflow a pushed tag takes the project and release type from the repository variables |
| RW22 | the changelog is not passed | KILLED (1847 / 1 / 0) | release_workflow_spec: the release workflow a pushed tag sends the tag's CHANGELOG section as the changelog |
| RW23 | uploads a zip named after the whole tag | KILLED (1844 / 4 / 0) | release_workflow_spec: the release workflow a pushed tag checks, installs, builds and uploads the zip for every game version, as beta; release_workflow_spec: the release workflow a pushed tag sends the tag's CHANGELOG section as the changelog +2 more |
| RW24 | the list step has no key | KILLED (1846 / 2 / 0) | release_workflow_spec: the release workflow a manual run only lists the game versions with list_versions; release_workflow_spec: the release workflow the API key reaches only the steps that call CurseForge |
| RW25 | the upload step puts the tag into the script text | KILLED (1842 / 1 / 5) | release_workflow_spec: the release workflow the file puts no ${{ }} into a run script: the tag reaches bash through env, never as script text |
| RW26 | the package index is not updated | KILLED (1847 / 1 / 0) | release_workflow_spec: the release workflow a pushed tag installs LuaJIT, LuaRocks, busted and the tools the suite and scripts use |
| RE01 | an empty target is not a usage error | KILLED (1847 / 1 / 0) | export_public_spec: tools/export-public.sh refuses (exit 2, nothing changed) no target or an empty one |
| RE02 | a relative target is taken from the repo root | KILLED (1847 / 1 / 0) | export_public_spec: tools/export-public.sh takes a relative target from the current directory and creates missing folders |
| RE03 | outside a repo is not reported | KILLED (1847 / 1 / 0) | export_public_spec: tools/export-public.sh refuses (exit 2, nothing changed) a run outside a git repository |
| RE04 | a file target is not named | KILLED (1847 / 1 / 0) | export_public_spec: tools/export-public.sh refuses (exit 2, nothing changed) a file |
| RE05 | the repo itself is a valid target | KILLED (1846 / 2 / 0) | export_public_spec: tools/export-public.sh refuses (exit 2, nothing changed) the repo itself; export_public_spec: tools/export-public.sh refuses (exit 2, nothing changed) a folder that holds the repo |
| RE06 | only the repo itself is refused, not a folder holding it | KILLED (1847 / 1 / 0) | export_public_spec: tools/export-public.sh refuses (exit 2, nothing changed) a folder that holds the repo |
| RE07 | a non-empty folder that is not a clone is accepted | KILLED (1846 / 2 / 0) | export_public_spec: tools/export-public.sh refuses (exit 2, nothing changed) a non-empty folder that is not a git clone |
| RE08 | the clone's .git is removed | KILLED (1847 / 1 / 0) | export_public_spec: tools/export-public.sh keeps the clone's .git and replaces everything else in it |
| RE09 | stale files stay | KILLED (1847 / 1 / 0) | export_public_spec: tools/export-public.sh keeps the clone's .git and replaces everything else in it |
| RE10 | the working tree is exported, not HEAD | KILLED (1846 / 2 / 0) | export_public_spec: tools/export-public.sh exports HEAD: not working-tree edits, not untracked files; export_public_spec: tools/export-public.sh keeps the clone's .git and replaces everything else in it |
| RE11 | specs/ is exported | KILLED (1846 / 2 / 0) | export_public_spec: tools/export-public.sh exports exactly the committed files, without the planning docs, design work and itself; export_public_spec: tools/export-public.sh private-looking text allows it in the files the export leaves out |
| RE12 | docs/superpowers is exported | KILLED (1847 / 1 / 0) | export_public_spec: tools/export-public.sh exports exactly the committed files, without the planning docs, design work and itself |
| RE13 | design/ is exported | KILLED (1847 / 1 / 0) | export_public_spec: tools/export-public.sh exports exactly the committed files, without the planning docs, design work and itself |
| RE14 | PRODUCT.md is exported | KILLED (1847 / 1 / 0) | export_public_spec: tools/export-public.sh exports exactly the committed files, without the planning docs, design work and itself |
| RE15 | .impeccable is exported | KILLED (1847 / 1 / 0) | export_public_spec: tools/export-public.sh exports exactly the committed files, without the planning docs, design work and itself |
| RE16 | .claude is exported | KILLED (1847 / 1 / 0) | export_public_spec: tools/export-public.sh exports exactly the committed files, without the planning docs, design work and itself |
| RE17 | the export script is exported | KILLED (1837 / 11 / 0) | export_public_spec: tools/export-public.sh exports exactly the committed files, without the planning docs, design work and itself; export_public_spec: tools/export-public.sh exports HEAD: not working-tree edits, not untracked files +4 more |
| RE18 | the export spec is exported | KILLED (1847 / 1 / 0) | export_public_spec: tools/export-public.sh exports exactly the committed files, without the planning docs, design work and itself |
| RE19 | private text is not checked | KILLED (1838 / 10 / 0) | export_public_spec: tools/export-public.sh private-looking text refuses (a private-looking word) in a kept file, naming it, and changes nothing; export_public_spec: tools/export-public.sh private-looking text refuses (a private-looking word) in a kept file, naming it, and changes nothing +4 more |
| RE20 | the private check is case-sensitive | KILLED (1846 / 2 / 0) | export_public_spec: tools/export-public.sh private-looking text refuses (a private-looking word) in a kept file, naming it, and changes nothing; export_public_spec: tools/export-public.sh private-looking text refuses (a private-looking word) in a kept file, naming it, and changes nothing |
| RE21 | the private check reads the repo, left-out files included | KILLED (1838 / 10 / 0) | export_public_spec: tools/export-public.sh exports exactly the committed files, without the planning docs, design work and itself; export_public_spec: tools/export-public.sh exports HEAD: not working-tree edits, not untracked files +4 more |
| RE22 | the private lines are not shown | KILLED (1839 / 9 / 0) | export_public_spec: tools/export-public.sh private-looking text refuses (a private-looking word) in a kept file, naming it, and changes nothing; export_public_spec: tools/export-public.sh private-looking text refuses (a private-looking word) in a kept file, naming it, and changes nothing +3 more |
| RE23 | the temp folder stays | KILLED (1847 / 1 / 0) | export_public_spec: tools/export-public.sh leaves no temp folder behind, exported or refused |
| RE24 | the clone's .git* files stay (a renamed workflow keeps running) | KILLED (1847 / 1 / 0) | export_public_spec: tools/export-public.sh keeps the clone's .git and replaces everything else in it |
| RH01 | shell.write checks os.execute's result again (0 on Homebrew's LuaJIT, true on Ubuntu's) | KILLED (1847 / 1 / 0) | shell_spec: os.execute is never checked for a result in specs or tools (0 or true, by LuaJIT build): use shell.run |
| RH02 | stub curl: -F keeps the text after ';' | KILLED (1846 / 2 / 0) | curseforge_stub_spec: the stub curl parses -H @-, --form-string and -F as curl does; curseforge_stub_spec: the stub curl cuts a -F value at ';' and keeps a --form-string value whole |
| RH03 | stub curl: -H @- does not read stdin | KILLED (1845 / 3 / 0) | curseforge_stub_spec: the stub curl parses -H @-, --form-string and -F as curl does; curseforge_upload_spec: tools/curseforge-upload.sh an upload hands the key to curl on stdin as the X-Api-Token header of both requests +1 more |
| RH04 | stub curl: -f is ignored | KILLED (1845 / 3 / 0) | curseforge_stub_spec: the stub curl answers the version list, and exits 22 for an HTTP error only with -f; curseforge_upload_spec: tools/curseforge-upload.sh refuses without uploading an HTTP error on the version list (a bad key) |
| RH05 | stub curl: unknown options are skipped | KILLED (1847 / 1 / 0) | curseforge_stub_spec: the stub curl refuses an unknown option, an unknown URL, a second URL and a missing -F file |
| RH06 | eval: strings compare with case | KILLED (1847 / 1 / 0) | workflow_spec: workflow.eval gives true for github.event_name == 'PUSH' |
| RH07 | eval: && always gives its right operand | KILLED (1846 / 2 / 0) | workflow_spec: workflow.eval gives false for github.event_name == 'workflow_dispatch' && inputs.list_versions; workflow_spec: workflow.eval gives  for '' && 'b' |
| RH08 | eval: \|\| gives a boolean | KILLED (1845 / 3 / 0) | workflow_spec: workflow.eval gives x for '' \|\| 'x' |
| RH09 | truthy: NaN is truthy | retired | the evaluator no longer reads numbers (TASK-022 review: it refuses them), so NaN cannot occur; see RH24 and RH25 |
| RH10 | eval: null is not 0 in a comparison | retired | `==` between anything but two strings is refused now; see RH24 |
| RH11 | run: steps after a failure still run | KILLED (1843 / 5 / 0) | workflow_spec: workflow.run runs the steps in order in the given directory and stops at the first failure; release_workflow_spec: the release workflow a pushed tag fails at the check, building and uploading nothing, when the tag differs from the TOC version +3 more |
| RH12 | run: the environment is inherited | KILLED (1847 / 1 / 0) | workflow_spec: workflow.run gives each step a clean environment: ctx.env, GITHUB_*, the job's env, then its own |
| RH13 | run: no pipefail under shell: bash | KILLED (1847 / 1 / 0) | workflow_spec: workflow.run runs bash -e by default and with pipefail under defaults.run.shell: bash |
| RH14 | run: the job's env is ignored | KILLED (1847 / 1 / 0) | workflow_spec: workflow.run gives each step a clean environment: ctx.env, GITHUB_*, the job's env, then its own |
| RH15 | fill: an unset secret is 'nil' | KILLED (1844 / 4 / 0) | workflow_spec: workflow.run gives each step a clean environment: ctx.env, GITHUB_*, the job's env, then its own; release_workflow_spec: the release workflow a pushed tag checks, installs, builds and uploads the zip for every game version, as beta +2 more |
| RH16 | parse: trailing blank lines kept in a \| block | KILLED (1845 / 3 / 0) | workflow_spec: workflow.parse reads mappings, lists, scalars, a flow list and literal blocks; workflow_spec: workflow.parse reads the sample as Ruby's YAML does +1 more |
| RH17 | parse: a trailing comment stays in a plain scalar | KILLED (1844 / 4 / 0) | workflow_spec: workflow.parse reads mappings, lists, scalars, a flow list and literal blocks; workflow_spec: workflow.parse reads the sample as Ruby's YAML does +2 more |
| RH18 | parse: '' is not a quote in a single-quoted scalar | retired | single-quoted scalars are refused now (the workflow has none); see RH26 |
| RH19 | parse: a duplicate key is allowed | KILLED (1847 / 1 / 0) | workflow_spec: workflow.parse refuses a duplicate key, naming the line |
| RH20 | parse: a \| block's indentation from its last line | KILLED (1845 / 3 / 0) | workflow_spec: workflow.parse reads mappings, lists, scalars, a flow list and literal blocks; workflow_spec: workflow.parse reads the sample as Ruby's YAML does +1 more |
| RH21 | fill: a boolean is not turned into text (gsub raises) | KILLED (1847 / 0 / 1) | workflow_spec: workflow.run fills in ${{ }} in an env value, a boolean as true |

141 / 141 killed on de406f7 (the first run). After the test-quality review below, the whole
catalog was run again on the final suite (1848 tests; RH09, RH10 and RH18 retired, 38 added):
176 / 176 killed, the "After" column of the table above being that run. B01-B13
(`tools/build.sh`) were rerun after the `shell.lua` fix and again after `shell.write` stopped
spawning a `mkdir` for an existing folder, since build_spec writes its fixtures through it:
13 / 13 killed both times.

### Test-quality review of TASK-022 (iteration 1)

A reviewer ran 63 fresh mutants of the three scripts, `release.yml` and the helpers against the
suite above: 29 killed, 34 survived, 4 of those equivalent. The 30 real survivors are in the
catalog now (28 as RC27-RC31, RU45-RU55, RW27, RE25-RE33, RH22, RH23, plus Y17 as RH28; Y14 went
with the code it mutated, see below), each first confirmed as BADPATCH-free against the changed
files and then killed by a new test. The summary is the full suite with the mutant applied
(successes / failures / errors, 0 pending), 4 `tools/mutate.sh` processes in parallel, baseline
1848 tests.

What the survivors turned out to be:

- Two of the three "defects" were test gaps in correct code. The script already refuses a 3xx
  answer (`2??)` only; RU51 is the mutant that accepts it) and the export already keeps the
  executable bit (`git archive | tar` and `cp -R` keep it; RE32 strips it), so there was nothing
  to fix. The fixes are the tests: HTTP 199, 301, 302 and 304 fail, 200, 201 and 299 succeed, and
  the export spec commits the scripts as 100755 and asserts `test -x` on the export. A new
  release_workflow_spec test asserts that every `tools/*.sh` the workflow runs by path is
  executable, and committed as 100755 where there is a `.git`.
- One real defect: `IFS=',' read -r -a wanted <<< "$CF_GAME_VERSION"` stops at the first
  newline, so `CF_GAME_VERSION=$'1.60.1,\n12.1.5'` silently uploaded for 1.60.1 only (found
  while writing the whitespace test for RU48). The white space is now dropped from the whole list
  before it is split (red first: `[17053]` instead of `[17053,16984,17314]`).
- One double that was not faithful: the stub curl printed its error text whatever `-s` and `-S`
  said, so RU46 (`-sS` to `-s` on the upload, which hides "curl: (7) Failed to connect") could not
  be told apart. The stub now shows an error unless `-s` is given without `-S` (red first in
  curseforge_stub_spec), and the upload spec asserts curl's own text reaches stderr.
- The key on another process's command line (W08, RU54): only curl is stubbed, so the spec now
  reads the script and pins the two places that expand `CF_API_KEY` (the emptiness check and the
  `printf` into curl's stdin). A new expansion, such as one passed to `jq --arg`, fails it.

| Reviewer's id | New id | Bug | After | Killed by |
| --- | --- | --- | --- | --- |
| V01 | RC27 | an interface list may start with an empty number (',120105') | KILLED (1847 / 1 / 0) | check_release_spec: tools/check-release.sh the TOC fails for '## Interface: ,120105' |
| V03 | RC28 | '##Version:' without a space is read | KILLED (1847 / 1 / 0) | check_release_spec: tools/check-release.sh the TOC does not read '##Version:' (as tools/build.sh does not) |
| V04 | RC29 | a second '## <version>' heading re-opens the section | KILLED (1847 / 1 / 0) | check_release_spec: tools/check-release.sh the CHANGELOG takes the first section of a version whose heading appears twice |
| V05 | RC30 | consecutive blank lines collapse to one | KILLED (1847 / 1 / 0) | check_release_spec: tools/check-release.sh the CHANGELOG keeps every blank line inside the section, and drops those around it |
| V06 | RC31 | a heading is found anywhere in a line | KILLED (1847 / 1 / 0) | check_release_spec: tools/check-release.sh the CHANGELOG starts a section at a heading, not at '## 0.1.0 ' inside a line of another section |
| V11 | RU45 | a folder is taken for the zip | KILLED (1847 / 1 / 0) | curseforge_upload_spec: tools/curseforge-upload.sh refuses before any request a folder as the zip |
| V12 | RU46 | the upload hides curl's own error text (-s, not -sS) | KILLED (1847 / 1 / 0) | curseforge_upload_spec: tools/curseforge-upload.sh a failed upload exits 1 when CurseForge cannot be reached (curl's own error text on stderr; the stub now hides it under -s, curseforge_stub_spec) |
| V13 | RU47 | the summary line says nothing | KILLED (1847 / 1 / 0) | curseforge_upload_spec: tools/curseforge-upload.sh an upload posts the zip with beta, every game version id and the changelog as metadata (the summary line) |
| W01 | RU48 | the game versions are trimmed of spaces only | KILLED (1847 / 1 / 0) | curseforge_upload_spec: tools/curseforge-upload.sh an upload drops tabs, CRs and newlines from the game versions, a newline after a comma included |
| W02 | RU49 | the close matches share major.minor, not just the major | KILLED (1847 / 1 / 0) | curseforge_upload_spec: tools/curseforge-upload.sh refuses without uploading an unknown game version, listing the close matches (every 12.x version) |
| W03 | RU50 | the close matches are cut at 3 | KILLED (1846 / 2 / 0) | curseforge_upload_spec: tools/curseforge-upload.sh refuses without uploading an unknown game version, listing at most 30 close matches (and the four 12.x versions) |
| W04 | RU51 | an HTTP 3xx answer counts as uploaded | KILLED (1845 / 3 / 0) | curseforge_upload_spec: tools/curseforge-upload.sh a failed upload exits 1 on HTTP 301 (302, 304, 199) |
| W05 | RU52 | a 2xx answer without an id prints 'null' | KILLED (1846 / 2 / 0) | curseforge_upload_spec: tools/curseforge-upload.sh an upload is done, without a file id, for an answer of {} (and {"id":null}) |
| W06 | RU53 | a 2xx answer that is not JSON fails the script after the upload | KILLED (1847 / 1 / 0) | curseforge_upload_spec: tools/curseforge-upload.sh an upload is done, without a file id, for an answer of not json |
| W08 | RU54 | the key is also on jq's command line | KILLED (1847 / 1 / 0) | curseforge_upload_spec: tools/curseforge-upload.sh the key in the script text is expanded only to check that it is set and to pipe it to curl's stdin |
| W09 | RU55 | the answer of a successful upload is not shown | KILLED (1847 / 1 / 0) | curseforge_upload_spec: tools/curseforge-upload.sh an upload posts the zip with beta, every game version id and the changelog as metadata (the answer on stdout) |
| Y01 | RW27 | apt-get install without -y (waits for an answer) | KILLED (1847 / 1 / 0) | release_workflow_spec: the release workflow a pushed tag installs LuaJIT, LuaRocks, busted and the tools the suite and scripts use |
| X01 | RE25 | an account folder is private only when it starts with a capital | KILLED (1847 / 1 / 0) | export_public_spec: tools/export-public.sh private-looking text refuses (an account folder starting with a digit, or a lowercase letter) in a kept file |
| X02 | RE26 | a WTF/Account/ placeholder is refused too | KILLED (1847 / 1 / 0) | export_public_spec: tools/export-public.sh private-looking text allows a WTF/Account/ placeholder: only an account's own name is private |
| X03 | RE27 | binary files are scanned for private text too | KILLED (1847 / 1 / 0) | export_public_spec: tools/export-public.sh private-looking text does not look into binary files (only TGA textures ship) |
| X04 | RE28 | only one private line is shown | KILLED (1847 / 1 / 0) | export_public_spec: tools/export-public.sh private-looking text lists at most 20 lines |
| X05 | RE29 | the temp prefix stays in the listed paths | KILLED (1839 / 9 / 0) | export_public_spec: tools/export-public.sh private-looking text refuses (a private-looking word) in a kept file, naming it (the path starts its line, from the repo root) |
| X06 | RE30 | a folder holding only dotfiles counts as empty (and is wiped) | KILLED (1847 / 1 / 0) | export_public_spec: tools/export-public.sh refuses (exit 2, nothing changed) a folder holding only dotfiles that is not a git clone |
| X07 | RE31 | a folder whose path starts like the repo's counts as holding it | KILLED (1847 / 1 / 0) | export_public_spec: tools/export-public.sh exports into an empty folder whose path starts like the repo's (rep next to repo) |
| X08 | RE32 | the exported files lose their executable bit | KILLED (1847 / 1 / 0) | export_public_spec: tools/export-public.sh keeps the executable bit of the scripts (the mirror's workflow runs them directly), and no other |
| X11 | RE33 | private text under a hidden folder is refused but not listed | KILLED (1847 / 1 / 0) | export_public_spec: tools/export-public.sh private-looking text finds it under a hidden folder, and lists it |
| Y19 | RH22 | stub curl: the status is printed without -w | KILLED (1847 / 1 / 0) | curseforge_stub_spec: the stub curl prints no status without -w, and records a literal -H value |
| Y21 | RH23 | stub curl: a literal -H value is not recorded | KILLED (1847 / 1 / 0) | curseforge_stub_spec: the stub curl prints no status without -w, and records a literal -H value |
| Y17 | RH28 | parse: 'null' is a valid plain scalar | KILLED (1847 / 1 / 0) | workflow_spec: workflow.parse refuses a null value, naming the line |

Decisions the reviewer asked to be pinned: a second `## <version>` heading does not re-open the
section (RC29); binary files are not scanned by the export (RE27: only TGA textures ship, and
their bytes are not text); a `WTF/Account/<placeholder>` is allowed, an account's own name is
not, whatever its first character (RE25, RE26).

#### The workflow runner, trimmed

The code simplifier found `spec/helpers/workflow.lua` supporting far more YAML and GitHub
expression syntax than `release.yml` uses. It now reads and evaluates what the workflow uses and
raises on everything else (a message that names the construct; a new construct in the workflow
fails its specs until it is added, with a spec of its own):

- YAML: block mappings, lists, plain and double-quoted scalars without backslashes, true/false,
  a flow list of one double-quoted item, `|` blocks, comments. Single-quoted scalars, escapes and
  longer flow lists are refused (they were about 40 lines, 3 "refuses" rows and RH18).
- Expressions: `'string'`, true, false, `github.event_name`, `github.ref_name`, `inputs.*`,
  `secrets.*`, `vars.*`, `==` (two strings only, without case), `&&`, `||` (each gives an
  operand; false, null and the empty string are falsy). Numbers, null, `!`, `!=`, parentheses,
  `${{ }}` around an `if:` and `==` between other types raise (about 70 lines, a dozen harness
  rows, RH09 and RH10 gone).
- `${{ }}` in a `run:` script raises (the values reach bash through env, which the workflow spec
  already asserted); the Ruby cross-check lives in one helper, `workflow.rubyDiff(path)`.

Retired with the code they mutated: RH09, RH10, RH18, and the reviewer's Y14 (`!` applied to the
raw value; `!` is refused now, which `refuses !inputs.build_only` pins). RH06 and RH08 were
re-pointed at the trimmed lines and RU28 at the new whole-list trim. New for the trimmed code:

| Mutant | Bug | After | Killed by |
| --- | --- | --- | --- |
| RH24 | eval: == between values that are not two strings is not refused | KILLED (1847 / 1 / 0) | workflow_spec: workflow.eval refuses == between values that are not two strings, since GitHub converts them |
| RH25 | truthy: the empty string is truthy | KILLED (1846 / 2 / 0) | workflow_spec: workflow.eval gives x for '' || 'x' |
| RH26 | parse: a single-quoted scalar is read as plain text | KILLED (1847 / 1 / 0) | workflow_spec: workflow.parse refuses a single-quoted scalar, naming the line |
| RH27 | parse: a backslash in a double-quoted scalar is kept | KILLED (1846 / 2 / 0) | workflow_spec: workflow.parse refuses a backslash in a double-quoted scalar, naming the line |
| RH29 | run: ${{ }} in a run script is not refused | KILLED (1847 / 1 / 0) | workflow_spec: workflow.run refuses ${{ }} in a run script: the values reach bash through env |
| RH30 | eval: only one || is read | KILLED (1847 / 0 / 1) | workflow_spec: workflow.eval gives x for false || false || 'x' |
| RH31 | eval: only one && is read | KILLED (1847 / 0 / 1) | workflow_spec: workflow.eval gives x for true && true && 'x' |
| RH32 | eval: an empty string literal runs on to the next quote | KILLED (1845 / 1 / 2) | workflow_spec: workflow.eval gives x for '' || 'x' |
| RH33 | parse: a flow list may hold a backslash | KILLED (1847 / 1 / 0) | workflow_spec: workflow.parse refuses a flow list item with a backslash, naming the line |

Every RW and RH mutant that survives the trim is killed again in the same run (below).

#### Equivalent mutants of the review (not in the catalog)

- X09: copies the script itself into the exported tree, and the loop that removes it runs
  after: the export is identical.
- Y04: the upload step reads the changelog without the tag; the check step before it already
  enforced the tag, and without a tag the script reads the TOC's own version, the same one.
- Y10: the list step's `if:` without the event test; `inputs` is empty on a push on GitHub, and
  in the runner, so `inputs.list_versions` is already falsy there.
- Y12: `dist/PlayerCodex-*.zip` for the exact zip name; there is one zip on a fresh runner, and
  build_spec covers the name contract.

#### Second review round: the runner's refusal guards

The reviewer's iteration-2 survivors N58, P01-P04 (finding 1): the refusal row for an
unsupported step key used `run: true`, which the reader parses as the YAML boolean, so the test
went green on `step.run:find` raising, not on the key whitelist. The rows now use a string run
and assert the message; rows were added for a job key, a shell other than bash and a second job.
Scoped run (workflow_spec and release_workflow_spec, 94 tests, baseline PASS):

| Mutant | Bug | After | Killed by |
| --- | --- | --- | --- |
| RH34 (N58) | run: a step key `shell` is accepted | KILLED (93 / 1 / 0) | workflow_spec: workflow.run stands in for actions/checkout and refuses other actions, keys and status functions |
| RH35 (P03) | run: a step key `continue-on-error` is accepted | KILLED (93 / 1 / 0) | workflow_spec: workflow.run stands in for actions/checkout and refuses other actions, keys and status functions |
| RH36 (P01) | run: a job key `services` is accepted | KILLED (93 / 1 / 0) | workflow_spec: workflow.run refuses a job key it does not model |
| RH37 (P02) | run: any defaults.run.shell is accepted | KILLED (93 / 1 / 0) | workflow_spec: workflow.run refuses a shell default other than bash |
| RH38 (P04) | run: a workflow with two jobs is accepted | KILLED (93 / 1 / 0) | workflow_spec: workflow.run refuses a workflow that does not have exactly one job |
| RH39 | run: defaults without a run mapping are accepted | KILLED (93 / 1 / 0) | workflow_spec: workflow.run refuses a shell default other than bash |

#### Suite time

`busted` before (HEAD, back to back on the same machine, two rounds): 38.0 s and 39.3 s for
1804 tests. After: 37.6 s and 38.5 s for 1848 tests, i.e. the 44 new tests cost what the
savings returned: the fixtures of release_workflow, curseforge_upload
and the stub spec are built once in `setup()` and copied (a `cp -R` per test instead of five
`mkdir`/`chmod`/`mktemp` processes); `shell.write` makes a folder only when it is missing; the
upload script trims the game versions with one `tr`, not one per name; Ruby is started once for
the whole run, not once per file. release_workflow_spec went from 3.5 s to 2.8 s with one more test; a mutant still pays the
whole suite, about 38 s.

### The CI runner's LuaJIT

`ubuntu-latest` is Ubuntu 26.04, whose `luajit` (openresty 2.1, built with
`LUAJIT_ENABLE_LUA52COMPAT`) returns `true, "exit", 0` from `os.execute`; Homebrew's returns
`0`. `shell.write` asserted `os.execute("mkdir -p ...") == 0`, so under the runner's LuaJIT
every spec that writes a file errored: 197 errors on main, and 1 failure + 293 errors on this
branch's exported tree in an `ubuntu:26.04` container with the workflow's install line. The
one-line fix uses `shell.run`, which echoes the exit code and so is the same on both builds;
the same container then gives 1782 / 0 / 0 / 3 pending (rsvg-convert, and the two Ruby
comparisons: the container has no Ruby, GitHub's runner does). RH01 puts the old check back;
`spec/harness/shell_spec.lua` kills it on macOS by reading the source (no Lua file under
`spec/` or `tools/` may use `os.execute`'s result), and on Linux every tool spec would too.

### Faithful doubles

- The stub curl handles exactly the options the script uses and refuses any other (exit 2),
  so a change in how the script calls curl shows up. Its parsing of `-H @-`, `--form-string`
  and `-F` is compared with the real curl's, read from `curl --libcurl -` on a `file:///` URL
  that does not exist (curl writes the C code it would run; no network): curl 8.7.1 here and
  8.18.0 in `ubuntu:26.04` both cut `-F 'cut={"changelog":"a; b"}'` to `{"changelog":"a`, which
  is why the metadata goes with `--form-string` (RU36).
- The workflow runner's YAML reader raises on anything outside the subset the workflow uses
  and is compared with Ruby's YAML (Psych) on the real workflow and on a sample covering every
  construct. Its expression evaluator follows GitHub's documented semantics for what the
  workflow uses (`&&`/`||` give an operand; false, null and "" are falsy; strings compare
  without case) and refuses the rest, `==` between non-strings included, instead of guessing.
  The job runner stops at the first failure, evaluates every `if:` (so a status function raises
  instead of being mis-simulated) and runs each `run:` step through `env -i bash` with GitHub's
  shell flags.
- The stub curl shows an error message unless `-s` is given without `-S`, as curl does.
- Every upload and workflow run carries a sentinel API key, asserted absent from stdout,
  stderr, curl's arguments and every step's output.

### Fresh probes of the plan's self-review

Applied in a copy, family specs run (scratch catalog, not in `spec/mutants.lua`):

| Probe | Result |
| --- | --- |
| check-release: `grep -Eq` → `grep -q` (BRE) | killed (29 tests: the real interface list no longer matches) |
| check-release: `field` without `head -n 1` | killed (reads the first ## Version: line, trimmed) |
| check-release: `fail` exits 2 | killed (23 tests) |
| upload: `-w '%{response_code}'` | killed (16 tests) |
| upload: no `-o "$response"` | killed (16 tests) |
| upload: close matches by `contains($p)` | killed (an unknown Forever version, listing only the 1.x versions) |
| upload: game version ids joined in reverse | killed (4 tests: the given order) |
| workflow: Install before Check | killed (has the six steps in order, and 5 more) |
| workflow: `tags: ["v[0-9]*"]` | killed (the YAML reader refuses the nested bracket at load; RF14 would catch an accepted one) |
| workflow.lua `literal`: `n < parentIndent` | killed (refuses an empty block) |
| workflow.lua: `GITHUB_REF_NAME` not set | killed (8 tests) |
| export: dotfiles not copied (`"$tmp"/*`) | killed (exports exactly the committed files) |
| export: target compared without `pwd -P` | killed (the repo itself; a folder that holds the repo) |
| export: repo root resolved with `pwd`, not `pwd -P` | equivalent, see below |
| check-release: `${1#v}` → `${1#?}` | equivalent, see below |

### Equivalent mutants (not in the catalog)

- check-release.sh: `print ""` vs `printf "\n"`; `${1#v}` → `${1#?}`: the `v?*` case before it
  guarantees the first character is `v`. (`exit` vs `on = 0; next` at the next `## ` heading
  is not equivalent: a repeated heading tells them apart, RC29.)
- curseforge-upload.sh: `2>&1` after the JSON-list check; `jq -cn` vs `jq -n` (pretty JSON is
  still valid metadata through `--form-string`); `cat <<'EOF'` vs `cat <<EOF` in `usage` (no `$`
  in it). (`-sS` vs `-s`, `head -n 30` and `|| true` were listed here and are not equivalent:
  RU46, RU50 and RU53 kill them.)
- release.yml: the `-qq` flags.
- export-public.sh: `${tmp:?}`; `pwd -P` on the repo root (`git rev-parse --show-toplevel`
  already gives the resolved path). (`head -n 20`, the `sed` prefix and `-I` were listed here and
  are not equivalent: RE28, RE29 and RE27 kill them.)
- workflow.lua: `table.sort(parts)` (the order of the `env -i` assignments); `--noprofile
  --norc` (with `env -i` and a script file they change nothing observable); `shell.rm(dir)`.
- curseforge.lua: `[ -r ` vs `[ -f ` in the stub's `-F @file`.

### Limits

- The runner proves the workflow's logic, not GitHub's machine. Package availability,
  preinstalled tools and the action's node runtime are covered by the `ubuntu:26.04` container
  rehearsal above and by TASK-023's `build_only` run on the mirror.
- The YAML reader is checked against Psych (YAML 1.1). GitHub reads YAML 1.2; the differences
  (`on`, `yes`, `no`, `off` as booleans) are named in the reader's comment, and the workflow
  avoids them.
- CurseForge's API is not exercised (no network). Its contract is LevelingAdvisor's working
  upload script, plus the `--form-string` fix that made its 0.2.0 upload go through.

Prototype triage (family specs only, 2026-11-29): 141 / 141 killed, after fixing RE23, RU42
(mktemp and TMPDIR on macOS), RH05 (CS5's option) and RH21 (a boolean in WH-R5).

## Mutants added by TASK-009

Slash (SL01-SL40, `PlayerCodex/Integrations/Slash.lua`, SL37 in the TOC) and the slash/print
fakes (SL50-SL66: `spec/helpers/apis.lua`, `spec/helpers/addon.lua`, `spec/helpers/ui.lua`).
SL41-SL49 are free. SL39 is an executor probe (P12 below) that first SURVIVED. SL40 is the
test-quality review's Q02 (the debug word as a suffix): the code was right and only unpinned;
it SURVIVED until SP3 (a name that ends in the word) was added, then KILLED.

How they were run: `MUTATE_SPECS="spec/addon/slash_spec.lua spec/harness/slash_dispatch_spec.lua
spec/harness/ui_spec.lua spec/harness/strict_safe_spec.lua spec/addon/init_spec.lua
spec/addon/globals_spec.lua spec/addon/purity_spec.lua spec/static_spec.lua spec/sanity_spec.lua
spec/addon/locale_keys_spec.lua spec/addon/chat_hover_spec.lua spec/addon/chatdecor_spec.lua
spec/harness/guard_ring_spec.lua spec/addon/guard_spec.lua" tools/mutate.sh --catalog
spec/mutants.lua ...` (baseline 706 / 0 / 0), with F04, F06, F08 and F10 in the same run because
the print and SlashCmdList fakes changed: 59 / 59 killed. SL39 ran scoped to the slash, globals,
static and locale-key specs (baseline 169): killed. The "Killed by" column comes from a TAP run of
the targeted specs with each mutant applied (the first two failing tests).

IN01-IN54 were rerun because every whole-TOC boot now registers Slash at login (scoped to init,
globals, purity, static, sanity, slash and store specs, baseline 500): 54 / 54 killed.

| Mutant | Bug | After (passed / failed / errors) | Killed by |
|---|---|---|---|
| SL01 | handle: msg is not vetted (SAFE-005) | KILLED (702 / 4 / 1) | slash_spec: Slash unreadable input vets a secret string msg first and prints the help (SC1); guard_ring: suite after_each +3 more |
| SL02 | handle: an unreadable msg gets silence, not the help | KILLED (702 / 4 / 0) | slash_spec: Slash unreadable input vets a secret string msg first and prints the help (SC1); slash_spec: Slash unreadable input vets a secret number msg first and prints the help (SC1) +2 more |
| SL03 | handle: the list opener is never called | KILLED (703 / 2 / 1) | slash_spec: Slash the list hook calls the opener with no argument, and the help lists the list line (LH2); slash_spec: Slash the list hook refuses an opener that is not a function and keeps the earlier one (LH3) +1 more |
| SL04 | handle: no argument goes down the name path | KILLED (703 / 2 / 1) | slash_spec: Slash the list hook calls the opener with no argument, and the help lists the list line (LH2); slash_spec: Slash the list hook refuses an opener that is not a function and keeps the earlier one (LH3) +1 more |
| SL05 | handle: the debug word is case-sensitive | KILLED (704 / 2 / 0) | slash_spec: Slash the debug word wins over a name in any case on forever (SP1); slash_spec: Slash the debug word wins over a name in any case on retail (SP1) |
| SL06 | handle: no debug subcommand | KILLED (681 / 24 / 1) | slash_spec: Slash registration registers at PLAYER_LOGIN through Init, not at file load (RG1); slash_spec: Slash registration is /charactercodex in enUS (RG3) +23 more |
| SL07 | handle: a name wins over the debug word | KILLED (681 / 24 / 1) | slash_spec: Slash registration registers at PLAYER_LOGIN through Init, not at file load (RG1); slash_spec: Slash registration is /charactercodex in enUS (RG3) +23 more |
| SL08 | openNote: text that keys to nothing gets the full-name line | KILLED (704 / 2 / 0) | slash_spec: Slash Retail prints the help for a name with a space (RT3); slash_spec: Slash the list hook calls the opener with no argument, and the help lists the list line (LH2) |
| SL09 | openNote: a name without a surname opens (CMD-004) | KILLED (699 / 6 / 1) | slash_spec: Slash Forever, no surname explains the full name and opens nothing for 'Thrall' (SU1); slash_spec: Slash Forever, no surname explains the full name and opens nothing for 'thrall' (SU1) +5 more |
| SL10 | openNote: the surname test inverted | KILLED (681 / 12 / 13) | slash_spec: Slash registration registers during a PvP match and opens a note there (RG4); slash_spec: Slash Forever names opens one note for every spelling of the full name (NV1) +23 more |
| SL11 | openNote: explains the full name, then opens anyway | KILLED (702 / 4 / 0) | slash_spec: Slash Forever, no surname explains the full name and opens nothing for 'Thrall' (SU1); slash_spec: Slash Forever, no surname explains the full name and opens nothing for 'thrall' (SU1) +2 more |
| SL12 | openNote: the typed name replaces an existing note's name | KILLED (704 / 2 / 0) | slash_spec: Slash Forever names keeps an existing note's stored name: no context (NV3); slash_spec: Slash through the note window saves the typed name on a new note and keeps a stored one (NW2) |
| SL13 | openNote: a new note gets no name | KILLED (701 / 4 / 1) | slash_spec: Slash Forever names heads a new note with the typed name (NV2); slash_spec: Slash Forever names trims a direct caller's text (NV5) +3 more |
| SL14 | openNote: a new note is headed by its key | KILLED (701 / 4 / 1) | slash_spec: Slash Forever names heads a new note with the typed name (NV2); slash_spec: Slash Forever names trims a direct caller's text (NV5) +3 more |
| SL15 | openNote: the window gets the typed text, not the key | KILLED (694 / 11 / 1) | slash_spec: Slash registration registers during a PvP match and opens a note there (RG4); slash_spec: Slash Forever names opens one note for every spelling of the full name (NV1) +10 more |
| SL16 | say: no addon prefix | KILLED (693 / 13 / 0) | slash_spec: Slash Forever, no surname explains the full name and opens nothing for 'Thrall' (SU1); slash_spec: Slash Forever, no surname explains the full name and opens nothing for 'thrall' (SU1) +11 more |
| SL17 | help: the list line without a list | KILLED (698 / 8 / 0) | slash_spec: Slash Retail prints the help for a name with a space (RT3); slash_spec: Slash the list hook prints the help for no argument while no list opener is set (LH1) +6 more |
| SL18 | help: the name line is missing | KILLED (697 / 9 / 0) | slash_spec: Slash Retail prints the help for a name with a space (RT3); slash_spec: Slash the list hook prints the help for no argument while no list opener is set (LH1) +7 more |
| SL19 | help: the debug word printed capitalised | KILLED (698 / 8 / 0) | slash_spec: Slash Retail prints the help for a name with a space (RT3); slash_spec: Slash the list hook prints the help for no argument while no list opener is set (LH1) +6 more |
| SL20 | report fallback: the errors not indented | KILLED (705 / 1 / 0) | slash_spec: Slash the debug report prints its title and the recorded errors when building it fails (DB7) |
| SL21 | report fallback: no title | KILLED (705 / 1 / 0) | slash_spec: Slash the debug report prints its title and the recorded errors when building it fails (DB7) |
| SL22 | the report is built outside its own Safe (a failure prints nothing) | KILLED (705 / 1 / 0) | slash_spec: Slash the debug report prints its title and the recorded errors when building it fails (DB7) |
| SL23 | report fallback: the recorded errors left out | KILLED (705 / 1 / 0) | slash_spec: Slash the debug report prints its title and the recorded errors when building it fails (DB7) |
| SL24 | printReport: only the title line | KILLED (697 / 9 / 0) | slash_spec: Slash the debug word wins over a name in any case on forever (SP1); slash_spec: Slash the debug word wins over a name in any case on retail (SP1) +7 more |
| SL25 | the handler is registered unwrapped (DR-005) | KILLED (646 / 38 / 135) | slash_spec: Slash registration registers at PLAYER_LOGIN through Init, not at file load (RG1); guard_ring: suite after_each +127 more |
| SL26 | registers at file load instead of through Init | KILLED (693 / 13 / 0) | slash_spec: Slash registration registers at PLAYER_LOGIN through Init, not at file load (RG1); slash_spec: Slash registration registers nothing on an unsupported client (RG5) +10 more |
| SL27 | the command is never named (no SLASH_PLAYERCODEX1) | KILLED (647 / 42 / 17) | slash_spec: Slash registration registers at PLAYER_LOGIN through Init, not at file load (RG1); slash_spec: Slash registration registers one Guard.Safe handler under one name and nothing else (RG2) +56 more |
| SL28 | another command word | KILLED (647 / 42 / 17) | slash_spec: Slash registration registers at PLAYER_LOGIN through Init, not at file load (RG1); slash_spec: Slash registration registers one Guard.Safe handler under one name and nothing else (RG2) +57 more |
| SL29 | not registered while chat is locked (SAFE-009) | KILLED (705 / 1 / 0) | slash_spec: Slash registration registers during a PvP match and opens a note there (RG4) |
| SL30 | the handler does nothing while chat is locked (SAFE-009) | KILLED (700 / 3 / 3) | slash_spec: Slash registration registers during a PvP match and opens a note there (RG4); slash_spec: Slash the debug report lists the PvPMatch state and the cached lock (DB2) +4 more |
| SL31 | the handler reads the edit box as msg | KILLED (653 / 37 / 16) | slash_spec: Slash registration registers at PLAYER_LOGIN through Init, not at file load (RG1); slash_spec: Slash registration is /charactercodex in enUS (RG3) +51 more |
| SL32 | SetListOpener takes anything | KILLED (705 / 1 / 0) | slash_spec: Slash the list hook refuses an opener that is not a function and keeps the earlier one (LH3) |
| SL33 | SetListOpener reports nothing | KILLED (704 / 2 / 0) | slash_spec: Slash the list hook calls the opener with no argument, and the help lists the list line (LH2); slash_spec: Slash the list hook refuses an opener that is not a function and keeps the earlier one (LH3) |
| SL34 | handle: a direct caller's text is not trimmed | KILLED (705 / 1 / 0) | slash_spec: Slash Forever names trims a direct caller's text (NV5) |
| SL35 | the prefix is not Blizzard Gold | KILLED (693 / 13 / 0) | slash_spec: Slash Forever, no surname explains the full name and opens nothing for 'Thrall' (SU1); slash_spec: Slash Forever, no surname explains the full name and opens nothing for 'thrall' (SU1) +11 more |
| SL36 | openNote: the stored note is looked up by the typed text | KILLED (704 / 2 / 0) | slash_spec: Slash Forever names keeps an existing note's stored name: no context (NV3); slash_spec: Slash through the note window saves the typed name on a new note and keeps a stored one (NW2) |
| SL37 | Slash is not in the TOC | KILLED (700 / 5 / 1) | globals_spec: global hygiene creates none while ChatDecor decorates sender names and system lines; globals_spec: global hygiene creates none while ChatHover shows and hides a note and a source registers +3 more |
| SL38 | the full-name explanation is not localized | KILLED (704 / 2 / 0) | slash_spec: Slash printing prints its replies through L and Locale.format (PR3); locale_keys_spec: Locale keys in the addon show no user-visible literal outside L / Locale.format / Locale.plural |
| SL39 | report fallback: only the newest recorded error | KILLED (168 / 1 / 0) | slash_spec: Slash the debug report prints every recorded error, oldest first, when building it fails (DB8) |
| SL40 | the debug word matches as a suffix | KILLED (248 / 1 / 0) | slash_spec: Slash the debug word is only the exact word: a name that ENDS in it is a name, retail Antidebug and forever Thrall Debug (SP3) |
| SL50 | slash import: only SLASH_<k>1 is read | KILLED (705 / 1 / 0) | slash_dispatch_spec: slash dispatch fake imports the list into the hash on a dispatch, aliases too, and wipes it (SD3) |
| SL51 | slash dispatch: the command is not upper-cased | KILLED (645 / 44 / 17) | slash_dispatch_spec: slash dispatch fake dispatches once its SLASH_ global names it, in any case (SD1); slash_dispatch_spec: slash dispatch fake hands msg without its surrounding whitespace, then the edit box (SD2) +59 more |
| SL52 | slash import: the tags are not upper-cased | KILLED (645 / 44 / 17) | slash_dispatch_spec: slash dispatch fake dispatches once its SLASH_ global names it, in any case (SD1); slash_dispatch_spec: slash dispatch fake hands msg without its surrounding whitespace, then the edit box (SD2) +59 more |
| SL53 | slash dispatch: msg is not trimmed | KILLED (705 / 1 / 0) | slash_dispatch_spec: slash dispatch fake hands msg without its surrounding whitespace, then the edit box (SD2) |
| SL54 | slash import: the list is not wiped | KILLED (704 / 2 / 0) | slash_dispatch_spec: slash dispatch fake imports the list into the hash on a dispatch, aliases too, and wipes it (SD3); slash_dispatch_spec: slash dispatch fake never sees a SLASH_ global set after its entry was imported, until the entry is set again (SD4) |
| SL55 | slash import: the entry does not move to the proxy | KILLED (703 / 3 / 0) | slash_dispatch_spec: slash dispatch fake imports the list into the hash on a dispatch, aliases too, and wipes it (SD3); slash_dispatch_spec: slash dispatch fake never sees a SLASH_ global set after its entry was imported, until the entry is set again (SD4) +1 more |
| SL56 | slash dispatch: the handler runs under pcall (securecall) | KILLED (705 / 1 / 0) | slash_dispatch_spec: slash dispatch fake sends a handler's error to the error handler, not to the caller (SD6) |
| SL57 | slash dispatch: a handler's error raises to the caller | KILLED (705 / 1 / 0) | slash_dispatch_spec: slash dispatch fake sends a handler's error to the error handler, not to the caller (SD6) |
| SL58 | slash dispatch: no import before the lookup | KILLED (645 / 44 / 17) | slash_dispatch_spec: slash dispatch fake dispatches once its SLASH_ global names it, in any case (SD1); slash_dispatch_spec: slash dispatch fake hands msg without its surrounding whitespace, then the edit box (SD2) +59 more |
| SL59 | SlashCmdList: strict_safe not checked | KILLED (699 / 7 / 0) | slash_dispatch_spec: slash dispatch fake refuses an unwrapped handler under strict_safe and stores a Guard.Safe one (SD8); strict_safe_spec: strict_safe SlashCmdList.PLAYERCODEX raises for an unwrapped handler, naming where +4 more |
| SL60 | slash dispatch: the client's help is not counted | KILLED (704 / 2 / 0) | slash_dispatch_spec: slash dispatch fake counts the client's help for an unknown command, and ignores text that is no command (SD5); slash_spec: Slash registration registers at PLAYER_LOGIN through Init, not at file load (RG1) |
| SL61 | slash dispatch: text without the slash is a command | KILLED (705 / 1 / 0) | slash_dispatch_spec: slash dispatch fake counts the client's help for an unknown command, and ignores text that is no command (SD5) |
| SL62 | slash dispatch: no edit box argument | KILLED (705 / 1 / 0) | slash_dispatch_spec: slash dispatch fake hands msg without its surrounding whitespace, then the edit box (SD2) |
| SL63 | print raises a failing handler's error | KILLED (705 / 1 / 0) | slash_dispatch_spec: slash dispatch fake print sends a failing handler's error to the error handler and raises nothing (SD10) |
| SL64 | print keeps only its first argument | KILLED (703 / 3 / 0) | slash_dispatch_spec: slash dispatch fake print joins tostring of every argument with a space and returns nothing (SD9); slash_dispatch_spec: slash dispatch fake print sends a failing handler's error to the error handler and raises nothing (SD10) +1 more |
| SL65 | the fake cannot read the addon's globals | KILLED (645 / 44 / 17) | slash_dispatch_spec: slash dispatch fake dispatches once its SLASH_ global names it, in any case (SD1); slash_dispatch_spec: slash dispatch fake hands msg without its surrounding whitespace, then the edit box (SD2) +59 more |
| SL66 | SlashCmdList: an imported entry no longer reads | KILLED (704 / 2 / 0) | slash_dispatch_spec: slash dispatch fake imports the list into the hash on a dispatch, aliases too, and wipes it (SD3); slash_dispatch_spec: slash dispatch fake never sees a SLASH_ global set after its entry was imported, until the entry is set again (SD4) |

### Probes (not in the catalog)

Run on the targeted specs, then on the whole suite when they survived there.

| Probe | Change | Result |
|---|---|---|
| P01 | the vet line drops `or type(msg) ~= "string"` | SURVIVED, equivalent: `Util.trim` gives nil for a non-string and every later branch ends in the help. Defence in depth |
| P02 | `Util.fold(text)` becomes `text:lower()` | SURVIVED, equivalent: the same for the ASCII word "debug" |
| P03 | (fake) no leading-whitespace strip before `strtrim` | SURVIVED, equivalent: `strtrim` strips " \t\r\n" anyway; only a leading \v or \f differs, which a chat edit box does not produce |
| P04 | `Guard.Safe(function(msg) handle(msg) end)` becomes `Guard.Safe(handle)` | SURVIVED, equivalent: `handle` ignores the edit box and the client ignores a return value |
| P05 | `Store.Get(key) == nil` becomes `not Store.Get(key)` | SURVIVED, equivalent: a note is a table or nil |
| P06 | `ns.NoteWindow` cached in a local at load (two sites, applied by hand) | KILLED: 33 slash_spec failures (UI files load after Integrations, so the local is nil) |
| P07 | `Guard.Safe(Guard.DebugReport, fallback)`, bound at load | KILLED by DB7 (assert_contained sees no entry) |
| P08 | the opener is called with `msg` | KILLED by LH2 (0 arguments) |
| P09 | the help prints before the opener runs | KILLED by LH2, LH4 |
| P10 | the full-name test before the nil test (`not full and key ~= nil`) | SURVIVED, equivalent: Names gives `false` for the second part whenever the key is nil |
| P11 | `SlashCmdList.PLAYERCODEX` set before `SLASH_PLAYERCODEX1` | SURVIVED, equivalent: both are set in the same synchronous call, so no import falls between them (ChatFrameUtil.lua:809-834 reads the name at the next dispatch). The order is a convention |
| P12 | the report fallback lists only the newest recorded error | SURVIVED, then KILLED by the new DB8 ("prints every recorded error, oldest first, when building it fails"); catalogued as SL39 |
| P13 | the prefix uses the literal "Player Codex" instead of `L["Player Codex"]` | KILLED by locale_keys_spec (a user-visible literal outside L) |
| P15 | the debug test reads the untrimmed `msg` | KILLED by NV5 |
| P16 | a new note is headed by `Names.Display(key)` | KILLED by NV2, NV5, RT1 |
| P17 | report lines go through the prefixed `say` | KILLED by RG1, RG3 and 23 more |
| P18 | help lines go through the prefixed `say` | KILLED by RT3, LH1 and 6 more |
| P19 | the full-name line echoes the typed text | KILLED by SU1 (the exact line) |
| P20 | the handler prints the help while chat is locked | KILLED by RG4, DB2, RS1, LH4, NW3 |
| P21 | `SetListOpener(nil)` is accepted (clears the opener) | KILLED by LH3 |

### Known limits

- The print fake (Blizzard_PrintHandler.lua:66-95, read from the Gethe/wow-ui-source `forever`
  and `live` branches; not in the local source copy) reports `tostring` of a secret as an error
  sent to the error handler. The real `tostring` of a secret may give a displayable secret string
  instead; the fake's stricter behaviour means a leak cannot pass silently.
- The slash dispatch fake does not model the secure commands checked first (`hash_SecureCmdList`),
  chat-type commands (`ChatTypeInfo`), emotes, or the edit box history and clear after a command.
## Mutants added by TASK-017

The Chattynator adapter (CY01-CY39, CY41, CY55-CY62, `PlayerCodex/Integrations/Compat/Chattynator.lua`),
its TOC line (CY40), the `C_AddOns` fake (CY42-CY44, CY54, `spec/helpers/apis.lua`), the
Chattynator fake (CY45-CY51, CY63, `spec/helpers/chattynator.lua`) and ChatHover's shared source
handlers (CY52/CY53, `PlayerCodex/Integrations/ChatHover.lua`: TASK-011's W4/W5 survivors). No
id collided with main. The plan's 53 are CY01-CY53; CY54 is the executor's (the fake refuses a
secret name, as `SecretArguments = "AllowedWhenUntainted"` does on the client) and CY55 comes
from fresh probe P07 (below). CY56-CY63 came out of the test-quality review (below).

Reconciled with main and with Chattynator's current release:
- **Chattynator re-read at CurseForge release 241** (2026-11-22, the latest; the plan read 235).
  `API.GetHyperlinkHandler()` (API/Main.lua:8-10), the hover `SetScript`s inside its
  `ADDON_LOADED` handler (Core/Initialize.lua:142-153, 245-250) and the
  `ChatFrameUtil.ProcessSenderNameFilters` call (Core/Messages.lua:950-951) are unchanged. 241
  shows its own tooltip for more link types (achievement, conduit, dungeonScore, instancelock,
  keystone, mawpower; player is still false), so the fake's `TOOLTIP_LINKS` follows 241 and
  CY47's anchor is the line's tail.
- TASK-016 is not merged: the activation stays self-contained in the adapter (plan §13, "if
  TASK-017 merges first"). No `Compat.Watch`, no `Guard.SetAdapterSource`.
- Main moved to TASK-007's merge while this ran; the branch was rebased onto it before the
  adapter was written. Suite: 2553 at the base, 2615 after (62 new tests).

How they ran: two parallel `tools/mutate.sh --catalog spec/mutants.lua` groups scoped with
`MUTATE_SPECS` to compat_chattynator, compat_glass, the chattynator harness, ui, static,
purity, globals, sanity, init and locale_keys specs (a 420-test baseline): 55 / 55 KILLED.
The SAFE-009 and minor-todo mutants (CY18, CY19, CY35, CY36, CY52, CY53) were rerun on the
whole suite (2615 tests): 6 / 6 KILLED. The apis.lua mutants of earlier tasks (F01-F03,
F08-F13, F15-F18, F20, F21, F30, F31, CH86, CH87, F72-F83, F86) were rerun after the
`C_AddOns` block was added, scoped to every harness and addon spec (2178 tests): 32 / 32 KILLED.
The killing tests were read off a TAP run of the scoped specs; "+N more" counts the other
failing or erroring tests of the mutate run.
After merging main (TASK-012's unit tooltip) into the branch, CY01-CY55 were rerun with the
same scope: 55 / 55 KILLED; the whole suite is 2681 tests.
The test-quality review then added three OL rows (IsAddOnLoaded that throws `true`, IsAddOnLoaded
that answers 1, a GetHyperlinkHandler that throws a table with `HookScript`) and CY56-CY59. Run
before the rows they survived (4 / 4 SURVIVED, scoped to compat_chattynator_spec); with them,
scoped to the compat_chattynator, compat_glass, chattynator harness, static, purity, globals, init
and chat_hover specs (281 tests): 4 / 4 KILLED.
The review's four minor survivors (T01 a HookScript that is `true`, T04 a global that is `true`,
T05 an API that is `true`, T17 the fake's leave event) are all missing specs, not defects: the
adapter's strict `type(...)` guards refuse each shape. They became three OL1 rows (the third
CASES field is what the game does to the global once it is made) and HF3's leave half, as CY60-CY63:
4 / 4 SURVIVED without the rows, 4 / 4 KILLED with them (284 tests). The whole suite is 2687 tests.

The SAFE-009 proof is LK1: with chat locked, the enter hook gets typed secret sentinels for all
eight script arguments; `Guard.CanRead`/`CanReadAll`, every `Names.*` function, `Store.Get` and
`ChatHover.Show` are spied and must see zero calls, the fake's `canaccessvalue`/`issecretvalue`
counters must not move, and every return must be `rawequal` to its argument. LK2 is the
unlocked positive control (it catches a load-time local copy of a module function).

CY52/CY53 close the `ChatHover.lua:108` minor todo (TASK-011 W4/W5): HV5 asserts that two
sources receive rawequal enter and leave handlers and that Chattynator's leave hook is that
same leave. The `ChatHover.lua:105` minor todo is recorded here and in compat-adapters.md: a
source whose install throws is contained by `RegisterSource` (one ring entry, CT4) and is not
retried, because ChatHover marks a source before it runs it.

| Mutant | Bug | After (scoped: successes / failures / errors) | Killed by |
| --- | --- | --- | --- |
| CY01 | Active: always true | KILLED (407 / 13 / 0) | compat_chattynator_spec: activation (COMPAT-005) registers no source without Chattynator, and exactly one when it loads later; compat_chattynator_spec: activation (COMPAT-005) hooks only once the client reports Chattynator loaded, not for its global alone +11 more |
| CY02 | loaded: C_AddOns is not checked for | KILLED (420 / 0 / 1) | OL3 "C_AddOns is missing" (the error is contained, so the empty-ring hook fails) |
| CY03 | loaded: asks for another addon name | KILLED (387 / 20 / 13) | compat_chattynator_spec: hover (COMPAT-002) shows the note tooltip for a noted player's link, owned by the line's message area, on forever; compat_chattynator_spec: hover (COMPAT-002) shows the note tooltip for a noted player's link, owned by the line's message area, on retail +31 more |
| CY04 | loaded: the answer is not vetted | KILLED (418 / 2 / 0) | compat_chattynator_spec: an old or rewritten Chattynator (COMPAT-004) vets IsAddOnLoaded's answer; static_spec: Chattynator adapter: loaded vets on before any other use |
| CY05 | hyperlinkFrame: the global is indexed whatever it is | KILLED (419 / 1 / 1) | compat_chattynator_spec: an old or rewritten Chattynator (COMPAT-004) hooks nothing, stops waiting and leaves one debug note for no global; the empty-ring hook (suite after_each) |
| CY06 | hyperlinkFrame: the API is indexed whatever it is | KILLED (418 / 2 / 2) | compat_chattynator_spec: an old or rewritten Chattynator (COMPAT-004) hooks nothing, stops waiting and leaves one debug note for no global; the empty-ring hook (suite after_each) +2 more |
| CY07 | hyperlinkFrame: GetHyperlinkHandler is called unprotected | KILLED (416 / 3 / 4) | compat_chattynator_spec: an old or rewritten Chattynator (COMPAT-004) hooks nothing, stops waiting and leaves one debug note for no global; the empty-ring hook (suite after_each) +5 more |
| CY08 | hyperlinkFrame: the frame is not vetted | KILLED (418 / 2 / 0) | compat_chattynator_spec: an old or rewritten Chattynator (COMPAT-004) vets the frame GetHyperlinkHandler returns; static_spec: Chattynator adapter: hyperlinkFrame vets frame before any other use |
| CY09 | hyperlinkFrame: a frame that is not a table is indexed | KILLED (419 / 1 / 1) | compat_chattynator_spec: an old or rewritten Chattynator (COMPAT-004) hooks nothing, stops waiting and leaves one debug note for a GetHyperlinkHandler that returns nil; the empty-ring hook (suite after_each) |
| CY10 | hyperlinkFrame: a frame without HookScript is taken | KILLED (419 / 1 / 1) | compat_chattynator_spec: an old or rewritten Chattynator (COMPAT-004) hooks nothing, stops waiting and leaves one debug note for a frame without HookScript; the empty-ring hook (suite after_each) |
| CY11 | ownerOf: the region is not vetted | KILLED (416 / 4 / 0) | compat_chattynator_spec: unreadable values (SAFE-005/006) vets a string region and owns the tooltip by the hyperlink frame; compat_chattynator_spec: unreadable values (SAFE-005/006) vets a number region and owns the tooltip by the hyperlink frame +2 more |
| CY12 | ownerOf: a region that is not a table is indexed | KILLED (419 / 1 / 1) | compat_chattynator_spec: hover (COMPAT-002) falls back to the hyperlink frame as owner when the region gives no frame; the empty-ring hook (suite after_each) |
| CY13 | ownerOf: GetParent is called whatever it is | KILLED (420 / 0 / 1) | HV4 (a region whose GetParent is not a function: contained error, the empty-ring hook fails) |
| CY14 | ownerOf: the font string itself owns the tooltip | KILLED (415 / 4 / 1) | compat_chattynator_spec: hover (COMPAT-002) shows the note tooltip for a noted player's link, owned by the line's message area, on forever; compat_chattynator_spec: hover (COMPAT-002) shows the note tooltip for a noted player's link, owned by the line's message area, on retail +3 more |
| CY15 | ownerOf: the parent is not vetted | KILLED (418 / 2 / 0) | compat_chattynator_spec: unreadable values (SAFE-005/006) vets the region's parent; static_spec: Chattynator adapter: ownerOf vets parent before any other use |
| CY16 | ownerOf: a parent that is not a frame owns the tooltip | KILLED (419 / 1 / 0) | compat_chattynator_spec: hover (COMPAT-002) falls back to the hyperlink frame as owner when the region gives no frame |
| CY17 | ownerOf: always the handler frame (no place on screen) | KILLED (418 / 2 / 0) | compat_chattynator_spec: hover (COMPAT-002) shows the note tooltip for a noted player's link, owned by the line's message area, on forever; compat_chattynator_spec: hover (COMPAT-002) shows the note tooltip for a noted player's link, owned by the line's message area, on retail |
| CY18 | enter: no lock check (SAFE-009) | KILLED (418 / 2 / 0) | compat_chattynator_spec: while chat is locked (SAFE-009) the enter hook reads none of its arguments and hands them back; static_spec: Chattynator adapter: local enter = Guard.Safe(function( starts with if Guard.IsChatLocked() then return frame, link, text, region, ... end (SAFE-009) |
| CY19 | enter: the region is read before the lock check (SAFE-009) | KILLED (418 / 2 / 0) | compat_chattynator_spec: while chat is locked (SAFE-009) the enter hook reads none of its arguments and hands them back; static_spec: Chattynator adapter: local enter = Guard.Safe(function( starts with if Guard.IsChatLocked() then return frame, link, text, region, ... end (SAFE-009) |
| CY20 | enter: returns nothing while locked | KILLED (418 / 2 / 0) | compat_chattynator_spec: while chat is locked (SAFE-009) the enter hook reads none of its arguments and hands them back; static_spec: Chattynator adapter: local enter = Guard.Safe(function( starts with if Guard.IsChatLocked() then return frame, link, text, region, ... end (SAFE-009) |
| CY21 | enter: returns nothing after a hover | KILLED (418 / 2 / 0) | compat_chattynator_spec: hover (COMPAT-002) the enter hook hands the script's arguments back unchanged; compat_chattynator_spec: containment (DR-005) contains a failing Store.Get during a hover and hands the arguments back |
| CY22 | enter: a failure returns nothing (no fallback) | KILLED (419 / 1 / 0) | compat_chattynator_spec: containment (DR-005) contains a failing lock check in the enter hook and hands the arguments back |
| CY23 | enter: the hyperlink frame owns the tooltip | KILLED (414 / 6 / 0) | compat_chattynator_spec: hover (COMPAT-002) shows the note tooltip for a noted player's link, owned by the line's message area, on forever; compat_chattynator_spec: hover (COMPAT-002) shows the note tooltip for a noted player's link, owned by the line's message area, on retail +4 more |
| CY24 | install: ChatHover's own enter handler is hooked (owner without a place) | KILLED (413 / 7 / 0) | compat_chattynator_spec: hover (COMPAT-002) shows the note tooltip for a noted player's link, owned by the line's message area, on forever; compat_chattynator_spec: hover (COMPAT-002) shows the note tooltip for a noted player's link, owned by the line's message area, on retail +5 more |
| CY25 | install: no leave hook | KILLED (417 / 3 / 0) | compat_chattynator_spec: hover (COMPAT-002) hides the note on leave, through ChatHover's own leave handler; compat_chattynator_spec: hover (COMPAT-002) hands every source the same enter and leave handlers, and hooks that leave as given +1 more |
| CY26 | install: SetScript replaces Chattynator's own enter script | KILLED (409 / 1 / 10) | compat_chattynator_spec: hover (COMPAT-002) shows nothing for an unnoted player and leaves Chattynator's item tooltip alone; compat_chattynator_spec: hover (COMPAT-002) falls back to the hyperlink frame as owner when the region gives no frame +9 more |
| CY27 | install: never marks the adapter active | KILLED (413 / 7 / 0) | compat_chattynator_spec: hover (COMPAT-002) shows the note tooltip for a noted player's link, owned by the line's message area, on forever; compat_chattynator_spec: hover (COMPAT-002) shows the note tooltip for a noted player's link, owned by the line's message area, on retail +5 more |
| CY28 | activate: activates again once active | KILLED (419 / 1 / 0) | compat_chattynator_spec: activation (COMPAT-005) registers no source without Chattynator, and exactly one when it loads later |
| CY29 | activate: hooks without Chattynator loaded (COMPAT-005) | KILLED (411 / 8 / 1) | compat_chattynator_spec: icons (COMPAT-003) adds no client call but C_AddOns.IsAddOnLoaded; compat_chattynator_spec: activation (COMPAT-005) registers no source without Chattynator, and exactly one when it loads later +7 more |
| CY30 | activate: stops waiting before Chattynator loads | KILLED (406 / 13 / 1) | compat_chattynator_spec: activation (COMPAT-005) registers no source without Chattynator, and exactly one when it loads later; compat_chattynator_spec: activation (COMPAT-005) stops listening for ADDON_LOADED once hooked +12 more |
| CY31 | activate: no debug note for a missing frame (COMPAT-004) | KILLED (414 / 6 / 0) | compat_chattynator_spec: an old or rewritten Chattynator (COMPAT-004) hooks nothing, stops waiting and leaves one debug note for no global; compat_chattynator_spec: an old or rewritten Chattynator (COMPAT-004) hooks nothing, stops waiting and leaves one debug note for a global without API +4 more |
| CY32 | activate: keeps waiting after a missing frame | KILLED (414 / 6 / 0) | compat_chattynator_spec: an old or rewritten Chattynator (COMPAT-004) hooks nothing, stops waiting and leaves one debug note for no global; compat_chattynator_spec: an old or rewritten Chattynator (COMPAT-004) hooks nothing, stops waiting and leaves one debug note for a global without API +4 more |
| CY33 | activate: no hover source is registered | KILLED (397 / 11 / 12) | compat_chattynator_spec: hover (COMPAT-002) shows the note tooltip for a noted player's link, owned by the line's message area, on forever; compat_chattynator_spec: hover (COMPAT-002) shows the note tooltip for a noted player's link, owned by the line's message area, on retail +21 more |
| CY34 | later: never stops waiting | KILLED (411 / 9 / 0) | compat_chattynator_spec: activation (COMPAT-005) stops listening for ADDON_LOADED once hooked; compat_chattynator_spec: an old or rewritten Chattynator (COMPAT-004) hooks nothing, stops waiting and leaves one debug note for no global +7 more |
| CY35 | onAddOnLoaded: hooks during the event, before Chattynator sets its scripts | KILLED (414 / 5 / 1) | compat_chattynator_spec: activation (COMPAT-005) registers no source without Chattynator, and exactly one when it loads later; compat_chattynator_spec: containment (DR-005) contains a failing C_Timer.After while waiting +4 more |
| CY36 | onAddOnLoaded: reads the event's addon name (SAFE-009 pin) | KILLED (419 / 1 / 0) | static_spec: Chattynator adapter: local onAddOnLoaded = Guard.Safe(function( starts with C_Timer.After(0, later) (SAFE-009) |
| CY37 | Init fn: waits even when Chattynator is already hooked | KILLED (418 / 2 / 0) | compat_chattynator_spec: activation (COMPAT-005) hooks at once when Chattynator loaded before login, with no waiting frame; static_spec: Chattynator adapter: ns.Init.Register("CompatChattynator", function( starts with if activate() then return end (SAFE-009) |
| CY38 | Init fn: waits for another event | KILLED (406 / 13 / 1) | compat_chattynator_spec: activation (COMPAT-005) registers no source without Chattynator, and exactly one when it loads later; compat_chattynator_spec: activation (COMPAT-005) stops listening for ADDON_LOADED once hooked +12 more |
| CY39 | never registers with Init | KILLED (383 / 23 / 14) | compat_chattynator_spec: hover (COMPAT-002) shows the note tooltip for a noted player's link, owned by the line's message area, on forever; compat_chattynator_spec: hover (COMPAT-002) shows the note tooltip for a noted player's link, owned by the line's message area, on retail +35 more |
| CY40 | the adapter is not in the TOC | KILLED (380 / 14 / 26) | compat_chattynator_spec: hover (COMPAT-002) shows the note tooltip for a noted player's link, owned by the line's message area, on forever; compat_chattynator_spec: hover (COMPAT-002) shows the note tooltip for a noted player's link, owned by the line's message area, on retail +38 more |
| CY41 | onAddOnLoaded: looks a second later, not on the next frame | KILLED (418 / 2 / 0) | compat_chattynator_spec: cost (NFR-008) looks once per ADDON_LOADED while waiting, never polls, and stops once hooked; static_spec: Chattynator adapter: local onAddOnLoaded = Guard.Safe(function( starts with C_Timer.After(0, later) (SAFE-009) |
| CY42 | C_AddOns fake: every addon is loaded | KILLED (411 / 8 / 1) | compat_chattynator_spec: activation (COMPAT-005) registers no source without Chattynator, and exactly one when it loads later; compat_chattynator_spec: activation (COMPAT-005) stops listening for ADDON_LOADED once hooked +7 more |
| CY43 | C_AddOns fake: one return value | KILLED (419 / 1 / 0) | chattynator harness: the C_AddOns fake reports fake.addons through both returns, records the call and refuses nil or a secret |
| CY44 | C_AddOns fake: accepts nil | KILLED (419 / 1 / 0) | chattynator harness: the C_AddOns fake reports fake.addons through both returns, records the call and refuses nil or a secret |
| CY45 | Chattynator fake: the hover hands no region | KILLED (416 / 4 / 0) | compat_chattynator_spec: hover (COMPAT-002) shows the note tooltip for a noted player's link, owned by the line's message area, on forever; compat_chattynator_spec: hover (COMPAT-002) shows the note tooltip for a noted player's link, owned by the line's message area, on retail +2 more |
| CY46 | Chattynator fake: initializing keeps an earlier hook (no SetScript) | KILLED (410 / 10 / 0) | compat_chattynator_spec: activation (COMPAT-005) registers no source without Chattynator, and exactly one when it loads later; compat_chattynator_spec: an old or rewritten Chattynator (COMPAT-004) hooks nothing, stops waiting and leaves one debug note for no global +8 more |
| CY47 | Chattynator fake: its own tooltip for player links | KILLED (410 / 10 / 0) | compat_chattynator_spec: hover (COMPAT-002) shows nothing for an unnoted player and leaves Chattynator's item tooltip alone; compat_chattynator_spec: activation (COMPAT-005) hooks at a login during a restriction, and shows the note once it ends (no reload) +8 more |
| CY48 | Chattynator fake: its leave hides nothing | KILLED (419 / 1 / 0) | chattynator harness: the Chattynator fake after load shows its own tooltip for an item link, none for a player link, and hides it on leave |
| CY49 | Chattynator fake: no Blizzard hover events before it initializes | KILLED (419 / 1 / 0) | chattynator harness: the Chattynator fake keeps ChatFrameTemplate's hover scripts until Chattynator initializes |
| CY50 | Chattynator fake: the line sits straight in the window | KILLED (417 / 3 / 0) | compat_chattynator_spec: hover (COMPAT-002) shows the note tooltip for a noted player's link, owned by the line's message area, on forever; compat_chattynator_spec: hover (COMPAT-002) shows the note tooltip for a noted player's link, owned by the line's message area, on retail +1 more |
| CY51 | Chattynator fake: modifiers are not recorded | KILLED (419 / 1 / 0) | chattynator harness: the Chattynator fake records modifiers and filters in order, and can come without an API |
| CY52 | RegisterSource: a fresh enter wrapper per source reads the link first (TASK-011 W4) | KILLED (419 / 1 / 0) | compat_chattynator_spec: hover (COMPAT-002) hands every source the same enter and leave handlers, and hooks that leave as given |
| CY53 | RegisterSource: a fresh leave wrapper per source reads an argument (TASK-011 W5) | KILLED (419 / 1 / 0) | compat_chattynator_spec: hover (COMPAT-002) hands every source the same enter and leave handlers, and hooks that leave as given |
| CY54 | C_AddOns fake: accepts a secret name (AllowedWhenUntainted) | KILLED (419 / 1 / 0) | chattynator harness: the C_AddOns fake reports fake.addons through both returns, records the call and refuses nil or a secret |
| CY55 | a frame is made at file load (probe P07) | KILLED (419 / 1 / 0) |  +1 more |
| CY56 | loaded: `ok` not checked (probe P12; a stub that throws true) | KILLED (280 / 1 / 0) | compat_chattynator_spec: an old or rewritten Chattynator (COMPAT-004) counts Chattynator as not loaded when IsAddOnLoaded throws true (OL3) |
| CY57 | loaded: any truthy answer counts as loaded (probe P14; a stub that answers 1) | KILLED (280 / 1 / 0) | compat_chattynator_spec: OL3 counts Chattynator as not loaded when IsAddOnLoaded answers 1, not a boolean |
| CY58 | hyperlinkFrame: pcall's `ok` not checked (probe P21; a handler that throws a frame-like table) | KILLED (280 / 1 / 0) | compat_chattynator_spec: OL1 hooks nothing, stops waiting and leaves one debug note for a GetHyperlinkHandler that throws a table with HookScript |
| CY59 | loaded: anything but false counts as loaded (a stub that answers 1) | KILLED (280 / 1 / 0) | compat_chattynator_spec: OL3 counts Chattynator as not loaded when IsAddOnLoaded answers 1, not a boolean |
| CY60 | hyperlinkFrame: a HookScript that is not a function is taken (only nil refused; review T01) | KILLED (283 / 1 / 1) | compat_chattynator_spec: OL1 hooks nothing, stops waiting and leaves one debug note for a frame whose HookScript is not a function (the mutant records a ring error when install runs, the empty-ring hook fails) |
| CY61 | hyperlinkFrame: any truthy global is indexed for its API (review T04) | KILLED (283 / 1 / 1) | compat_chattynator_spec: OL1 ... for a global that is not a table (indexing `true` raises in activate, no note) |
| CY62 | hyperlinkFrame: any truthy API is indexed for GetHyperlinkHandler (review T05) | KILLED (283 / 1 / 1) | compat_chattynator_spec: OL1 ... for an API that is not a table |
| CY63 | Chattynator fake: no Blizzard hover-leave event before it initializes (review T17) | KILLED (283 / 1 / 0) | chattynator harness: the Chattynator fake keeps ChatFrameTemplate's hover scripts until Chattynator initializes (HF3 now also leaves) |

### Fresh probes (the plan's and the executor's)

Applied as an ad hoc catalog, scoped like the catalog run; the four scoped survivors were rerun
on the whole suite. P01-P14 are the plan's (§8.5; P07 reworded), P15-P25 the executor's.

| Probe | Bug | Result | Killed by |
| --- | --- | --- | --- |
| P01 | loaded: takes IsAddOnLoaded's second return | KILLED (419 / 1 / 0) | compat_chattynator_spec: OL4 vets IsAddOnLoaded's answer (its stub has one return) |
| P04 | loaded: C_AddOns indexed whatever it is | KILLED (420 / 0 / 1) | OL3 "C_AddOns is missing" (contained error, the empty-ring hook) |
| P07 | a frame made at file load (an unused `CreateFrame` on the `listener` line) | SURVIVED first; now CY55, KILLED | init_spec's at-load group counts only frames with events. AV1 now also compares the widget count with and without the adapter |
| P10 | the listener runs `later` during the event (no deferral) | KILLED (416 / 3 / 1) | compat_chattynator_spec: AV3 registers no source without Chattynator, and exactly one when it loads later +3 more |
| P12 | loaded: `ok` not checked | SURVIVED (whole suite: 2615 / 0 / 0); first logged as equivalent, wrongly; now CY56, KILLED | a stub that does `error(true)` makes pcall return `false, true`, so `on == true` held. OL3 gains that stub |
| P14 | loaded: `on` instead of `on == true` | SURVIVED (whole suite: 2615 / 0 / 0); first logged as equivalent, wrongly; now CY57 (and CY59, the `~= false` variant), KILLED | a stub that answers 1 loaded the adapter in the mutants only. OL3 gains that stub |
| P15 | ownerOf: an unusable region owns the tooltip | KILLED (416 / 4 / 0) | compat_chattynator_spec: HV4 falls back to the hyperlink frame; SC2 +2 more |
| P16 | enter: link and text swapped | KILLED (404 / 12 / 4) | compat_chattynator_spec: HV1 on forever and retail +14 more |
| P18 | later: unregisters PLAYER_LOGIN instead | KILLED (411 / 9 / 0) | compat_chattynator_spec: AV4 stops listening for ADDON_LOADED once hooked; OL1 +7 more |
| P19 | the listener gets no OnEvent script | KILLED (406 / 13 / 1) | compat_chattynator_spec: AV3; AV4 +12 more |
| P21 | hyperlinkFrame: pcall's `ok` not checked | SURVIVED (whole suite: 2615 / 0 / 0); first logged as equivalent, wrongly; now CY58, KILLED | a GetHyperlinkHandler that does `error({ HookScript = function() end })` handed the mutant a garbage table to hook. OL1 gains that handler |
| P23 | enter: locked, drops the bounds (`...`) | KILLED (418 / 2 / 0) | compat_chattynator_spec: LK1; static_spec: the enter lockFirst row |
| P24 | activate: the frame is not kept for install | KILLED (398 / 11 / 39) | compat_chattynator_spec: HV1 on forever and retail +48 more |
| P25 | install: `active` set before the hooks | KILLED (419 / 1 / 0) | compat_chattynator_spec: CT4 contains a HookScript that refuses at login |

### Equivalent mutants (not in the catalog)

Only P13 and P0 are equivalent. P12, P14 and P21 were logged here at first: each is observable with
a one-line stub, so each is now a spec (OL1/OL3) and a catalog mutant (CY56-CY58).

- P13 (plan) the two `HookScript` lines and `showNote = enterScript` reordered: no hover can
  happen in between.
- P0 (plan prototype) a `type(get) ~= "function"` guard before `pcall(get)`: `pcall(false)` and
  `pcall(nil)` return false. Not in the code.

### Limits

- A Chattynator that `SetScript`s its hover scripts again after we hooked drops our hooks
  silently (D8).
- The owner's corner (`ANCHOR_TOPLEFT` on the message area), the hovered line's region and the
  client's per-frame event order are C-side; the in-game checklist
  (`docs/testing/in-game-checklist.md`) covers them.
- Glass (2.2.0) has no public hover hook: GS1-GS3 keep it adapter-free and documented.
## Mutants added by TASK-008

The menu entry (ME01-ME55, `PlayerCodex/Integrations/Menu.lua`; ME52 the TOC line) and the
fakes it relies on (ME60-ME76, and ME77-ME79 from the test review, `spec/helpers/apis.lua`: menu descriptions, the unit popup,
the render/hover/click dispatch, strict_safe on descriptions, and the TASK-008 block over
TASK-012's units: the logged-in `player`, `UnitNameUnmodified`, the `identityRestricted` /
`nameRestricted` flags). No id collided with main.
- TASK-012 merged first, with its own `fake.units`. The plan's units block was not added:
  TASK-008 extends TASK-012's block instead (a separate block at the end of `apis.install`
  that wraps `UnitName`, `UnitClass` and `UnitRace` for the restriction flags, adds
  `UnitNameUnmodified` and the default `player`). ME61, ME62, ME66 and ME72 are re-anchored to
  that code (ME66 now mutates TASK-012's guid comparison into a token comparison). ME73-ME76
  are new: the `UnitRace` flag, a nil result turned secret, a Retail realm on the player, and
  `UnitNameUnmodified` taking a secret argument.
- ME67 (the fake `UnitIsPlayer` accepting a secret) is not used: TASK-012's UT47 already
  removes the one refusal line every AllowedWhenUntainted unit API shares.
- TASK-007 is merged: the click goes to the real `NoteWindow.Open(key, context)`. The "real
  note window" spec (CK6) checks `PlayerCodexNoteWindow` is shown with the name and the
  details line the context gave.
- ME03, ME05, ME12 and ME13 die by the vet-order rows only (static_spec): Names, Store,
  NoteWindow and Format vet again, and Lua 5.1 cannot trap a raw compare of a secret
  (Limits). ME27, ME30 and ME32 also die by behaviour here (a secret detail must stay out).

ME77-ME79 are the test review's C01-C03 (iteration 1): the disabled entry was only ever opened
with the chat lock off, so a regression that showed only in a PvP match passed every spec.
`menu_spec` now drives the menu under an active PvPMatch restriction (an unnoted enabled entry,
the noted Edit Codex Note with its icon, the three hidden-name cases with the exact tooltip, and
the Forever surname-less case against Retail's realm-less unit). No defect in `Menu.lua`: the
specs passed on the existing code and the three mutants died. They ran in a separate group
(`MUTATE_SPECS` the menu, ui, strict_safe, static, purity, globals and init specs, a 599-test
baseline): 3 / 3 KILLED.

They ran in one `tools/mutate.sh --catalog spec/mutants.lua ...` group, scoped with
`MUTATE_SPECS` to the menu, ui, strict_safe, static, purity, globals, init, sanity,
locale_keys and tooltip specs (a 656-test baseline). Every one is KILLED, so no scoped survivor
needed a whole-suite rerun. The summary is that scope with the mutant applied (successes /
failures / errors). The killing test is the first failure of a TAP run of the specs that cover
the mutated file.

The family re-checks ran in a second group, scoped to the harness specs plus the init,
tooltip, chat_hover, chatdecor, client, globals, menu, note_window, dialogs and store specs (a
1352-test baseline): F01-F31, F39, F40 (the `ui.lua`/`apis.lua` fakes; F12 quotes the
ModifyMenu replay line, kept verbatim in the new Menu block) and UT47-UT51, UT57-UT61 (the
unit APIs the new block wraps): 43 / 43 killed. The "API fakes" harness group now loads no
addon file (`files = {}`), so the menu entry's 18 registrations stay out of the fake's own
counts.

| Mutant | Bug | After | Killed by |
| --- | --- | --- | --- |
| ME01 | the second name part from the other client's field | KILLED (651 / 5 / 0) | menu_spec (forever): what the entry shows is disabled with the hidden-name tooltip for a readable name with a secret second part |
| ME02 | Forever reads contextData.server too (a realm from RecentAllies) | KILLED (653 / 3 / 0) | menu_spec (forever): what the entry shows is disabled with the hidden-name tooltip for a readable name with a secret second part |
| ME03 | isMe: the player's second part is not vetted | KILLED (655 / 1 / 0) | static_spec: vet order isMe vets second with Guard.CanRead before any other use |
| ME04 | isMe: never the player (MENU-008 by name) | KILLED (652 / 4 / 0) | menu_spec (forever): where the name comes from adds nothing for the player's own character, by unit or by name |
| ME05 | Resolve: contextData is not vetted | KILLED (655 / 1 / 0) | static_spec: vet order MenuEntry.Resolve vets contextData with Guard.CanRead before any other use |
| ME06 | Resolve: a contextData that is not a table is indexed | KILLED (654 / 2 / 2) | menu_spec (forever): what the entry shows adds nothing for a contextData that is not a table |
| ME07 | Resolve: the unit token is not vetted | KILLED (653 / 3 / 2) | menu_spec (forever): what the entry shows never hands a secret unit token to a unit API |
| ME08 | Resolve: a unit that is not a string is used | KILLED (654 / 2 / 0) | menu_spec (forever): what the entry shows takes a unit that is not a string for no unit |
| ME09 | Resolve: UnitIsPlayer's answer is not vetted | KILLED (653 / 3 / 0) | menu_spec (forever): where the name comes from falls back to the menu's name when UnitIsPlayer is secret |
| ME10 | Resolve: an NPC gets an entry (MENU-001) | KILLED (654 / 2 / 0) | menu_spec (forever): where the name comes from adds nothing for an NPC or a unit the client does not know, whatever the menu's name |
| ME11 | Resolve: the player's own unit is not skipped (MENU-008) | KILLED (653 / 3 / 0) | menu_spec (forever): where the name comes from adds nothing for the player's own unit when its names are hidden (by unit) |
| ME12 | Resolve: UnitIsUnit's answer is not vetted | KILLED (655 / 1 / 0) | static_spec: vet order MenuEntry.Resolve vets me with Guard.CanRead before any other use |
| ME13 | Resolve: the unit's second part is not vetted | KILLED (655 / 1 / 0) | static_spec: vet order MenuEntry.Resolve vets second with Guard.CanRead before any other use |
| ME14 | Resolve: an unreadable unit name is kept, no fallback | KILLED (648 / 8 / 0) | menu_spec (forever): what the entry shows is disabled with the hidden-name tooltip when the unit's names are both hidden |
| ME15 | Resolve: the menu's name always wins over the unit (MENU-005) | KILLED (652 / 3 / 1) | menu_spec (forever): where the name comes from works in a battleground: the unit's name while the menu's own is secret (SAFE-009) |
| ME16 | Resolve: an unreadable menu name gets no disabled entry (MENU-006) | KILLED (646 / 10 / 0) | menu_spec (forever): what the entry shows is disabled, with the hidden-name tooltip, for a secret name and no unit |
| ME17 | Resolve: the menu's second part is not vetted | KILLED (653 / 3 / 0) | menu_spec (forever): what the entry shows is disabled with the hidden-name tooltip for a readable name with a secret second part |
| ME18 | Resolve: the menu's second part is ignored | KILLED (650 / 4 / 2) | menu_spec (forever): what the entry shows is disabled with the hidden-name tooltip for a readable name with a secret second part |
| ME19 | Resolve: a name with no key gets an entry | KILLED (654 / 2 / 0) | menu_spec (forever): what the entry shows adds nothing for a blank or non-text name |
| ME20 | Resolve: a Forever name without a surname is enabled (MENU-007) | KILLED (654 / 2 / 0) | menu_spec (forever): what the entry shows is disabled with the full-name tooltip for a name without a surname |
| ME21 | Resolve: the hidden-name tooltip for a surname-less name | KILLED (654 / 2 / 0) | menu_spec (forever): what the entry shows is disabled with the full-name tooltip for a name without a surname |
| ME22 | Resolve: every player counts as noted | KILLED (652 / 4 / 0) | menu_spec (forever): what the entry shows reads Codex Note for a player without a note: enabled, wrapped, no icon |
| ME23 | Resolve: always the neutral icon | KILLED (650 / 6 / 0) | menu_spec (forever): what the entry shows reads Codex Note for a player without a note: enabled, wrapped, no icon |
| ME24 | Resolve: the window gets the key as the name | KILLED (626 / 28 / 2) | menu_spec (forever): where the name comes from works in a battleground: the unit's name while the menu's own is secret (SAFE-009) |
| ME25 | Resolve: the unit is not kept for the click | KILLED (634 / 22 / 0) | menu_spec (forever): where the name comes from works in a battleground: the unit's name while the menu's own is secret (SAFE-009) |
| ME26 | details: a unit that is now someone else gives its details | KILLED (654 / 2 / 0) | menu_spec (forever): the click reads no details when the unit is someone else by the time of the click |
| ME27 | details: the class is not vetted | KILLED (651 / 1 / 4) | menu_spec (forever): where the name comes from works in a battleground: the unit's name while the menu's own is secret (SAFE-009) |
| ME28 | details: the localized class name instead of the file name | KILLED (638 / 18 / 0) | menu_spec (forever): the click opens the note window with the unit's class, race, level and guild, and closes the menu |
| ME29 | details: the race file name instead of the localized race | KILLED (654 / 2 / 0) | menu_spec (forever): the click leaves out a secret race and keeps the rest |
| ME30 | details: the level is not vetted | KILLED (653 / 1 / 2) | menu_spec (forever): the click leaves out a secret level and keeps the rest |
| ME31 | details: a throwing guild API is not contained | KILLED (653 / 2 / 3) | menu_spec (forever): the click leaves out a detail whose API throws (GetGuildInfo) and still opens the window |
| ME32 | details: the guild is not vetted | KILLED (653 / 1 / 2) | menu_spec (forever): the click leaves out a secret guild and keeps the rest |
| ME33 | click: no name for the window | KILLED (628 / 28 / 0) | menu_spec (forever): where the name comes from works in a battleground: the unit's name while the menu's own is secret (SAFE-009) |
| ME34 | click: the details are never captured (DATA-006) | KILLED (634 / 22 / 0) | menu_spec (forever): where the name comes from works in a battleground: the unit's name while the menu's own is secret (SAFE-009) |
| ME35 | click: the window opens on the display name | KILLED (644 / 12 / 0) | menu_spec (forever): where the name comes from works in a battleground: the unit's name while the menu's own is secret (SAFE-009) |
| ME36 | decorate: the icon at row size, not 13 | KILLED (652 / 4 / 0) | menu_spec (forever): what the entry shows reads Edit Codex Note with the 13-unit Negative icon before the label (target) |
| ME37 | decorate: the icon after the label | KILLED (652 / 4 / 0) | menu_spec (forever): what the entry shows reads Edit Codex Note with the 13-unit Positive icon before the label (party1) |
| ME38 | decorate: the label stays under the icon | KILLED (652 / 4 / 0) | menu_spec (forever): what the entry shows reads Edit Codex Note with the 13-unit Positive icon before the label (party1) |
| ME39 | the divider is added before resolving (a failure leaves it) | KILLED (532 / 124 / 0) | menu_spec (forever): after Blizzard's elements, which stay as they were adds a divider and the entry at the end of MENU_UNIT_TARGET |
| ME40 | no divider (MENU-001) | KILLED (546 / 110 / 0) | menu_spec (forever): after Blizzard's elements, which stay as they were adds a divider and the entry at the end of MENU_UNIT_TARGET |
| ME41 | the disabled entry is enabled | KILLED (646 / 10 / 0) | menu_spec (forever): what the entry shows is disabled, with the hidden-name tooltip, for a secret name and no unit |
| ME42 | the disabled entry has no tooltip | KILLED (648 / 8 / 0) | menu_spec (forever): what the entry shows is disabled, with the hidden-name tooltip, for a secret name and no unit |
| ME43 | the disabled entry gets the click | KILLED (653 / 3 / 0) | menu_spec (forever): what the entry shows is disabled, with the hidden-name tooltip, for a secret name and no unit |
| ME44 | the disabled entry is omitted (only its divider stays) | KILLED (646 / 10 / 0) | menu_spec (forever): what the entry shows is disabled, with the hidden-name tooltip, for a secret name and no unit |
| ME45 | every enabled entry gets the icon initializer | KILLED (654 / 2 / 0) | menu_spec (forever): what the entry shows reads Codex Note for a player without a note: enabled, wrapped, no icon |
| ME46 | a noted player's entry reads Codex Note (MENU-003) | KILLED (590 / 66 / 0) | menu_spec (forever): after Blizzard's elements, which stay as they were adds a divider and the entry at the end of MENU_UNIT_TARGET |
| ME47 | registers at file load instead of through Init | KILLED (646 / 10 / 0) | menu_spec (forever): registration registers through Init: one wrapped callback for each of the 18 tags at PLAYER_LOGIN |
| ME48 | the scoreboard tag is dropped | KILLED (652 / 4 / 0) | menu_spec (forever): registration registers through Init: one wrapped callback for each of the 18 tags at PLAYER_LOGIN |
| ME49 | the menu callback is registered unwrapped | KILLED (529 / 113 / 151) | menu_spec (forever): registration registers through Init: one wrapped callback for each of the 18 tags at PLAYER_LOGIN |
| ME50 | the click is not a Guard.Safe wrapper | KILLED (555 / 101 / 101) | menu_spec (forever): after Blizzard's elements, which stay as they were adds a divider and the entry at the end of MENU_UNIT_TARGET |
| ME51 | the icon initializer is not a Guard.Safe wrapper | KILLED (642 / 12 / 99) | guard_ring: suite after_each |
| ME52 | Menu is not in the TOC | KILLED (654 / 2 / 0) | globals_spec: global hygiene creates none while the menu entry is added, drawn, hovered and clicked (only the window's names) |
| ME53 | details: a throwing UnitLevel's message becomes the level | KILLED (654 / 2 / 0) | menu_spec (forever): the click leaves out a detail whose API throws (UnitLevel) and still opens the window |
| ME54 | click: the unit is asked even for a menu without one | KILLED (654 / 2 / 0) | menu_spec (forever): the click asks no unit API at the click of a menu without a unit |
| ME55 | Resolve: the click gets the unvetted unit token | KILLED (654 / 2 / 0) | menu_spec (forever): what the entry shows never hands a secret unit token to a unit API |
| ME60 | fake Insert: queued descriptions are not flushed | KILLED (652 / 4 / 0) | ui_spec: API fakes menu descriptions insert what is queued only with the next element, and drop it when cleared |
| ME61 | fake UnitName ignores the name restriction | KILLED (649 / 7 / 0) | ui_spec: API fakes units hide both name parts under nameRestricted, a missing one staying nil |
| ME62 | fake UnitNameUnmodified ignores the identity restriction | KILLED (649 / 7 / 0) | ui_spec: API fakes units hide identity under identityRestricted, while UnitName stays readable |
| ME63 | fake unit popup: Retail does not split Name-Realm | KILLED (655 / 1 / 0) | ui_spec: API fakes menu descriptions open a unit popup with each client's contextData |
| ME64 | fake Pick: a disabled element still responds | KILLED (655 / 1 / 0) | ui_spec: API fakes menu descriptions pick an enabled element through its responder, which closes the menu unless it answers |
| ME65 | fake CreateButton: the addon's callback is not checked (strict_safe) | KILLED (654 / 2 / 0) | strict_safe_spec: strict_safe description:CreateButton raises for an unwrapped handler, naming where |
| ME66 | fake UnitIsUnit compares tokens, not units | KILLED (652 / 4 / 0) | ui_spec: API fakes units tell whether two tokens name the same unit, secretly when either identity is |
| ME68 | fake render: the addon's initializers run before the text | KILLED (649 / 5 / 9) | ui_spec: API fakes menu descriptions draw a button: its text at LEFT, then its initializers, on a compositor frame |
| ME69 | fake: the generator's functions are checked as the addon's | KILLED (550 / 1 / 105) | strict_safe_spec: strict_safe does not flag the functions Blizzard's own menu generator hands over |
| ME70 | fake: the stock copy is taken after the callbacks | KILLED (548 / 108 / 0) | menu_spec (forever): after Blizzard's elements, which stay as they were adds a divider and the entry at the end of MENU_UNIT_TARGET |
| ME71 | fake title-and-text tooltip: the body line is lost | KILLED (647 / 9 / 0) | ui_spec: API fakes menu descriptions show a title-and-text tooltip on hover, disabled or not |
| ME72 | fake UnitClass ignores the identity restriction | KILLED (653 / 3 / 0) | ui_spec: API fakes units hide identity under identityRestricted, while UnitName stays readable |
| ME73 | fake UnitRace ignores the identity restriction | KILLED (653 / 3 / 0) | ui_spec: API fakes units hide identity under identityRestricted, while UnitName stays readable |
| ME74 | fake restriction: a nil result becomes a secret | KILLED (655 / 0 / 1) | ui_spec: API fakes units hide both name parts under nameRestricted, a missing one staying nil |
| ME75 | fake player: a realm on Retail (UnitName gives nil for the own realm) | KILLED (654 / 2 / 0) | ui_spec: API fakes units know the logged-in character as player: a surname on Forever, no realm on Retail |
| ME76 | fake UnitNameUnmodified accepts a secret from the addon | KILLED (655 / 1 / 0) | ui_spec: API fakes units answer UnitNameUnmodified as UnitName, and nothing for an unknown unit |
| ME77 | a disabled entry is omitted while the chat lock is on (MENU-006 in a match) | KILLED (592 / 7 / 0) | menu_spec (both clients): in a PvP match, with the chat lock on keeps the entry, disabled with the exact hidden-name tooltip (three cases), and, on Forever, the full-name case |
| ME78 | the reason is ignored while the chat lock is on: an enabled, unexplained entry | KILLED (592 / 7 / 0) | menu_spec (both clients): the same locked specs |
| ME79 | a Forever name without a surname gets no entry while the chat lock is on (MENU-007 in a match) | KILLED (598 / 1 / 0) | menu_spec (forever): in a PvP match, with the chat lock on keeps the entry, disabled with the full-name tooltip, for a name without a surname |

### Fresh probes (not in the catalog)

| Probe | Bug | Result |
| --- | --- | --- |
| PR1 | the icon-label gap 6 -> 4 | KILLED: "reads Edit Codex Note with the 13-unit ... icon" |
| PR2 | the disabled tooltip's title and text swapped | KILLED: "is disabled, with the hidden-name tooltip, ..." |
| PR3 | the icon path from a constant | KILLED: "reads Edit Codex Note with the 13-unit ... icon" |
| PR4 | `Store.Get` on the display name | KILLED: every noted-player spec (68 tests) |
| PR5 | the `entry == nil` check removed | KILLED: "adds nothing for a contextData that is not a table" and the empty-ring check |
| PR6 | the unit's type checked before the vet | KILLED: static_spec "MenuEntry.Resolve vets unit" |
| PR7 | `SetEnabled(nil)` for the disabled entry | KILLED: "is disabled, with the hidden-name tooltip, ..." |
| PR8 | a throwing `UnitRace` not contained | KILLED: "leaves out a detail whose API throws (UnitRace)" |
| PR9 | the click returns the window's result (the menu stays open) | KILLED: "opens the note window ... and closes the menu" |
| PR10 | the icon from `Icons.Path(key)` | KILLED: "reads Edit Codex Note with the 13-unit ... icon" |
| PR11 | `isMe` compares the display name | KILLED: "adds nothing for the player's own character, by unit or by name" |
| PR12 | the click's identity check drops the second part | KILLED (Forever): "works in a battleground ..." |
| PR13 | a disabled entry labelled Edit Codex Note | KILLED: "is disabled, with the hidden-name tooltip, ..." |
| FP1 | the fake unit popup writes `server` on Forever | KILLED: ui_spec "open a unit popup with each client's contextData" |
| FP2 | the fake restriction hides every result as a string | KILLED: ui_spec "hide identity under identityRestricted ..." |
| FP3 | the fake render never sets the frame's enabled state | KILLED: ui_spec "draw a button ..." |
| FP4 | Resolve reads `UnitNameUnmodified`, not `UnitName` (the owner's battleground flow) | KILLED: "works in a battleground: the unit's name while the menu's own is secret (SAFE-009)" |
| FP5 | the fake Pick closes on an Open response | KILLED: ui_spec "pick an enabled element ..." |

### Equivalent mutants (not in the catalog)

- `isPlayer ~= true` -> `not isPlayer` (P01): UnitIsPlayer returns a boolean
  (UnitDocumentation.lua:2271, `Type = "bool"`, Nilable false), and the value is vetted first.
- `if name == nil` -> `if not name` (P02): `name` is nil or a vetted value, never false
  (UnitName's first result is a cstring, and a dropped unit name is set to nil).
- `key == nil or isMe(key)` -> `isMe(key) or key == nil` (P05): `isMe(nil)` is false
  (`Names.FromParts` of the player's name is never nil once the realm is known).

### Limits

- Blizzard's `Insert` flushes what is still queued before our divider: a menu whose last
  section's entries are all hidden would show that section title above it. Stock menus end
  with Copy Character Name, so the queue is empty in practice; the spec "comes after a section
  title Blizzard left queued" pins the order, and the in-game checklist watches for it.
- The PvP scoreboard passes `unit = rowData.guid`: the entry appears there only if
  `UnitIsPlayer(guid)` answers for far players (Blizzard's own `UnitNameUnmodified(guid)` relies
  on it). In-game checklist.
- `UnitName` readable while `UnitNameUnmodified` is secret is the documented attribute split
  (`SecretWhenUnitNameIdentityRestricted` / `SecretWhenUnitIdentityRestricted`); a live
  battleground confirms it (in-game checklist).
- The fake's separator for a hyphenated name is the first hyphen (the client's constant is
  C-side); `SetWindow` and hierarchy desaturation are not modelled.

## Mutants added by TASK-016

The ElvUI and Prat adapters (`PlayerCodex/Integrations/Compat/ElvUI.lua`, `Prat.lua`), the Compat
core (`Compat.lua`), `ChatDecor.SenderIcon` (`ChatDecor.lua`), the Prat TOC line (CA45) and the
fake `C_Timer.After`'s callback check (CA48, `spec/helpers/ui.lua`). The specs are
`spec/addon/compat_spec.lua` with the chat addon fakes of `spec/helpers/chat_addons.lua`
(ElvUI 318769c, Prat 0cdc18a, CallbackHandler-1.0 / AceAddon-3.0 of Ace3 0111af4: facts only).
CA is a new prefix; no id collided with main.

Reconciled with main (TASK-017, TASK-009 and TASK-012 merged after the plan was written):
- **TASK-017 first.** Its `C_AddOns` fake is the one the plan described, so the plan's apis.lua
  hunks and harness case were skipped, and the plan's CA49 (`local on = true` in that fake) is
  CY42 already: not repeated. Chattynator keeps its own activation (plan D15; folding it into
  `Compat.Watch` is a minor_todos follow-up); `Compat.Active` lists it after Compat's own
  adapters (CA51, "Adapters: ElvUI, Chattynator"), and the `"Chattynator"` literal has a
  locale ALLOW entry (an addon name, printed as it is). TASK-017's whole-TOC AV4 and IC3 stay
  green with Compat's waiting frame and two extra `IsAddOnLoaded` calls in both of IC3's boots:
  no narrowing was needed.
- **TASK-009.** The debug report group drives the real `/charactercodex debug`
  (`fake.slashCommand`) on the whole TOC; globals_spec's new case expects `LOGIN`.
- `ChatDecor.SenderIcon`'s lock-first row joins ChatDecor's own `LOCK_FIRST` list; the
  ElvUI closure, Prat's `decorate` and its callback have a separate block.
- `chattynatorOn` was simplified to `c ~= nil and c.Active()` (its module is ours; the type
  checks only bred equivalent mutants, executor probes P14/P15). CA41 was re-anchored to the
  copy loop (the listing line now sits between it and `return out`).

How they ran: `tools/mutate.sh --catalog spec/mutants.lua`, scoped with `MUTATE_SPECS` to
compat, chatdecor, compat_chattynator, compat_glass, chat_hover, the chattynator and ui harness,
static, purity, globals, sanity, init and locale_keys specs (613 tests): CA01-CA50 50 / 50
KILLED; CA41 and CA51-CA57, after the last edits, scoped to 368-372 tests: 8 / 8 KILLED. The
SAFE-009 and TOC mutants CA01, CA19, CA20, CA37 and CA45 were rerun on the whole suite (2825
tests): 5 / 5 KILLED. The killing tests come from a TAP run of the scoped specs (first three).

CA58-CA66 were added after the validation review (test-quality-reviewer, iteration 1) found nine
survivors, all in the type guards that keep the adapters from raising when ElvUI, Prat or
`C_AddOns` changes shape (the reviewer's FE11, FE12, FE8, FE13, FE9, FE14, FR5, FR4 and FC9, each
a `type(x) ~= "table"` or `~= "function"` check weakened to `x == nil`). None was a defect: a
value of the wrong type was already contained by `Guard.Safe`, but it recorded a Guard error and
dropped the "adapter off: <missing>" note. The "a changed addon shape (COMPAT-004)" group in
compat_spec hands each piece a boolean, a string and a number in turn and asserts the one note
(or, for `C_AddOns`, the wait for ADDON_LOADED), no hook, an empty Guard ring and an empty
`env.errors`. RED: with compat_spec at its earlier version, CA58-CA66 all SURVIVED (621 tests);
with the group, 9 / 9 KILLED (648 tests). A string is no killer for the mutants that index the
value (`("x").field` reads nil), a boolean or a number is.

| Mutant | Bug | After | Killed by |
| --- | --- | --- | --- |
| CA01 | SenderIcon: the lock check moved below the first argument read (SAFE-009) | KILLED (610 / 3 / 0) | compat_spec LK: the adapter callbacks return before reading anything they are given; static_spec: ChatDecor.SenderIcon vets sender with Guard.CanRead before any other use; static_spec: ChatDecor.SenderIcon evaluates the lock check before any argument is touched (SAFE-009) |
| CA02 | SenderIcon: never paused (lock and setting ignored) | KILLED (607 / 5 / 1) | compat_spec activation: turns on during a restriction, and the icons come once it ends; compat_spec setting: chat icons off: no ElvUI icon, Prat lines plain; on again: back, no reload; compat_spec LK: the adapter callbacks return before reading anything they are given |
| CA03 | SenderIcon: the sender is not vetted | KILLED (611 / 2 / 1) | compat_spec ElvUI: returns nil for a secret value, vetted, with no error; ElvUI does not ask for one; the empty-ring hook; static_spec: ChatDecor.SenderIcon vets sender with Guard.CanRead before any other use |
| CA04 | SenderIcon: a sender that is no string is searched | KILLED (613 / 0 / 2) | the empty-ring hook |
| CA05 | SenderIcon: a GUID is looked up (two Store.Get per ElvUI line) | KILLED (612 / 1 / 0) | compat_spec ElvUI: answers nil, never "", to the GUID, so ElvUI asks again with the sender; one Store.Get |
| CA06 | SenderIcon: "" for nobody (ElvUI then never asks with the sender) | KILLED (612 / 1 / 0) | compat_spec ElvUI: CH receives one wrapped plugin icon function: the status icon of a noted sender (AC1) |
| CA07 | SenderIcon: keyed as link data, not as a sender | KILLED (604 / 9 / 0) | compat_spec activation: turns on during a restriction, and the icons come once it ends; compat_spec ElvUI: CH receives one wrapped plugin icon function: the status icon of a noted sender (AC1); compat_spec ElvUI: one icon on ElvUI's line, before the player link; ElvUI never runs the sender filter |
| CA08 | SenderIcon: a fixed-size icon, not the chat font height | KILLED (604 / 9 / 0) | compat_spec activation: turns on during a restriction, and the icons come once it ends; compat_spec ElvUI: CH receives one wrapped plugin icon function: the status icon of a noted sender (AC1); compat_spec ElvUI: one icon on ElvUI's line, before the player link; ElvUI never runs the sender filter |
| CA09 | GUID: any sender whose name starts with Player is taken for a GUID | KILLED (612 / 1 / 0) | compat_spec ElvUI: a noted name that starts like a GUID still gets its icon |
| CA10 | the icon function is handed over unwrapped | KILLED (612 / 1 / 0) | compat_spec ElvUI: CH receives one wrapped plugin icon function: the status icon of a noted sender (AC1) |
| CA11 | the chat module flag is ignored (COMPAT-005) | KILLED (612 / 1 / 0) | compat_spec ElvUI: the chat module off: nothing registered, not listed, no note |
| CA12 | a missing AddPluginIcons is not detected | KILLED (612 / 1 / 1) | compat_spec ElvUI: turns itself off and says why when ElvUI has no AddPluginIcons (COMPAT-004); the empty-ring hook |
| CA13 | a missing E.private.chat counts as the module off (no note) | KILLED (612 / 1 / 0) | compat_spec ElvUI: turns itself off and says why when ElvUI has no E.private.chat (COMPAT-004) |
| CA14 | a missing engine is not detected | KILLED (611 / 2 / 1) | compat_spec ElvUI: turns itself off and says why when ElvUI has no GetModule (COMPAT-004); compat_spec ElvUI: turns itself off and says why when ElvUI counts as loaded but has no engine; the empty-ring hook |
| CA15 | the icon function is never handed over | KILLED (597 / 9 / 7) | compat_spec activation: turns both on at login when both are loaded, listed in the debug report; compat_spec activation: turns an adapter on one frame after its addon's ADDON_LOADED, once; compat_spec activation: turns on during a restriction, and the icons come once it ends |
| CA16 | on, but reported off | KILLED (605 / 8 / 0) | compat_spec activation: turns both on at login when both are loaded, listed in the debug report; compat_spec activation: turns an adapter on one frame after its addon's ADDON_LOADED, once; compat_spec activation: without C_AddOns, waits for the addon's ADDON_LOADED |
| CA17 | the icon function asks with nothing | KILLED (602 / 11 / 0) | compat_spec activation: turns on during a restriction, and the icons come once it ends; compat_spec ElvUI: CH receives one wrapped plugin icon function: the status icon of a noted sender (AC1); compat_spec ElvUI: one icon on ElvUI's line, before the player link; ElvUI never runs the sender filter |
| CA18 | watches another addon name | KILLED (588 / 18 / 7) | compat_spec activation: turns both on at login when both are loaded, listed in the debug report; compat_spec activation: turns an adapter on one frame after its addon's ADDON_LOADED, once; compat_spec activation: without C_AddOns, waits for the addon's ADDON_LOADED |
| CA19 | decorate: the lock check moved below the first read of the message (SAFE-009) | KILLED (611 / 2 / 0) | compat_spec LK: the adapter callbacks return before reading anything they are given; static_spec: decorate evaluates the lock check before any argument is touched (SAFE-009) |
| CA20 | decorate: no lock check of its own (DecorateSender's comes after the reads) | KILLED (611 / 2 / 0) | compat_spec LK: the adapter callbacks return before reading anything they are given; static_spec: decorate evaluates the lock check before any argument is touched (SAFE-009) |
| CA21 | decorate: the name is not vetted (a secret is written back) | KILLED (611 / 1 / 1) | compat_spec Prat: leaves a secret name or a secret sender untouched, vetted, with no error; static_spec: decorate vets name with Guard.CanRead before any other use |
| CA22 | decorate: the sender is not vetted | KILLED (611 / 2 / 1) | compat_spec Prat: leaves a secret name or a secret sender untouched, vetted, with no error; the empty-ring hook; static_spec: decorate vets link with Guard.CanRead before any other use |
| CA23 | decorate: a sender that is no string is matched | KILLED (612 / 1 / 1) | compat_spec Prat: ignores a message that is no table and one without a sender; the empty-ring hook |
| CA24 | decorate: link data keeps its :lineID:type tail | KILLED (612 / 1 / 0) | compat_spec Prat: system lines: the icon on the first player link Prat splits out, one per link |
| CA25 | decorate: keyed by the name section, not the sender (CHAT-011) | KILLED (598 / 15 / 0) | compat_spec activation: turns on during a restriction, and the icons come once it ends; compat_spec Prat: CHAT_MSG_SAY: one icon before the noted sender's name, inside the link; none for others; compat_spec Prat: CHAT_MSG_YELL: one icon before the noted sender's name, inside the link; none for others |
| CA26 | decorate: no idempotence (Decorate's marker check bypassed) | KILLED (612 / 1 / 0) | compat_spec Prat: a name that already carries an icon keeps one, the sender noted or not |
| CA27 | decorate: a message that is no table is indexed | KILLED (612 / 1 / 1) | compat_spec Prat: ignores a message that is no table and one without a sender; the empty-ring hook |
| CA28 | the callback decorates its first argument (the event name) | KILLED (596 / 16 / 1) | compat_spec activation: turns on during a restriction, and the icons come once it ends; compat_spec Prat: CHAT_MSG_SAY: one icon before the noted sender's name, inside the link; none for others; compat_spec Prat: CHAT_MSG_YELL: one icon before the noted sender's name, inside the link; none for others |
| CA29 | a missing RegisterChatEvent is not detected | KILLED (611 / 2 / 2) | compat_spec Prat: turns itself off and /charactercodex debug says why when Prat has no RegisterChatEvent (AC3); the empty-ring hook; compat_spec debug report: /charactercodex debug prints the adapters that are on and why one is off |
| CA30 | registers for Prat_PostAddMessage (after the line is built) | KILLED (591 / 18 / 4) | compat_spec activation: turns both on at login when both are loaded, listed in the debug report; compat_spec activation: turns an adapter on one frame after its addon's ADDON_LOADED, once; compat_spec activation: turns on during a restriction, and the icons come once it ends |
| CA31 | the callback is registered unwrapped | KILLED (612 / 1 / 0) | compat_spec Prat: registers one wrapped Prat_PreAddMessage callback |
| CA32 | watches the folder name Prat instead of Prat-3.0 | KILLED (588 / 21 / 4) | compat_spec activation: turns both on at login when both are loaded, listed in the debug report; compat_spec activation: turns an adapter on one frame after its addon's ADDON_LOADED, once; compat_spec activation: turns on during a restriction, and the icons come once it ends |
| CA33 | Watch: an addon loaded at login is not turned on at once | KILLED (574 / 30 / 9) | compat_spec activation: turns both on at login when both are loaded, listed in the debug report; compat_spec activation: turns on during a restriction, and the icons come once it ends; compat_spec activation: an activation that throws is contained and lists nothing |
| CA34 | Watch: an addon not loaded yet is never waited for | KILLED (609 / 4 / 0) | compat_spec activation: does nothing at file load; at login, with neither addon loaded, waits for their ADDON_LOADED; compat_spec activation: turns an adapter on one frame after its addon's ADDON_LOADED, once; compat_spec activation: without C_AddOns, waits for the addon's ADDON_LOADED |
| CA35 | ADDON_LOADED: turned on at once, before the addon's own ADDON_LOADED work | KILLED (611 / 2 / 0) | compat_spec activation: turns an adapter on one frame after its addon's ADDON_LOADED, once; purity_spec: Compat reads exactly C_AddOns, C_Timer and CreateFrame, besides Lua's own |
| CA36 | ADDON_LOADED: the wait is not cleared (a second event turns it on again) | KILLED (612 / 1 / 0) | compat_spec activation: turns an adapter on one frame after its addon's ADDON_LOADED, once |
| CA37 | ADDON_LOADED: the payload is not vetted | KILLED (611 / 2 / 0) | compat_spec activation: ignores another addon's ADDON_LOADED and an unreadable one; static_spec: onAddonLoaded vets addon with Guard.CanRead before any other use |
| CA38 | Watch: a plain false (nothing to adapt) is noted too | KILLED (612 / 1 / 0) | compat_spec ElvUI: the chat module off: nothing registered, not listed, no note |
| CA39 | Watch: an adapter that is off is listed | KILLED (604 / 9 / 0) | compat_spec ElvUI: the chat module off: nothing registered, not listed, no note; compat_spec ElvUI: turns itself off and says why when ElvUI has no AddPluginIcons (COMPAT-004); compat_spec ElvUI: turns itself off and says why when ElvUI has no Chat module (COMPAT-004) |
| CA40 | the debug report is not given the adapter list | KILLED (610 / 3 / 0) | compat_spec activation: turns both on at login when both are loaded, listed in the debug report; compat_spec debug report: lists the Chattynator adapter once it is on, after Compat's own; compat_spec debug report: /charactercodex debug prints the adapters that are on and why one is off |
| CA41 | Active hands out the list itself | KILLED (366 / 2 / 0) | compat_spec activation: Active hands out a copy; compat_spec debug report: lists the Chattynator adapter once it is on, after Compat's own |
| CA42 | loaded: the result is not vetted | KILLED (612 / 1 / 0) | static_spec: loaded vets on with Guard.CanRead before any other use |
| CA43 | the ADDON_LOADED handler is unwrapped | KILLED (601 / 9 / 142) | compat_spec activation: does nothing at file load; at login, with neither addon loaded, waits for their ADDON_LOADED; the empty-ring hook; compat_spec activation: turns an adapter on one frame after its addon's ADDON_LOADED, once |
| CA44 | the activation runs unwrapped (a throw escapes into Init's Safe, the rest of Watch is skipped) | KILLED (611 / 2 / 2) | compat_spec activation: turns an adapter on one frame after its addon's ADDON_LOADED, once; the empty-ring hook; compat_spec activation: without C_AddOns, waits for the addon's ADDON_LOADED |
| CA45 | the Prat adapter is not in the TOC | KILLED (609 / 3 / 1) | compat_spec activation: the TOC loads the three Compat files after ChatDecor; compat_spec debug report: /charactercodex debug prints the adapters that are on and why one is off; globals_spec: creates none while the ElvUI and Prat adapters turn on and decorate |
| CA46 | ADDON_LOADED: an addon nobody waits for schedules a nil activation | KILLED (612 / 0 / 27) | the empty-ring hook |
| CA47 | loaded: C_AddOns is not feature-detected | KILLED (612 / 1 / 1) | compat_spec activation: without C_AddOns, waits for the addon's ADDON_LOADED; the empty-ring hook |
| CA48 | fake C_Timer.After takes a callback that is no function | KILLED (612 / 1 / 0) | ui_spec: C_Timer.After refuses a callback that is no function (UITimerDocumentation.lua:11-19) |
| CA50 | an engine without GetModule is reported as a missing AddPluginIcons | KILLED (612 / 1 / 0) | compat_spec ElvUI: turns itself off and says why when ElvUI has no GetModule (COMPAT-004) |
| CA51 | Active: TASK-017's Chattynator adapter is not listed | KILLED (365 / 3 / 0) | compat_spec debug report: lists the Chattynator adapter once it is on, after Compat's own; compat_spec debug report: /charactercodex debug prints the adapters that are on and why one is off; locale_keys_spec: show no user-visible literal outside L / Locale.format / Locale.plural |
| CA52 | Active: a missing Chattynator adapter is indexed | KILLED (351 / 0 / 17) | compat_spec activation: does nothing at file load; at login, with neither addon loaded, waits for their ADDON_LOADED; compat_spec activation: turns both on at login when both are loaded, listed in the debug report; compat_spec activation: turns an adapter on one frame after its addon's ADDON_LOADED, once |
| CA53 | ADDON_LOADED: the activation waits a second, not one frame | KILLED (367 / 1 / 0) | compat_spec activation: turns an adapter on one frame after its addon's ADDON_LOADED, once |
| CA54 | a truthy chat module flag counts as on | KILLED (371 / 1 / 0) | compat_spec ElvUI: takes only a chat module flag of true as on (AceDB stores a boolean) |
| CA55 | loaded: a raising IsAddOnLoaded that throws true counts as loaded | KILLED (371 / 1 / 0) | compat_spec activation: takes a raising IsAddOnLoaded for not loaded, whatever it throws |
| CA56 | a table GetModule throws is taken for the chat module | KILLED (371 / 1 / 0) | compat_spec ElvUI: turns itself off and says why when GetModule raises, even with a table |
| CA57 | E.private is indexed whatever it is | KILLED (371 / 1 / 1) | compat_spec ElvUI: turns itself off and says why when E.private is no table; the empty-ring hook |
| CA58 | ElvUI global indexed whatever it is (`type(engine) == "table"` -> `engine`) | SURVIVED without the rows; KILLED (646 / 2 / 2) | compat_spec changed addon shape: ElvUI the ElvUI global is boolean / number |
| CA59 | ElvUI[1] only checked for nil | SURVIVED without the rows; KILLED (646 / 2 / 2) | compat_spec changed addon shape: ElvUI ElvUI[1] is boolean / number |
| CA60 | E.GetModule only checked for nil | SURVIVED without the rows; KILLED (645 / 3 / 0) | compat_spec changed addon shape: ElvUI E.GetModule is boolean / string / number (the note names `ElvUI[1]:GetModule`, not `CH:AddPluginIcons`) |
| CA61 | the chat module only checked for nil | SURVIVED without the rows; KILLED (646 / 2 / 2) | compat_spec changed addon shape: ElvUI the module GetModule returns is boolean / number |
| CA62 | CH.AddPluginIcons only checked for nil | SURVIVED without the rows; KILLED (645 / 3 / 3) | compat_spec changed addon shape: ElvUI CH.AddPluginIcons is boolean / string / number |
| CA63 | E.private.chat only checked for nil | SURVIVED without the rows; KILLED (645 / 3 / 2) | compat_spec changed addon shape: ElvUI E.private.chat is boolean / string / number |
| CA64 | the Prat global only checked for nil | SURVIVED without the rows; KILLED (646 / 2 / 2) | compat_spec changed addon shape: Prat the Prat global is boolean / number |
| CA65 | Prat.RegisterChatEvent only checked for nil | SURVIVED without the rows; KILLED (645 / 3 / 3) | compat_spec changed addon shape: Prat Prat.RegisterChatEvent is boolean / string / number |
| CA66 | C_AddOns only checked for nil | SURVIVED without the rows; KILLED (646 / 2 / 2) | compat_spec changed addon shape: C_AddOns is boolean / number |

### Fresh probes (the executor's)

Applied as an ad hoc catalog with the targeted specs; the survivors were rerun on the whole suite.

| Probe | Bug | Result | Killed by |
| --- | --- | --- | --- |
| M1 | the ElvUI closure calls a load-time local copy of `ChatDecor.SenderIcon` | KILLED | compat_spec ElvUI: one Store.Get (the spy sees nothing); a throwing icon function is contained (the fail stub sees nothing) |
| M2 | the Prat adapter calls a load-time copy of `DecorateSender` | KILLED | compat_spec Prat: the filter's icon does not come back twice (spy count); a throwing callback is contained |
| P02 | `settings.enable ~= true` -> `not settings.enable` | SURVIVED first (logged as equivalent by the plan); now CA54, KILLED | a flag of 1 turned the adapter on; the "only a flag of true" spec |
| P05 | `loaded`: `ok and` dropped | SURVIVED first (the plan's equivalent); now CA55, KILLED | `IsAddOnLoaded` doing `error(true)` makes pcall return `false, true`; the "raising IsAddOnLoaded" spec |
| P07 | ElvUI activation: `not ok or` dropped | SURVIVED first (the plan's equivalent); now CA56, KILLED | a GetModule that throws a table with AddPluginIcons; the "GetModule raises" spec |
| P08 | `type(private) == "table"` -> `private and private.chat` | SURVIVED first (the plan's equivalent); now CA57, KILLED | `E.private = true` is indexed and throws; the "E.private is no table" spec |
| P14 | `chattynatorOn` without its type checks | SURVIVED; the checks were removed (no external value), CA52 pins the nil check | - |
| P15 | `chattynatorOn`: `c.Active() == true` -> truthy | SURVIVED; gone with P14's simplification | - |
| P16 | Compat makes its ADDON_LOADED frame on every `Watch` | KILLED | compat_spec activation: one waiting frame at login |
| P17 | Prat registered with a fresh table as self | KILLED | compat_spec activation and Prat: the entry under `"PlayerCodex"` |
| P18 | `C_Timer.After(1, run)` instead of 0 | SURVIVED first (the fake flushes any delay); now CA53, KILLED | AC3 asserts `fake.timerDelays == { 0, 0 }` |

### Equivalent mutants (not in the catalog)

Each SURVIVED on the whole suite (2825 tests).

- P01 `GetModule(E, "Chat", true)` without `silent`: AceAddon then raises for a missing module,
  and the pcall turns the raise into the same "CH:AddPluginIcons is missing" branch.
- P03 `(link:match("^[^:]*"))` without the parentheses: a pattern with no capture returns one
  value.
- P04 `on == true` -> `on` and P12 `missing ~= nil` -> `missing` in `Compat.Watch`: the only
  activations are this addon's own two, which return `true`, `false` or `false, "<what>"`
  (Compat's contract); no value of another addon reaches these tests.
- P13 the GUID pattern without `$`: no character or realm name holds a run of digits right after
  `Player-` followed by `-`, so no sender matches `^Player%-%d+%-%x+`.

### Limits

- A later Prat module that rebuilds `m.PLAYER` from scratch in `Prat_PreAddMessage` drops the
  icon (handlers run in `next()` order; none of Prat's own modules does).
- An ElvUI that some day runs `ProcessSenderNameFilters` would show two icons; Chat.lua must be
  re-read when ElvUI changes its name building (the in-game checklist covers today's build).
- `rules.lockFirst` cannot see a statement on a function's signature line (minor_todos).
- Prat's secret path and the ElvUI line layout are C-side or addon-side facts the fakes model
  from the sources; `docs/testing/in-game-checklist.md` lists the checks.

## Mutants added by TASK-013

ListWindow (LW01-LW75 and LW91-LW100, `PlayerCodex/UI/ListWindow.lua`; LW71 its TOC line) and the
fakes it relies on: the ScrollBox list (LW76-LW83, LW89, LW90, `spec/helpers/scrollbox.lua`) and
the search box, mouse focus and ButtonFrameTemplate fakes (LW84-LW88, `spec/helpers/ui.lua`).
LW55 and LW57 also break the list window's `rules.lockFirst` rows in `spec/static_spec.lua`, LW05
its vet-order row. LW89 and LW90 pin the ScrollBox fake's resting cursor (the row laid out where
the cursor rests is under it: `IsMouseOver` is a rect test), added because without it LW32 (the
row init's hover state) could not be killed. LW91-LW100 are executor probes that first SURVIVED
(see the probes below) and now have a spec each.

How they were run: `MUTATE_SPECS` scoped to list_window, the ui and strict_safe harness specs,
globals, purity, static, sanity, note_window, init and locale_keys (baseline 764 green), in two
parallel groups of 50. The After column is the scoped run's busted summary (successes / failures /
errors). The killing tests come from a TAP run of the covering specs per mutant.

Shared mutants touched by the fake edits: F58 was re-anchored (the PortraitFrameTemplate body
moved into `portraitBase`, shared with ButtonFrameTemplate, so its `SetTitle` line lost two
spaces of indent; the mutation is the same). The 72 non-LW mutants on `spec/helpers/ui.lua`
(F07, F14, F19, F22-F29, F39, F40, F42-F71, F84, F85, F87-F92, CH80-CH85, UT38-UT44, SL65, CA48,
SP74-SP77, SP122, SP123) were rerun after the edits, each on its covering specs and, had those
passed, on the whole suite: 72 / 72 killed.

| Mutant | Bug | After | Killed by |
| --- | --- | --- | --- |
| LW01 | sort: oldest first | KILLED (744 / 20 / 0) | list_window_spec: ListWindow RW rows RW1 lists every note, newest edit first; equal times sort by key; list_window_spec: ListWindow RW rows RW2 marks a Forever note without a surname with the muted (no surname) +18 more |
| LW02 | sort: by key only | KILLED (752 / 12 / 0) | list_window_spec: ListWindow RW rows RW1 lists every note, newest edit first; equal times sort by key; list_window_spec: ListWindow RW rows RW2 marks a Forever note without a surname with the muted (no surname) +10 more |
| LW03 | snapshot: never marked fresh | KILLED (763 / 1 / 1) | list_window_spec: ListWindow PF 5,000 notes (NFR-009) PF2 four letters in one frame: one timer, one pass within the budget, no store read, no frame; guard_ring: suite after_each |
| LW04 | render: re-reads the store every pass | KILLED (763 / 1 / 1) | list_window_spec: ListWindow PF 5,000 notes (NFR-009) PF2 four letters in one frame: one timer, one pass within the budget, no store read, no frame; guard_ring: suite after_each |
| LW05 | needle: the box text is not vetted | KILLED (762 / 2 / 1) | list_window_spec: ListWindow SR search SR6 a search text it cannot read filters nothing and is vetted first; guard_ring: suite after_each +1 more |
| LW06 | needle: not folded | KILLED (762 / 2 / 0) | list_window_spec: ListWindow SR search SR1 'rend' and 'REND' leave only the note whose comment says Rend, after one pass; list_window_spec: ListWindow SR search SR3 trims the search text and folds Latin-1 letters |
| LW07 | needle: not trimmed | KILLED (763 / 1 / 0) | list_window_spec: ListWindow SR search SR3 trims the search text and folds Latin-1 letters |
| LW08 | filter: status toggles ignored | KILLED (762 / 2 / 0) | list_window_spec: ListWindow TG toggles (Checked-Plate) TG1 turning off the negative toggle hides the negative notes; on again brings them back; list_window_spec: ListWindow SF safety (SAFE-009, NOTE-015) SF1 during a PvP match: open, search, toggle, open a note and delete all work |
| LW09 | filter: names not searched | KILLED (760 / 4 / 0) | list_window_spec: ListWindow SR search SR2 matches a name; list_window_spec: ListWindow SR search SR3 trims the search text and folds Latin-1 letters +2 more |
| LW10 | filter: comments not searched | KILLED (758 / 5 / 1) | list_window_spec: ListWindow SR search SR1 'rend' and 'REND' leave only the note whose comment says Rend, after one pass; list_window_spec: ListWindow SR search SR3 trims the search text and folds Latin-1 letters +4 more |
| LW11 | filter: the comment search is a pattern | KILLED (763 / 1 / 1) | list_window_spec: ListWindow SR search SR4 finds the text as it is, not as a pattern; guard_ring: suite after_each |
| LW12 | hover: the delete control always shows | KILLED (762 / 2 / 0) | list_window_spec: ListWindow DE hover and delete DE1 hover lights the row and shows its delete control with a Delete note tooltip; list_window_spec: ListWindow DE hover and delete DE2 the hidden delete control takes no click |
| LW13 | hover: no gold wash | KILLED (761 / 3 / 0) | list_window_spec: ListWindow DE hover and delete DE1 hover lights the row and shows its delete control with a Delete note tooltip; list_window_spec: ListWindow DE hover and delete DE1b leaving the row for another row unlights it +1 more |
| LW14 | hover: date and preview never make room | KILLED (763 / 1 / 0) | list_window_spec: ListWindow DE hover and delete DE1 hover lights the row and shows its delete control with a Delete note tooltip |
| LW15 | row leave: hides the delete while the cursor is on it | KILLED (763 / 1 / 0) | list_window_spec: ListWindow DE hover and delete DE1 hover lights the row and shows its delete control with a Delete note tooltip |
| LW16 | row click: opens the first row's note | KILLED (763 / 1 / 0) | list_window_spec: ListWindow RW rows RW8 opens the clicked row's note in the note window, also during a PvP match |
| LW17 | delete: no confirmation | KILLED (760 / 2 / 2) | list_window_spec: ListWindow DE hover and delete DE3 asks first (Delete / Cancel, hideOnEscape); Cancel and Esc keep the note; list_window_spec: ListWindow DE hover and delete DE4 the confirm deletes the key that was clicked, even after the rows moved, and the count follows +2 more |
| LW18 | delete: the confirm deletes the row's key at confirm time | KILLED (763 / 1 / 0) | list_window_spec: ListWindow DE hover and delete DE4 the confirm deletes the key that was clicked, even after the rows moved, and the count follows |
| LW19 | delete tooltip: no text | KILLED (763 / 1 / 0) | list_window_spec: ListWindow DE hover and delete DE1 hover lights the row and shows its delete control with a Delete note tooltip |
| LW20 | delete tooltip: never hidden | KILLED (763 / 1 / 0) | list_window_spec: ListWindow DE hover and delete DE1 hover lights the row and shows its delete control with a Delete note tooltip |
| LW21 | row icon: tooltip size | KILLED (763 / 1 / 0) | list_window_spec: ListWindow RW rows RW7 shows the status icon at 16x16, (10, -6) |
| LW22 | row name: gold font | KILLED (763 / 1 / 0) | list_window_spec: ListWindow RW rows RW4 shows the name escaped, in GameFontHighlight and the class colour (white when unknown) |
| LW23 | row preview: not Preview Ink | KILLED (763 / 1 / 0) | list_window_spec: ListWindow RW rows RW5 previews one line cut with an ellipsis, escaped after the cut, in Preview Ink |
| LW24 | row delete: 22 units | KILLED (763 / 1 / 0) | list_window_spec: ListWindow DE hover and delete DE1 hover lights the row and shows its delete control with a Delete note tooltip |
| LW25 | no surname: also when Names has no key (Retail) | KILLED (763 / 1 / 0) | list_window_spec: ListWindow RW rows RW3 never marks a Retail note, even one whose key Names cannot read |
| LW26 | row name: not escaped | KILLED (763 / 1 / 0) | list_window_spec: ListWindow RW rows RW4 shows the name escaped, in GameFontHighlight and the class colour (white when unknown) |
| LW27 | row preview: not escaped | KILLED (763 / 1 / 0) | list_window_spec: ListWindow RW rows RW5 previews one line cut with an ellipsis, escaped after the cut, in Preview Ink |
| LW28 | row preview: not cut to one line | KILLED (763 / 1 / 0) | list_window_spec: ListWindow RW rows RW5 previews one line cut with an ellipsis, escaped after the cut, in Preview Ink |
| LW29 | row name: no class colour | KILLED (763 / 1 / 0) | list_window_spec: ListWindow RW rows RW4 shows the name escaped, in GameFontHighlight and the class colour (white when unknown) |
| LW30 | row date: the creation time | KILLED (763 / 1 / 0) | list_window_spec: ListWindow RW rows RW6 dates each row by its last edit in the compact form, Warm Muted; an unknown time shows nothing |
| LW31 | row date: an unknown time shows a 1970 date | KILLED (763 / 1 / 0) | list_window_spec: ListWindow RW rows RW6 dates each row by its last edit in the compact form, Warm Muted; an unknown time shows nothing |
| LW32 | row init: the hover state is lost | KILLED (763 / 1 / 0) | list_window_spec: ListWindow DE hover and delete DE5 the row under a resting cursor stays lit across a pass |
| LW33 | toggle: off is not dimmed | KILLED (763 / 1 / 0) | list_window_spec: ListWindow TG toggles (Checked-Plate) TG3 on: the gold plate and full colour; off: no plate, desaturated, vertex 0.55 |
| LW34 | toggle: off is not desaturated | KILLED (763 / 1 / 0) | list_window_spec: ListWindow TG toggles (Checked-Plate) TG3 on: the gold plate and full colour; off: no plate, desaturated, vertex 0.55 |
| LW35 | toggle: the plate always shows | KILLED (763 / 1 / 0) | list_window_spec: ListWindow TG toggles (Checked-Plate) TG3 on: the gold plate and full colour; off: no plate, desaturated, vertex 0.55 |
| LW36 | toggle: keeps the scroll position | KILLED (763 / 1 / 0) | list_window_spec: ListWindow RF refresh (LIST-013) RF5 a save keeps the scroll offset; typing or a toggle goes back to the top |
| LW37 | toggle tooltip: the raw status | KILLED (763 / 1 / 0) | list_window_spec: ListWindow TG toggles (Checked-Plate) TG2 each toggle names its status in a tooltip on hover |
| LW38 | strip: no generic copy | KILLED (763 / 1 / 0) | list_window_spec: ListWindow RS restriction strip (SAFE-009, Amber Means Caution) RS3 a lock that names nothing shows the generic paused copy |
| LW39 | strip: names the second restriction | KILLED (762 / 2 / 0) | list_window_spec: ListWindow RS restriction strip (SAFE-009, Amber Means Caution) RS2 a PvP match: the amber strip at y 60 names it and the rows move down; list_window_spec: ListWindow RS restriction strip (SAFE-009, Amber Means Caution) RS5 names the first restriction in Guard's order |
| LW40 | import: the source is asked while locked | KILLED (763 / 1 / 0) | list_window_spec: ListWindow IM the import hook (TASK-015) IM4 while locked: the button disabled with the amber paused line, the source never asked or started |
| LW41 | import: shown though the source says no | KILLED (762 / 2 / 0) | list_window_spec: ListWindow IM the import hook (TASK-015) IM3 a source that says no hides the area; list_window_spec: ListWindow IM the import hook (TASK-015) IM5 a failing source is contained and shows no area |
| LW42 | layout: the strip does not push the rows down | KILLED (762 / 2 / 0) | list_window_spec: ListWindow RS restriction strip (SAFE-009, Amber Means Caution) RS2 a PvP match: the amber strip at y 60 names it and the rows move down; list_window_spec: ListWindow RS restriction strip (SAFE-009, Amber Means Caution) RS6 on the empty state the strip sits at y 40 and the inset under it |
| LW43 | layout: the empty state keeps the list's height | KILLED (762 / 2 / 0) | list_window_spec: ListWindow RS restriction strip (SAFE-009, Amber Means Caution) RS6 on the empty state the strip sits at y 40 and the inset under it; list_window_spec: ListWindow EM empty state EM1 shows DESIGN's empty state at 420x296: three icons, the heading and the instruction |
| LW44 | layout: search shown on the empty state | KILLED (763 / 1 / 0) | list_window_spec: ListWindow EM empty state EM1 shows DESIGN's empty state at 420x296: three icons, the heading and the instruction |
| LW45 | render: Options enabled while paused | KILLED (763 / 1 / 0) | list_window_spec: ListWindow OP Options (LIST-014) OP2 while locked it is disabled with the paused reason and opens nothing; enabled again after |
| LW46 | count: the filtered rows | KILLED (758 / 6 / 0) | list_window_spec: ListWindow DE hover and delete DE4 the confirm deletes the key that was clicked, even after the rows moved, and the count follows; list_window_spec: ListWindow PF 5,000 notes (NFR-009) PF1 opens within the budget and gives frames to the visible rows only +4 more |
| LW47 | count: no plural form | KILLED (760 / 4 / 0) | list_window_spec: ListWindow PF 5,000 notes (NFR-009) PF1 opens within the budget and gives frames to the visible rows only; list_window_spec: ListWindow PF 5,000 notes (NFR-009) PF4 50 saves in one frame with a search typed: one timer, one store read, within the budget +2 more |
| LW48 | hint: the two copies swapped | KILLED (761 / 3 / 0) | list_window_spec: ListWindow TG toggles (Checked-Plate) TG4 all off: no rows and the filter hint, Warm Muted; no import area even with a source; list_window_spec: ListWindow HN no match HN1 a search with no match shows its hint and no import button +1 more |
| LW49 | render: a filter change keeps the scroll position | KILLED (763 / 1 / 0) | list_window_spec: ListWindow RF refresh (LIST-013) RF5 a save keeps the scroll offset; typing or a toggle goes back to the top |
| LW50 | schedule: one timer per change | KILLED (762 / 2 / 0) | list_window_spec: ListWindow PF 5,000 notes (NFR-009) PF2 four letters in one frame: one timer, one pass within the budget, no store read, no frame; list_window_spec: ListWindow PF 5,000 notes (NFR-009) PF4 50 saves in one frame with a search typed: one timer, one store read, within the budget |
| LW51 | schedule: works while hidden | KILLED (763 / 1 / 0) | list_window_spec: ListWindow RF refresh (LIST-013) RF4 a hidden window schedules nothing; opening it shows the change |
| LW52 | flush: never clears pending | KILLED (749 / 15 / 0) | list_window_spec: ListWindow SR search SR3 trims the search text and folds Latin-1 letters; list_window_spec: ListWindow SR search SR4 finds the text as it is, not as a pattern +13 more |
| LW53 | store: a setting change re-renders | KILLED (763 / 1 / 0) | list_window_spec: ListWindow RF refresh (LIST-013) RF3 a setting change schedules nothing |
| LW54 | store: a save does not rebuild | KILLED (758 / 6 / 0) | list_window_spec: ListWindow DE hover and delete DE4 the confirm deletes the key that was clicked, even after the rows moved, and the count follows; list_window_spec: ListWindow PF 5,000 notes (NFR-009) PF4 50 saves in one frame with a search typed: one timer, one store read, within the budget +4 more |
| LW55 | Options: no lock check at click | KILLED (762 / 2 / 0) | list_window_spec: ListWindow OP Options (LIST-014) OP3 a provisional lock no pass has shown yet still blocks the click; static_spec: vet order ListWindow's openOptions evaluates the lock check before anything else (SAFE-009) |
| LW56 | Options: opens the panel without a category | KILLED (763 / 1 / 0) | list_window_spec: ListWindow OP Options (LIST-014) OP4 opens nothing when the settings category is not registered |
| LW57 | import click: no lock check | KILLED (762 / 2 / 0) | list_window_spec: ListWindow IM the import hook (TASK-015) IM4 while locked: the button disabled with the amber paused line, the source never asked or started; static_spec: vet order ListWindow's startImport evaluates the lock check before anything else (SAFE-009) |
| LW58 | import hook: a second source replaces the first | KILLED (763 / 1 / 0) | list_window_spec: ListWindow IM the import hook (TASK-015) IM1 takes one table with State and Start, once |
| LW59 | position: the saved point is ignored | KILLED (763 / 1 / 0) | list_window_spec: ListWindow PO position PO2 keeps the dragged position for the next session |
| LW60 | position: centred by default | KILLED (760 / 4 / 0) | list_window_spec: ListWindow PO position PO1 opens left of the centre, so the note window opens beside it; list_window_spec: ListWindow PO position PO2 keeps the dragged position for the next session +1 more |
| LW61 | position: never saved | KILLED (763 / 1 / 0) | list_window_spec: ListWindow PO position PO2 keeps the dragged position for the next session |
| LW62 | close: the template's HideUIPanel (refused in combat) | KILLED (762 / 2 / 0) | list_window_spec: ListWindow LB building (lazy; one hook at load) LB2 builds one 420x466 ButtonFrameTemplate titled Player Codex, listed once in UISpecialFrames; list_window_spec: ListWindow SF safety (SAFE-009, NOTE-015) SF2 the close button closes the window in combat |
| LW63 | Esc does not close | KILLED (761 / 3 / 0) | list_window_spec: ListWindow LB building (lazy; one hook at load) LB2 builds one 420x466 ButtonFrameTemplate titled Player Codex, listed once in UISpecialFrames; list_window_spec: ListWindow EM empty state EM2 Esc first leaves the focused search box, then closes the window; unfocused, one Esc closes it +1 more |
| LW64 | search: replaces the template's handler | KILLED (762 / 2 / 0) | list_window_spec: ListWindow LB building (lazy; one hook at load) LB3 has a 207x20 SearchBoxTemplate prompting Search notes in Disabled Grey, keeping the template's handler; list_window_spec: ListWindow SR search SR5 the clear button brings every row back after one pass |
| LW65 | rows one unit high (every row gets a frame) | KILLED (758 / 6 / 2) | list_window_spec: ListWindow LB building (lazy; one hook at load) LB5 lists the rows in a WowScrollBoxList bound 1:1 to a MinimalScrollBar, 38-high Button rows; list_window_spec: ListWindow PF 5,000 notes (NFR-009) PF1 opens within the budget and gives frames to the visible rows only +5 more |
| LW66 | no Store subscription | KILLED (757 / 7 / 0) | list_window_spec: ListWindow DE hover and delete DE4 the confirm deletes the key that was clicked, even after the rows moved, and the count follows; list_window_spec: ListWindow PF 5,000 notes (NFR-009) PF4 50 saves in one frame with a search typed: one timer, one store read, within the budget +5 more |
| LW67 | no Guard subscription | KILLED (757 / 7 / 0) | list_window_spec: ListWindow RS restriction strip (SAFE-009, Amber Means Caution) RS2 a PvP match: the amber strip at y 60 names it and the rows move down; list_window_spec: ListWindow RS restriction strip (SAFE-009, Amber Means Caution) RS3 a lock that names nothing shows the generic paused copy +5 more |
| LW68 | Open does not render | KILLED (731 / 16 / 17) | list_window_spec: ListWindow RW rows RW1 lists every note, newest edit first; equal times sort by key; list_window_spec: ListWindow RW rows RW2 marks a Forever note without a surname with the muted (no surname) +30 more |
| LW69 | Open does not raise | KILLED (763 / 0 / 1) | list_window_spec: ListWindow SL slash (LIST-001) SL1 /charactercodex opens the list with the whole addon loaded; again raises it, never toggles |
| LW70 | no slash opener | KILLED (759 / 1 / 4) | list_window_spec: ListWindow LB building (lazy; one hook at load) LB1 builds nothing at load; the slash opener builds and shows the window; list_window_spec: ListWindow SL slash (LIST-001) SL1 /charactercodex opens the list with the whole addon loaded; again raises it, never toggles +3 more |
| LW71 | ListWindow is not in the TOC | KILLED (759 / 2 / 3) | list_window_spec: ListWindow SL slash (LIST-001) SL1 /charactercodex opens the list with the whole addon loaded; again raises it, never toggles; list_window_spec: ListWindow SL slash (LIST-001) SL2 opens during a PvP match +3 more |
| LW72 | strip: a strong tint | KILLED (763 / 1 / 0) | list_window_spec: ListWindow RS restriction strip (SAFE-009, Amber Means Caution) RS2 a PvP match: the amber strip at y 60 names it and the rows move down |
| LW73 | strip: text in the fill hue | KILLED (763 / 1 / 0) | list_window_spec: ListWindow RS restriction strip (SAFE-009, Amber Means Caution) RS2 a PvP match: the amber strip at y 60 names it and the rows move down |
| LW74 | empty: Codex Note not gold | KILLED (763 / 1 / 0) | list_window_spec: ListWindow EM empty state EM1 shows DESIGN's empty state at 420x296: three icons, the heading and the instruction |
| LW75 | search: the template's prompt | KILLED (763 / 1 / 0) | list_window_spec: ListWindow LB building (lazy; one hook at load) LB3 has a 207x20 SearchBoxTemplate prompting Search notes in Disabled Grey, keeping the template's handler |
| LW76 | fake range: one row too many | KILLED (759 / 5 / 0) | ui_spec: list window fakes ScrollBox list HL7 gives frames to the visible range only, children of the ScrollTarget, laid out 38 apart; ui_spec: list window fakes ScrollBox list HL8 reuses released frames and hides the ones that leave the range +3 more |
| LW77 | fake pool: released frames never reused | KILLED (761 / 3 / 0) | ui_spec: list window fakes ScrollBox list HL8 reuses released frames and hides the ones that leave the range; list_window_spec: ListWindow PF 5,000 notes (NFR-009) PF2 four letters in one frame: one timer, one pass within the budget, no store read, no frame +1 more |
| LW78 | fake: the initializer is called unprotected | KILLED (763 / 0 / 1) | ui_spec: list window fakes ScrollBox list HL9 calls the initializer through securecall: an error reaches the handler and the other rows are still filled |
| LW79 | fake: a nil data provider is taken | KILLED (763 / 1 / 0) | ui_spec: list window fakes ScrollBox list HL6 refuses a box without a view, a nil data provider and a view without an initializer |
| LW80 | fake: the scroll position is always kept | KILLED (762 / 2 / 0) | ui_spec: list window fakes ScrollBox list HL10 keeps the offset on a retained update and goes to the top otherwise; list_window_spec: ListWindow RF refresh (LIST-013) RF5 a save keeps the scroll offset; typing or a toggle goes back to the top |
| LW81 | fake: a full update keeps the percentage, not the offset | KILLED (762 / 2 / 0) | ui_spec: list window fakes ScrollBox list HL10 keeps the offset on a retained update and goes to the top otherwise; list_window_spec: ListWindow RF refresh (LIST-013) RF5 a save keeps the scroll offset; typing or a toggle goes back to the top |
| LW82 | fake: a released frame stays shown | KILLED (762 / 2 / 0) | ui_spec: list window fakes ScrollBox list HL8 reuses released frames and hides the ones that leave the range; ui_spec: list window fakes ScrollBox list HL13 puts the row laid out under a resting cursor under it, with the mouse focus |
| LW83 | fake: the element initializer is not checked (strict_safe) | KILLED (763 / 1 / 0) | strict_safe_spec: strict_safe ScrollBoxListView:SetElementInitializer raises for an unwrapped handler, naming where |
| LW84 | fake search box: the prompt stays over typed text | KILLED (761 / 3 / 0) | ui_spec: list window fakes SearchBoxTemplate HL2 prompts with SEARCH, hides it and shows the clear button on typing; the clear button empties the box; ui_spec: list window fakes SearchBoxTemplate HL3 loses the template's text handler to SetScript and keeps it with HookScript +1 more |
| LW85 | fake search box: the clear button keeps the text | KILLED (762 / 2 / 0) | ui_spec: list window fakes SearchBoxTemplate HL2 prompts with SEARCH, hides it and shows the clear button on typing; the clear button empties the box; list_window_spec: ListWindow SR search SR5 the clear button brings every row back after one pass |
| LW86 | fake hover: parents are not under the cursor | KILLED (762 / 2 / 0) | ui_spec: list window fakes mouse focus HL4 sends OnLeave to the last frame while the cursor is still over its parent, then OnEnter; list_window_spec: ListWindow DE hover and delete DE1 hover lights the row and shows its delete control with a Delete note tooltip |
| LW87 | fake hover: a disabled button gets motion scripts | KILLED (763 / 1 / 0) | ui_spec: list window fakes mouse focus HL5 gives a disabled button no motion scripts unless SetMotionScriptsWhileDisabled(true) |
| LW88 | fake ButtonFrameTemplate: inset at the frame's corner | KILLED (763 / 1 / 0) | ui_spec: ui fake client templates HL1 gives ButtonFrameTemplate the portrait frame's parts and a named inset |
| LW89 | fake: no row is under a resting cursor after an update | KILLED (762 / 2 / 0) | ui_spec: list window fakes ScrollBox list HL13 puts the row laid out under a resting cursor under it, with the mouse focus; list_window_spec: ListWindow DE hover and delete DE5 the row under a resting cursor stays lit across a pass |
| LW90 | fake: the cursor rests on the row below | KILLED (762 / 2 / 0) | ui_spec: list window fakes ScrollBox list HL13 puts the row laid out under a resting cursor under it, with the mouse focus; list_window_spec: ListWindow DE hover and delete DE5 the row under a resting cursor stays lit across a pass |
| LW91 | closing keeps the search focus | KILLED (763 / 1 / 0) | list_window_spec: ListWindow EM empty state EM2b closing the window releases the search box's keyboard focus |
| LW92 | untip hides whoever owns the tooltip | KILLED (763 / 1 / 0) | list_window_spec: ListWindow TG toggles (Checked-Plate) TG2b leaving a toggle leaves a tooltip that another frame took meanwhile |
| LW93 | import line not type-checked | KILLED (763 / 1 / 0) | list_window_spec: ListWindow IM the import hook (TASK-015) IM3b an importable source without a line shows the button over an empty line |
| LW94 | scroll bar shown on the empty state | KILLED (763 / 1 / 0) | list_window_spec: ListWindow EM empty state EM1 shows DESIGN's empty state at 420x296: three icons, the heading and the instruction |
| LW95 | tooltip anchor | KILLED (763 / 1 / 0) | list_window_spec: ListWindow TG toggles (Checked-Plate) TG2 each toggle names its status in a tooltip on hover |
| LW96 | preview at the name's line | KILLED (763 / 1 / 0) | list_window_spec: ListWindow RW rows RW7 lays a row out per DESIGN: the status icon 16x16 at (10, -6), name at x 34, preview at y 21 |
| LW97 | name at x 10 | KILLED (763 / 1 / 0) | list_window_spec: ListWindow RW rows RW7 lays a row out per DESIGN: the status icon 16x16 at (10, -6), name at x 34, preview at y 21 |
| LW98 | position: x not checked | KILLED (763 / 1 / 0) | list_window_spec: ListWindow PO position PO3 ignores a saved position that is not one |
| LW99 | savePosition without the windows table | KILLED (763 / 1 / 1) | list_window_spec: ListWindow PO position PO4 with no windows setting to keep it in, a drag still moves the window and records no error; guard_ring: suite after_each |
| LW100 | flush renders while hidden | KILLED (763 / 1 / 0) | list_window_spec: ListWindow RF refresh (LIST-013) RF4b a pass queued before the window closes does no work |
| LW101 | render: the empty state falls through to the filter (no-match hint over it) | KILLED (928 / 2 / 0) | list_window_spec: ListWindow EM empty state EM1 (Hint hidden), EM4 deleting the last note while the list shows switches to the empty state, with no match hint |
| LW102 | search: every note folded again on every keystroke (no cache) | KILLED (931 / 3 / 0) | list_window_spec: ListWindow SC search cache SC1, SC2, SC4 (Util.fold call counts after the first pass) |
| LW103 | search: the folded text outlives the snapshot (stale after a save) | KILLED (933 / 1 / 0) | list_window_spec: ListWindow SC search cache SC3 a save or a delete refreshes what a search matches |
| LW104 | search: the cached comment is the folded name | KILLED (926 / 7 / 1) | list_window_spec: ListWindow SR search SR1 and six more specs that search a comment; SC3 |
| LW105 | preview: right edge at the row's vertical centre (negative height) | KILLED (932 / 2 / 0) | list_window_spec: ListWindow RW rows RW7 lays a row out per DESIGN; DE hover and delete DE1 |
| LW106 | preview: right edge one unit below the left edge's top | KILLED (932 / 2 / 0) | list_window_spec: ListWindow RW rows RW7 lays a row out per DESIGN; DE hover and delete DE1 |
| LW107 | row date one unit lower | KILLED (932 / 2 / 0) | list_window_spec: ListWindow RW rows RW7 lays a row out per DESIGN; DE hover and delete DE1 |
| LW108 | row name wraps onto a second line | KILLED (933 / 1 / 0) | list_window_spec: ListWindow RW rows RW7 lays a row out per DESIGN |
| LW109 | row preview wraps onto a second line | KILLED (933 / 1 / 0) | list_window_spec: ListWindow RW rows RW7 lays a row out per DESIGN |
| LW110 | row date left-aligned | KILLED (933 / 1 / 0) | list_window_spec: ListWindow RW rows RW7 lays a row out per DESIGN |
| LW111 | row name right-aligned | KILLED (933 / 1 / 0) | list_window_spec: ListWindow RW rows RW7 lays a row out per DESIGN |
| LW112 | row preview right-aligned | KILLED (933 / 1 / 0) | list_window_spec: ListWindow RW rows RW7 lays a row out per DESIGN |
| LW113 | placement: row.Wash:SetAllPoints() dropped | KILLED (952 / 1 / 0) | list_window_spec: ListWindow LB building LB6 places every region the window draws |
| LW114 | placement: t:SetPoint(a1) dropped | KILLED (952 / 1 / 0) | list_window_spec: ListWindow LB building LB6 places every region the window draws |
| LW115 | placement: t:SetPoint(a2) dropped | KILLED (952 / 1 / 0) | list_window_spec: ListWindow LB building LB6 places every region the window draws |
| LW116 | placement: if horizontal then t:SetHeight(1) else t:SetWidth(1) end dropped | KILLED (952 / 1 / 0) | list_window_spec: ListWindow LB building LB6 places every region the window draws |
| LW117 | placement: fill:SetAllPoints() dropped | KILLED (952 / 1 / 0) | list_window_spec: ListWindow LB building LB6 places every region the window draws |
| LW118 | placement: b.Icon:SetPoint('CENTER') dropped | KILLED (952 / 1 / 0) | list_window_spec: ListWindow LB building LB6 places every region the window draws |
| LW119 | placement: tint:SetAllPoints() dropped | KILLED (952 / 1 / 0) | list_window_spec: ListWindow LB building LB6 places every region the window draws |
| LW120 | placement: bar:SetPoint('LEFT', 8 + (i - 1) * 5, 0) dropped | KILLED (952 / 1 / 0) | list_window_spec: ListWindow LB building LB6 places every region the window draws |
| LW121 | placement: strip.Text:SetPoint('LEFT', 22, 0) dropped | KILLED (952 / 1 / 0) | list_window_spec: ListWindow LB building LB6 places every region the window draws |
| LW122 | placement: strip.Text:SetPoint('RIGHT', -8, 0) dropped | KILLED (952 / 1 / 0) | list_window_spec: ListWindow LB building LB6 places every region the window draws |
| LW123 | placement: strip.Text:SetJustifyH('LEFT') dropped | KILLED (952 / 1 / 0) | list_window_spec: ListWindow LB building LB6 places every region the window draws |
| LW124 | placement: strip.Text:SetWordWrap(false) dropped | KILLED (952 / 1 / 0) | list_window_spec: ListWindow LB building LB6 places every region the window draws |
| LW125 | placement: empty:SetAllPoints() dropped | KILLED (952 / 1 / 0) | list_window_spec: ListWindow LB building LB7 places the empty state over its inset |
| LW126 | placement: t:SetPoint('TOP', (i - 2) * (Icons.SIZES.empty + 8), -36) dropped | KILLED (952 / 1 / 0) | list_window_spec: ListWindow LB building LB7 places the empty state over its inset |
| LW127 | placement: empty.Title:SetPoint('TOP', 0, -70) dropped | KILLED (952 / 1 / 0) | list_window_spec: ListWindow LB building LB7 places the empty state over its inset |
| LW128 | placement: empty.Text:SetPoint('TOP', empty.Title, 'BOTTOM', 0, -6) dropped | KILLED (952 / 1 / 0) | list_window_spec: ListWindow LB building LB7 places the empty state over its inset |
| LW129 | placement: empty.Text:SetWidth(280) dropped | KILLED (952 / 1 / 0) | list_window_spec: ListWindow LB building LB7 places the empty state over its inset |
| LW130 | placement: area:SetPoint('TOP', empty.Text, 'BOTTOM', 0, -12) dropped | KILLED (952 / 1 / 0) | list_window_spec: ListWindow LB building LB7 places the empty state over its inset |
| LW131 | placement: area:SetSize(280, 40) dropped | KILLED (952 / 1 / 0) | list_window_spec: ListWindow LB building LB7 places the empty state over its inset |
| LW132 | placement: area.Button:SetPoint('TOP') dropped | KILLED (952 / 1 / 0) | list_window_spec: ListWindow LB building LB7 places the empty state over its inset |
| LW133 | placement: area.Line:SetPoint('TOP', area.Button, 'BOTTOM', 0, -4) dropped | KILLED (952 / 1 / 0) | list_window_spec: ListWindow LB building LB7 places the empty state over its inset |
| LW134 | placement: scrollBox:SetPoint('TOPLEFT') dropped | KILLED (952 / 1 / 0) | list_window_spec: ListWindow LB building LB6 places every region the window draws |
| LW135 | placement: frame.Bar:SetPoint('TOPLEFT', scrollBox, 'TOPRIGHT', 3, -6) dropped | KILLED (952 / 1 / 0) | list_window_spec: ListWindow LB building LB6 places every region the window draws |
| LW136 | placement: frame.Bar:SetPoint('BOTTOMLEFT', scrollBox, 'BOTTOMRIGHT', 3, 6) dropped | KILLED (952 / 1 / 0) | list_window_spec: ListWindow LB building LB6 places every region the window draws |
| LW137 | placement: frame.Hint:SetPoint('CENTER') dropped | KILLED (952 / 1 / 0) | list_window_spec: ListWindow LB building LB6 places every region the window draws |
| LW138 | restore: the frame keeps the anchors it had | KILLED (951 / 2 / 0) | window_position_spec: WindowPosition WP1 anchors at the fallback, replacing what the frame had, when nothing is saved; list_window_spec PO position PO1 |
| LW139 | placement: empty title one unit lower | KILLED (952 / 1 / 0) | list_window_spec: ListWindow LB building LB7 places the empty state over its inset |
| LW140 | placement: empty icons 9 apart instead of 8 | KILLED (952 / 1 / 0) | list_window_spec: ListWindow LB building LB7 places the empty state over its inset |
| LW141 | placement: scroll bar 4 from the list | KILLED (952 / 1 / 0) | list_window_spec: ListWindow LB building LB6 places every region the window draws |
| LW142 | placement: strip pause bars 6 apart | KILLED (952 / 1 / 0) | list_window_spec: ListWindow LB building LB6 places every region the window draws |
| LW143 | the TOC loads NoteWindow before WindowPosition | KILLED (820 / 10 / 168) | the specs that load the whole TOC (NoteWindow reads ns.WindowPosition at load) |

### Review iteration 1 (test-quality, performance, design, simplifier)

Fixes and the mutants that pin them (LW101-LW143, F93-F106; every one KILLED on the scoped
specs, `MUTATE_SPECS` as above plus `window_position_spec`; baseline 958 green):

- Empty-state hint (LW101): unpinned, not a code defect (the shipped `return` is there); EM1 and EM4
  now assert the hint stays hidden, also after the last note is deleted with the window open.
- Search cost (LW102-LW104): `ListWindow` folds a note's name and comment once per snapshot;
  SC1-SC4 count `Util.fold` calls (a keystroke folds the search text only, also at 5,000 notes with
  1,000-letter Cyrillic comments) and pin the invalidation after a save or delete.
- Row preview anchor (LW105, LW106; LW96 re-anchored to `-PREVIEW_TOP`): a defect. The preview's
  RIGHT point was the row's vertical centre (-19), above its TOPLEFT top (-21): a negative height.
  It is now TOPLEFT plus TOPRIGHT at y -21 (hovered: x -30); RW7 and DE1 pin both anchors whole.
- Row one-line contract (LW107-LW112): word wrap, justification and the date's anchor, RW7 and DE1.
- Placed regions (LW113-LW142): LB6 and LB7 pin the anchors and sizes of the toggles' plate, the
  strip, the list, the scroll bar, the hint and the empty state. A sweep deleting every
  SetPoint/SetAllPoints/SetSize/SetWidth/SetHeight/SetJustifyH/SetWordWrap/ClearAllPoints line of
  the file's build and layout code (61 lines) found 26 survivors: LW113-LW137, and the
  `frame:ClearAllPoints()` of the position restore (LW138, WP1); LW139-LW142 are numeric nudges.
  The fake still draws an unanchored region as visible (its templates' internals are not all
  anchored), so the pins are explicit.
- Shared position code: `UI/WindowPosition.lua` (`Restore`, `Save`) replaces the copies in
  `NoteWindow` and `ListWindow`; `window_position_spec` WP1-WP6 are its own contract. The moved
  mutants were re-anchored to the new file or call and rerun: NW66-NW78, NW80, NW162, NW163,
  NW190, NW197, LW59-LW61, LW98, LW99 (23 / 23 killed); NW09 (the POINTS table moved), NW178 (the
  TOC order now has WindowPosition between Dialogs and NoteWindow), F48 (the SetFocus loop) and
  LW08-LW11 (the filter now reads the folded cache) were re-anchored too and are killed;
  LW143 is new (NoteWindow before WindowPosition in the TOC). Not shared (left as noted debt): the
  `button` helper (FitToText with a minimum width), `LABELS` and `IDLE` also repeat in both windows.
- Fakes (F93-F106): `SetFocus` and `ClearFocus` run OnEditFocusGained and OnEditFocusLost
  (InputBoxTemplates.lua:156-176; the box that had the focus loses it), a frame hidden under the
  cursor loses the mouse focus, and the SearchBox clear-button rule, hover re-entry, the pool's
  reuse order and the ScrollBox's mouse focus are pinned (HL2b-HL4c, HL8b, HL13).
  Equivalent, not in the catalog: the `not ui.API[w.kind].SetMotionScriptsWhileDisabled` clause of
  `motion` (no modelled kind lacks the method and can be disabled), and a forced layout on a
  same-size update (the fake has no resize path).

### Executor probes (not in the catalog unless promoted)

Run on the final code, each on the covering specs and, for P07, P15, P37, P47 and P48, then on the
whole suite. P47 and P48 are the plan's manual checks (a store read per row; rows 2 high).

| Probe | Bug | Result | Killed by (first) |
| --- | --- | --- | --- |
| P01 | every note shown (provider sized by keys) | KILLED | guard_ring: suite after_each |
| P02 | sort on every pass | KILLED | list_window_spec: ListWindow PF 5,000 notes (NFR-009) PF2 four letters in one frame: one timer, one pass within the budget, no store read, no frame |
| P03 | scroll always discarded | KILLED | list_window_spec: ListWindow RF refresh (LIST-013) RF5 a save keeps the scroll offset; typing or a toggle goes back to the top |
| P04 | init lights every row | KILLED | list_window_spec: ListWindow DE hover and delete DE1 hover lights the row and shows its delete control with a Delete note tooltip |
| P05 | footer counts through Store.Count | KILLED | list_window_spec: ListWindow PF 5,000 notes (NFR-009) PF2 four letters in one frame: one timer, one pass within the budget, no store read, no frame |
| P06 | stale starts false | KILLED | list_window_spec: ListWindow LB building (lazy; one hook at load) LB2 builds one 420x466 ButtonFrameTemplate titled Player Codex, listed once in UISpecialFrames |
| P07 | no all-off shortcut (expected equivalent) | SURVIVED (equivalent, below) | - |
| P08 | pending set before After | KILLED | list_window_spec: ListWindow CT containment (DR-005) CT5 a failing timer does not stop the next change from scheduling its pass |
| P09 | typing keeps the scroll | KILLED | list_window_spec: ListWindow RF refresh (LIST-013) RF5 a save keeps the scroll offset; typing or a toggle goes back to the top |
| P10 | closing keeps the search focus | SURVIVED first; now LW91, KILLED | list_window_spec: ListWindow EM empty state EM2b closing the window releases the search box's keyboard focus |
| P12 | rows rebuilt on every init | KILLED | list_window_spec: ListWindow PF 5,000 notes (NFR-009) PF2 four letters in one frame: one timer, one pass within the budget, no store read, no frame |
| P14 | untip hides whoever owns the tooltip | SURVIVED first; now LW92, KILLED | list_window_spec: ListWindow TG toggles (Checked-Plate) TG2b leaving a toggle leaves a tooltip that another frame took meanwhile |
| P15 | import button always enabled when unlocked | SURVIVED (equivalent, below) | - |
| P16 | needle: no type check | KILLED | list_window_spec: ListWindow LB building (lazy; one hook at load) LB2 builds one 420x466 ButtonFrameTemplate titled Player Codex, listed once in UISpecialFrames |
| P18 | ties by key descending | KILLED | list_window_spec: ListWindow RW rows RW1 lists every note, newest edit first; equal times sort by key |
| P19 | scroll box as wide as the inset | KILLED | list_window_spec: ListWindow RS restriction strip (SAFE-009, Amber Means Caution) RS1 no restriction: no strip; the rows start at y 60 |
| P20 | hint never hidden | KILLED | list_window_spec: ListWindow HN no match HN1 a search with no match shows its hint and no import button |
| P22 | import line not type-checked | SURVIVED first; now LW93, KILLED | list_window_spec: ListWindow IM the import hook (TASK-015) IM3b an importable source without a line shows the button over an empty line |
| P23 | failing source reads as importable | KILLED | list_window_spec: ListWindow IM the import hook (TASK-015) IM5 a failing source is contained and shows no area |
| P24 | drag never starts moving | KILLED | list_window_spec: ListWindow PO position PO2 keeps the dragged position for the next session |
| P28 | toggles shown on the empty state | KILLED | list_window_spec: ListWindow EM empty state EM1 shows DESIGN's empty state at 420x296: three icons, the heading and the instruction |
| P29 | scroll bar shown on the empty state | SURVIVED first; now LW94, KILLED | list_window_spec: ListWindow EM empty state EM1 shows DESIGN's empty state at 420x296: three icons, the heading and the instruction |
| P32 | tooltip anchor | SURVIVED first; now LW95, KILLED | list_window_spec: ListWindow TG toggles (Checked-Plate) TG2 each toggle names its status in a tooltip on hover |
| P33 | preview at the name's line | SURVIVED first; now LW96, KILLED | list_window_spec: ListWindow RW rows RW7 lays a row out per DESIGN: the status icon 16x16 at (10, -6), name at x 34, preview at y 21 |
| P34 | name at x 10 | SURVIVED first; now LW97, KILLED | list_window_spec: ListWindow RW rows RW7 lays a row out per DESIGN: the status icon 16x16 at (10, -6), name at x 34, preview at y 21 |
| P35 | options tooltip while enabled | KILLED | list_window_spec: ListWindow OP Options (LIST-014) OP2 while locked it is disabled with the paused reason and opens nothing; enabled again after |
| P36 | strip text not updated (stale restriction name) | KILLED | list_window_spec: ListWindow RS restriction strip (SAFE-009, Amber Means Caution) RS2 a PvP match: the amber strip at y 60 names it and the rows move down |
| P37 | import area not hidden without a source | SURVIVED (equivalent, below) | - |
| P38 | SetImportSource does not schedule | KILLED | list_window_spec: ListWindow IM the import hook (TASK-015) IM2 an importable source shows the button and its line; the click starts it |
| P39 | position: x not checked | SURVIVED first; now LW98, KILLED | list_window_spec: ListWindow PO position PO3 ignores a saved position that is not one |
| P40 | savePosition without the windows table | SURVIVED first; now LW99, KILLED | list_window_spec: ListWindow PO position PO4 with no windows setting to keep it in, a drag still moves the window and records no error |
| P41 | Guard change does not schedule | KILLED | list_window_spec: ListWindow RS restriction strip (SAFE-009, Amber Means Caution) RS2 a PvP match: the amber strip at y 60 names it and the rows move down |
| P42 | flush renders while hidden | SURVIVED first; now LW100, KILLED | list_window_spec: ListWindow RF refresh (LIST-013) RF4b a pass queued before the window closes does no work |
| P43 | import click without a source check | KILLED | static_spec: vet order ListWindow's startImport evaluates the lock check before anything else (SAFE-009) |
| P44 | delete name not passed | KILLED | list_window_spec: ListWindow DE hover and delete DE3 asks first (Delete / Cancel, hideOnEscape); Cancel and Esc keep the note |
| P45 | empty title colour/font | KILLED | list_window_spec: ListWindow EM empty state EM1 shows DESIGN's empty state at 420x296: three icons, the heading and the instruction |
| P46 | Options min width ignored | KILLED | list_window_spec: ListWindow OP Options (LIST-014) OP1 opens the addon's settings category |
| P47 | a store read per row | KILLED | list_window_spec: ListWindow PF 5,000 notes (NFR-009) PF1 opens within the budget and gives frames to the visible rows only |
| P48 | rows 2 units high | KILLED | list_window_spec: ListWindow LB building (lazy; one hook at load) LB5 lists the rows in a WowScrollBoxList bound 1:1 to a MinimalScrollBar, 38-high Button rows |

### Equivalent mutants (not in the catalog)

Each SURVIVED on the whole suite (3231 tests).

- P07 `if not anyOn() then return end` removed from `filter`: with every toggle off the loop adds
  nothing either (each `on[status]` is false); only the walk over the keys is saved.
- P15 `area.Button:SetEnabled(enabled == true)` -> `area.Button:Enable()`: the area (the
  button's parent) shows only when `enabled == true`, and a button under a hidden parent takes no
  click; the locked branch disables it again on every pass.
- P37 `if not source then area:Hide(); return end` without the Hide: the area is built hidden and a
  source, once set, is never unset, so nothing can show the area without one.

## Mutants added by TASK-015

Import (CI01-CI66, CI83-CI86, CI88, `PlayerCodex/Core/Import.lua`; CI67 its TOC line), its
popups (CI68-CI76, CI87, `PlayerCodex/UI/Dialogs.lua`), the English plural forms (CI77-CI80,
`PlayerCodex/Locales/Locale.lua`) and the Store byte ceiling (CI81-CI82, `PlayerCodex/Core/Store.lua`).
CI84-CI88 are executor probes that first SURVIVED (see the probes below).
CI89-CI104 are the survivors of the test-quality review's fresh mutants (Import CI89-CI96 and
CI102-CI104, Dialogs CI97-CI99, Store CI100-CI101; see "Validation iteration 1" below).

CI83 ("the list window never gets the source", LIST-011) and the list window's specs (EL1-EL5,
the real RG4) were added after TASK-013 merged (merge commit 1f54c03). The hand-off is a no-op
without a list window (CI65 pins that it never raises); with `UI/ListWindow.lua` in the file
list, RG4 pins one `SetImportSource` call with the same `Import.Source`, and EL1-EL5 drive the
real empty list through the Import source (button, found line, lock, import to seven rows).

How they were run: `MUTATE_SPECS` scoped to import, store, dialogs, purity, static, globals,
sanity, locale_keys, settings, init, locale and note_window (baseline 875 green), in two
parallel groups. CI06, CI14, CI65 and CI67 were rerun on the whole suite (3218 tests): all
killed. The After column is the scoped run's busted summary (successes / failures / errors);
the killing tests come from a TAP run of the covering specs (falling back to the whole suite).
DL07 and DL08 quoted `button2 = L["Cancel"]`, which the import popup repeats: both now
include the Delete popup's `button1` line (same bug, unique anchor).

| Mutant | Bug | After | Killed by |
| --- | --- | --- | --- |
| CI01 | Available: the lock is ignored (SAFE-009, IMP-003) | KILLED (873 / 2 / 0) | import_spec: LK1; static_spec: Import.Available evaluates the lock check before anything else (SAFE-009) |
| CI02 | Available: any value counts as loaded | KILLED (874 / 1 / 0) | import_spec: ST7 |
| CI03 | the read limit is a billion keys | KILLED (873 / 2 / 0) | import_spec: BG2; import_spec: BG3 |
| CI04 | collect: no read limit | KILLED (873 / 2 / 0) | import_spec: BG2; import_spec: BG3 |
| CI05 | collect: a read is not counted | KILLED (873 / 2 / 0) | import_spec: BG2; import_spec: BG3 |
| CI06 | collect: a key is not vetted (DR-010) | KILLED (873 / 1 / 1); KILLED whole suite (3216 / 1 / 1) | import_spec: MF3; static_spec: collect vets k with Guard.CanRead before any other use |
| CI07 | collect: a rated name with a note counts twice (no union) | KILLED (864 / 11 / 0) | import_spec: AC1; import_spec: RR1 +9 more |
| CI08 | collect: a key that is no string is not an entry | KILLED (870 / 5 / 0) | import_spec: MF1; import_spec: MF1 +2 more |
| CI09 | ordered: not sorted (first-wins follows the table's order) | KILLED (869 / 6 / 0) | import_spec: PL1; -1/0/1 map to negative/neutral/positive (IMP-006); import_spec: PL5 +2 more |
| CI10 | ordered: the keys that are no strings are dropped | KILLED (870 / 5 / 0) | import_spec: MF1; import_spec: MF1 +2 more |
| CI11 | walk: reads the wrong section | KILLED (822 / 47 / 6) | import_spec: AC1; import_spec: AC2 +48 more |
| CI12 | walk: ratings without a note are not entries | KILLED (855 / 20 / 0) | import_spec: AC1; import_spec: AC2 +18 more |
| CI13 | walk: note and rating swapped | KILLED (837 / 33 / 5) | import_spec: AC1; import_spec: AC2 +33 more |
| CI14 | walk: indexes a bucket (runs its __index) | KILLED (874 / 1 / 0); KILLED whole suite (3217 / 1 / 0) | import_spec: BG4 |
| CI15 | walk: indexes the Character Notes table (runs its __index) | KILLED (874 / 1 / 0) | import_spec: BG4 |
| CI16 | walk: indexes the notes for a rating-only name (runs its __index) | KILLED (874 / 1 / 0) | import_spec: BG4 |
| CI17 | collect: indexes the notes to skip (runs its __index) | KILLED (874 / 1 / 0) | import_spec: BG4 |
| CI18 | tableOf: not vetted (DR-010) | KILLED (874 / 1 / 0) | static_spec: tableOf vets v with Guard.CanRead before any other use |
| CI19 | short: no length limit (a megabyte name is keyed) | KILLED (873 / 2 / 0) | import_spec: MF1; import_spec: BG6 |
| CI20 | short: a 128-byte name is refused | KILLED (874 / 1 / 0) | import_spec: PL10 |
| CI21 | short: not vetted (DR-010) | KILLED (874 / 1 / 0) | static_spec: short vets s with Guard.CanRead before any other use |
| CI22 | textOf: an empty note is text | KILLED (874 / 1 / 0) | import_spec: MF1 |
| CI23 | textOf: not vetted (DR-010) | KILLED (873 / 2 / 0) | import_spec: MF3; static_spec: textOf vets note with Guard.CanRead before any other use |
| CI24 | statusOf: not vetted (DR-010) | KILLED (873 / 2 / 0) | import_spec: MF3; static_spec: statusOf vets rating with Guard.CanRead before any other use |
| CI25 | ratings: -1 and 1 swapped (IMP-006) | KILLED (869 / 6 / 0) | import_spec: AC2; import_spec: MF2 +4 more |
| CI26 | ratings: 0 is no rating | KILLED (865 / 10 / 0) | import_spec: AC1; import_spec: AC2 +8 more |
| CI27 | keyOf: Forever keyed in the realm form (IMP-009) | KILLED (869 / 6 / 0) | import_spec: SU1; import_spec: PL2; the first bucket in byte order wins (IMP-008) +3 more |
| CI28 | keyOf: Forever never reports a missing surname (IMP-009) | KILLED (874 / 1 / 0) | import_spec: PL5 |
| CI29 | keyOf: a blank realm counts as a realm (the player's, not the bucket's) | KILLED (874 / 1 / 0) | import_spec: RT2; a blank one takes the bucket |
| CI30 | keyOf: the bucket's realm even after a written one | KILLED (865 / 9 / 1) | import_spec: AC1; import_spec: AC2 +8 more |
| CI31 | keyOf: a bucket that is no realm falls back to the player's realm | KILLED (873 / 2 / 0) | import_spec: MF1; import_spec: BG6 |
| CI32 | keyOf: a realm-less name takes the player's realm (IMP-013) | KILLED (854 / 16 / 5) | import_spec: AC1; import_spec: AC2 +17 more |
| CI33 | keyOf: shown without the bucket's realm | KILLED (872 / 3 / 0) | import_spec: AC2; import_spec: RT1 +1 more |
| CI34 | Count: counts each entry twice | KILLED (868 / 7 / 0) | import_spec: ST1; a click opens the preview; import_spec: ST3 +5 more |
| CI35 | Plan: Forever never recognised | KILLED (869 / 6 / 0) | import_spec: SU1; import_spec: PL2; the first bucket in byte order wins (IMP-008) +3 more |
| CI36 | Plan: found not counted | KILLED (839 / 36 / 0) | import_spec: AC1; import_spec: RR1 +32 more |
| CI37 | Plan: a note needs both text and a rating | KILLED (842 / 30 / 3) | import_spec: AC1; import_spec: AC2 +28 more |
| CI38 | Plan: an entry with nothing readable is imported (IMP-012) | KILLED (861 / 14 / 0) | import_spec: MF1; import_spec: MF1 +12 more |
| CI39 | Plan: an invalid entry hides a later valid one | KILLED (874 / 1 / 0) | import_spec: PL3 |
| CI40 | Plan: duplicates are not detected (IMP-008) | KILLED (865 / 10 / 0) | import_spec: NW1; import_spec: NW2 +7 more |
| CI41 | Plan: asks the bound Store, not the store it is given | KILLED (874 / 1 / 0) | import_spec: NW2 |
| CI42 | Plan: existing notes are planned (IMP-007) | KILLED (866 / 9 / 0) | import_spec: AC1; import_spec: RR1 +6 more |
| CI43 | Plan: a note without a rating is positive (IMP-006) | KILLED (869 / 6 / 0) | import_spec: AC2; import_spec: RT1 +4 more |
| CI44 | Plan: a rating alone has no comment string | KILLED (874 / 0 / 1) | import_spec: PL1; -1/0/1 map to negative/neutral/positive (IMP-006) |
| CI45 | Plan: surnameless inverted | KILLED (873 / 2 / 0) | import_spec: RT1; import_spec: PL5 |
| CI46 | Apply: the lock is ignored (IMP-003) | KILLED (873 / 2 / 0) | import_spec: NW5; static_spec: Import.Apply evaluates the lock check before anything else (SAFE-009) |
| CI47 | Apply: overwrites a note saved since the preview (IMP-007) | KILLED (874 / 1 / 0) | import_spec: NW4 |
| CI48 | Apply: stored as the codex's own (DATA-008) | KILLED (874 / 1 / 0) | import_spec: AC2 |
| CI49 | Apply: the name is not stored | KILLED (874 / 1 / 0) | import_spec: AC2 |
| CI50 | Apply: imported notes are not counted | KILLED (868 / 7 / 0) | import_spec: AC1; import_spec: MF2 +4 more |
| CI51 | state: asks Character Notes while locked (no lock check) | KILLED (872 / 3 / 0) | import_spec: ST6; false and the hint, no tone, when not loaded; import_spec: LK1 +1 more |
| CI52 | state: enabled with nothing found | KILLED (874 / 1 / 0) | import_spec: ST5 |
| CI53 | state: green even with nothing found | KILLED (874 / 1 / 0) | import_spec: ST5 |
| CI54 | state: no reload hint when not loaded | KILLED (872 / 3 / 0) | import_spec: ST2; a click opens nothing; import_spec: ST6; false and the hint, no tone, when not loaded +1 more |
| CI55 | start: no lock or loaded check (SAFE-009) | KILLED (872 / 3 / 0) | import_spec: ST7; import_spec: LK1 +1 more |
| CI56 | start: plans in the realm form on Forever | KILLED (874 / 1 / 0) | import_spec: SU1 |
| CI57 | start: previews even with nothing new | KILLED (871 / 4 / 0) | import_spec: RR1; import_spec: NO1 +1 more |
| CI58 | start: nothing-new shows the count to import, not found | KILLED (871 / 4 / 0) | import_spec: RR1; import_spec: NO1 +1 more |
| CI59 | start: the preview skips only the existing notes | KILLED (871 / 4 / 0) | import_spec: MF2; import_spec: PV1 +2 more |
| CI60 | confirm: the summary's skipped count from the plan, not the import | KILLED (874 / 1 / 0) | import_spec: NW4 |
| CI61 | confirm: a summary while locked | KILLED (875 / 0 / 1) | guard_ring: suite after_each |
| CI62 | Source: a failing State enables the button | KILLED (873 / 2 / 0) | import_spec: CT3; the button stays disabled with no line; static_spec: Import's only Guard.Safe wrappers are State and Start themselves (SAFE-009) |
| CI63 | Source: Start unwrapped (DR-005) | KILLED (873 / 2 / 0) | import_spec: CT4; the report has none; static_spec: Import's only Guard.Safe wrappers are State and Start themselves (SAFE-009) |
| CI64 | the Settings panel never gets the source | KILLED (867 / 6 / 2) | import_spec: ST1; a click opens the preview; import_spec: ST2; a click opens nothing +6 more |
| CI65 | a missing list window raises at login | KILLED (855 / 20 / 239); KILLED whole suite (3195 / 21 / 382) | guard_ring: suite after_each; guard_ring: suite after_each +121 more |
| CI66 | hands the source over at file load instead of through Init | KILLED (865 / 8 / 2) | import_spec: ST1; a click opens the preview; import_spec: ST2; a click opens nothing +8 more |
| CI67 | Import is not in the TOC | KILLED (874 / 1 / 0); KILLED whole suite (3217 / 1 / 0) | sanity_spec: the addon TOC reports no problems for the real addon tree |
| CI68 | preview: the count to import in the fill hue (Two-Tone) | KILLED (870 / 5 / 0) | import_spec: AC1; import_spec: MF2 +3 more |
| CI69 | preview: the skipped line in white | KILLED (870 / 5 / 0) | import_spec: AC1; import_spec: MF2 +3 more |
| CI70 | preview: the skipped line shows the count to import | KILLED (869 / 6 / 0) | import_spec: AC1; import_spec: MF2 +4 more |
| CI71 | import popup: Cancel first (Blizzard Order) | KILLED (873 / 2 / 0) | import_spec: PV1; import_spec: PV2 |
| CI72 | import popup: no OnAccept (nothing imports) | KILLED (863 / 6 / 6) | import_spec: AC1; import_spec: AC2 +8 more |
| CI73 | import popup: refused while dead | KILLED (873 / 0 / 2) | import_spec: PV1 |
| CI74 | result popup: a Cancel button too | KILLED (873 / 2 / 0) | import_spec: NO1; import_spec: SU1 |
| CI75 | result popup: Esc does not close it | KILLED (874 / 1 / 0) | import_spec: NO1 |
| CI76 | summary: one line, no break | KILLED (870 / 5 / 0) | import_spec: AC1; import_spec: MF2 +2 more |
| CI77 | English: 'Imported 1 notes.' | KILLED (873 / 2 / 0) | import_spec: NW4 |
| CI78 | English: '1 notes found in Character Notes' | KILLED (874 / 1 / 0) | import_spec: ST4; one note reads in the singular |
| CI79 | English: 'All 1 notes are already in your codex.' | KILLED (874 / 1 / 0) | import_spec: NO2 |
| CI80 | English: 'Found 1 notes in Character Notes.' | KILLED (874 / 1 / 0) | import_spec: PV4 |
| CI81 | capped: a 3-byte ceiling cuts 4-byte characters | KILLED (872 / 3 / 0) | import_spec: BG7; store_spec: Store Save the comment limit (NOTE-007): 1000 characters, never cutting one counts a 4-byte emoji (last byte 0x80) as one character: keeps 1000, cuts 1001 to 1000 +1 more |
| CI82 | capped: no byte ceiling (malformed text stored whole, O(bytes)) | KILLED (873 / 2 / 0) | import_spec: BG7; store_spec: Store Save the comment limit (NOTE-007): 1000 characters, never cutting one cuts malformed text to 4000 bytes: no character is longer than 4 bytes |
| CI83 | the list window never gets the source (LIST-011) | KILLED (789 / 3 / 1; scoped with list_window_spec, baseline 793 green) | import_spec: RG4, EL1, EL4, EL5 (EL2 and EL3, the hidden cases, are killed by `area:SetShown(true)` in ListWindow) |
| CI84 | ordered: the keys that are no strings come first (a stray bucket wins on Forever) | KILLED (874 / 1 / 0) | import_spec: PL11 |
| CI85 | Apply: counts a save the store refused | KILLED (874 / 1 / 0) | import_spec: PL12 |
| CI86 | keyOf: a written realm of periods counts as a realm (the player's, not the bucket's) | KILLED (874 / 1 / 0) | import_spec: RT2 |
| CI87 | result popup: refused while dead | KILLED (874 / 0 / 1) | import_spec: NO3 |
| CI88 | start: the Forever form on any Forever client, not Names' form | KILLED (874 / 0 / 1) | import_spec: PL13 |

### Iteration 2: the layout specs in every real locale (TASK-019)

TASK-020's `layout.profiles()` picks up the ten `Locales/<code>.lua`, so `spec/addon/layout_spec.lua` ran
in all 12 profiles after the merge of main. One failure: ruRU chat hover LH1 (a note edited 400 days ago),
status line "Положительное" ... "изменено: <date>" 270.8 wide against 268. Fixed in the translation:
ruRU Positive / Negative are now "Хорошее" / "Плохое" (docs/localization/glossary.md, Layout shortenings).
TR65 kills TASK-020's equivalent mutant. Results in the score table above.

### Validation iteration 1: the test-quality review's survivors (CI89-CI104)

The review's 45 fresh mutants left 14 alive on the whole suite (3218 green): the read budget was
pinned for one bucket only, two shapes a saved bucket really has had no spec, and the popups'
`shown`, the store's byte ceiling and Apply's and Available's contracts had one-sided specs.
None showed a production defect: each mutant changed correct code, so the fix is the spec (and
the fixtures), written first and watched alive: the "Before" column is the scoped run of the
catalog entry against the specs as they were (653 green), the "After" column the same run with
the new specs (678 tests). CI91 (the review's F04) and CI93 were already KILLED before (by the
single-bucket accounting and by the vet-order rule); the new BG specs pin them on their own.

| Mutant | Bug | Before | After | Killed by |
| --- | --- | --- | --- | --- |
| CI89 | a ratings table's reads are not charged (the next bucket restarts with the notes-only remainder) | SURVIVED (653 / 0 / 0) | KILLED (676 / 2 / 0) | import_spec: BG9, BG10 |
| CI90 | a notes table's reads are not charged | SURVIVED (653 / 0 / 0) | KILLED (673 / 5 / 0) | import_spec: BG8, BG9, BG10, BG12, BG14 |
| CI91 | every bucket's notes start with the full budget | KILLED (651 / 2 / 0) | KILLED (669 / 9 / 0) | import_spec: BG2, BG3, BG8-BG13, BG15 |
| CI92 | only a readable key is charged (a flood of unreadable keys is free) | SURVIVED (653 / 0 / 0) | KILLED (677 / 1 / 0) | import_spec: BG14 |
| CI93 | a ratings key its notes table has is not charged | KILLED (652 / 1 / 0) | KILLED (676 / 2 / 0) | static_spec: vet order (collect vets k first); import_spec: BG10 |
| CI94 | a name whose note is `false` is counted twice (skip test by truthiness) | SURVIVED (653 / 0 / 0) | KILLED (677 / 1 / 0) | import_spec: SH2 (a note of false) |
| CI95 | a bucket without a notes table loses its ratings | SURVIVED (653 / 0 / 0) | KILLED (669 / 9 / 0) | import_spec: SH1, FX1, FX2 and the specs that count the fixtures (NW3, PV1-PV3, SU1), BG13 |
| CI96 | a note that is no usable text (empty, false, a number, a table) hides its rating | SURVIVED (653 / 0 / 0) | KILLED (674 / 4 / 0) | import_spec: SH2 (four note values) |
| CI97 | ConfirmImport returns nothing, not `shown` | SURVIVED (653 / 0 / 0) | KILLED (677 / 1 / 0) | dialogs_spec: DG15 |
| CI98 | ImportNothing returns nothing, not `shown` | SURVIVED (653 / 0 / 0) | KILLED (677 / 1 / 0) | dialogs_spec: DG15 |
| CI99 | ImportDone returns nothing, not `shown` | SURVIVED (653 / 0 / 0) | KILLED (677 / 1 / 0) | dialogs_spec: DG15 |
| CI100 | byte ceiling is 8 x the limit (a malformed 4001 to 8000 bytes is stored whole) | SURVIVED (653 / 0 / 0) | KILLED (677 / 1 / 0) | store_spec: cuts malformed text at exactly 4000 bytes |
| CI101 | a malformed text of exactly 4001 bytes is stored whole | SURVIVED (653 / 0 / 0) | KILLED (677 / 1 / 0) | store_spec: cuts malformed text at exactly 4000 bytes |
| CI102 | Apply stops at the first entry the store refuses | SURVIVED (653 / 0 / 0) | KILLED (677 / 1 / 0) | import_spec: PL12b |
| CI103 | Apply answers nil, the restricted answer, for an empty plan | SURVIVED (653 / 0 / 0) | KILLED (677 / 1 / 0) | import_spec: PL12c |
| CI104 | Available: any value but nil or a string is Character Notes loaded | SURVIVED (653 / 0 / 0) | KILLED (675 / 3 / 0) | import_spec: ST7 (a number, true, a function) |

Why the budget specs (BG8-BG15) are shaped as they are: MAX_READS is lowered to 100 so a few
hundred entries exercise what 20000 would; `Argent Dawn` sorts before `Kazzak`, so the order of
the reads is fixed and every spec asserts exact counts (BG8 80 + 18 = 98, BG9 10 + 88 = 98 and
none for the next bucket, BG10 30 + 38 = 68, BG11 150 buckets read 0 names, BG12 90 buckets read
the first 10 names, BG13 20100 ratings alone read 19999, BG14 200 unreadable keys leave nothing
for the ratings, BG15 the boundary at 99 / 100 / 1 / 0). Each runs Plan and Count inside
`budget.within` and checks that neither raised. The fixtures gained the ratings-only bucket
(Retail `Twisting Nether`, Forever `PvP`), so FX1 and FX2 now expect 10 found, 7 to import.

### Fresh probes (the executor's)

An ad hoc catalog run with TAP on the covering specs, falling back to the whole suite when
those found nothing (so 0 failing means the whole suite passed).

| Probe | Bug | After | Killed by |
| --- | --- | --- | --- |
| P01 | Plan never marks a valid key seen | KILLED (9 failing) | import_spec: NW1, NW2 +7 more |
| P02 | the keys that are no strings come first (a stray bucket wins on Forever) | SURVIVED (whole suite) | since killed by PL11 (catalog CI84) |
| P03 | collect reads one key past the limit (`left < 0`) | KILLED (2 failing) | import_spec: BG2, BG3 |
| P04 | Apply counts a save the store refused | SURVIVED (whole suite) | since killed by PL12 (catalog CI85) |
| P05 | a written realm of periods ("Anduin-.") counts as a realm | SURVIVED (whole suite) | since killed by RT2 (catalog CI86) |
| P06 | the report popup refused while dead | SURVIVED (whole suite) | since killed by NO3 (catalog CI87) |
| P07 | Start plans in the Forever form on any Forever client (`Client.IS_FOREVER`) | SURVIVED (whole suite) | since killed by PL13: Forever without regional names keys "ysolde-kazzak" (catalog CI88) |
| P08 | a bucket without notes is skipped (its ratings lost) | KILLED (1 failing) | import_spec: MF1 (ratings alone) |
| P09 | State returns the reload hint while locked | KILLED (3 failing) | import_spec: ST6, LK1 +1 more |
| P10 | Plan pre-cuts the comment to 1000 bytes | KILLED (2 failing) | import_spec: PL8, BG7 |
| P11 | the summary's skipped line shows the imported count | KILLED (3 failing) | import_spec: AC1, MF2 +1 more |
| P12 | the preview's found line shows the count to import | KILLED (5 failing) | import_spec: AC1, MF2 +3 more |
| P13 | `local type, next, rawget = type, next, rawget` in Import.lua | KILLED (1 failing) | import_spec: LK2 (the control: LK1 alone would pass vacuously) |
| P14 | the Settings hand-off without its presence check | KILLED (3 failing) | import_spec: RG3; guard_ring: suite after_each +1 more |
| P15 | Available returns nil, not false, while locked | KILLED (2 failing) | import_spec: LK1; static_spec: Import.Available evaluates the lock check before anything else |
| P16 | State without its `false` fallback | KILLED (1 failing) | static_spec: Import's only Guard.Safe wrappers are State and Start themselves |

The plan's prototype survivors, fixed before the plan: CI02 (ST7 added) and a first CI70 that
removed `colored`'s rounding (equivalent, below; replaced by the skipped-count mutant).

### Equivalent mutants (not in the catalog)

- `colored`'s `floor(x * 255 + 0.5)` -> `floor(x * 255)`: every colour comes from hex
  (`Util.rgb`: n / 255), and `floor((n / 255) * 255) == n` for all 256 bytes. The rounding is
  kept for colours that do not come from hex.
- `next` -> `pairs` in `collect`: Lua 5.1's `pairs` honours no `__pairs`.
- `rawget(realms, bucket)` -> `realms[bucket]`: every bucket comes from `next` over `realms`,
  so the key exists and no `__index` runs.
- `collect`'s `return 0` at the limit -> `return left`: `left` is 0 there.
- `if imported then` -> `if imported ~= nil then`, and `Store.Get(e.key) == nil` -> `not Store.Get(e.key)`:
  Apply returns a number or nil, Store.Get a table or nil.

### Limits

- The budget caveat (plan D8): `budget.within` raises from a count hook, and a `pcall` inside
  `Guard.CanRead` can swallow that raise (the value then reads as unreadable and the run
  "finishes"). Every BG spec therefore asserts exact counts, not only that the call finished.
- Names that differ only in case between `notes` and `ratings` stay two entries (they meet as one
  key, and the second is a duplicate).
- Past `MAX_READS` (20000 keys) the rest is not read, in `next` order.
- A Retail client whose `RegionalUniqueNamesEnabled()` is true would get ruleset buckets from
  AceDB; realm-less names would then key under the ruleset. The in-game checklist covers it.

## Mutants added by TASK-020

TASK-020 (LOC-006): layouts that hold +40% and CJK text. The fake client measures text
(`spec/helpers/text.lua`) and places regions from their anchors (`fake.rect`); `spec/addon/layout_spec.lua`
checks every window, popup and tooltip in each profile of `layout.profiles()`. Run (one `mutate.sh --catalog`
call per batch):

```sh
MUTATE_TIMEOUT=120 MUTATE_SPECS="spec/addon/layout_spec.lua spec/harness/text_spec.lua spec/addon/format_spec.lua \
  spec/addon/note_window_spec.lua spec/addon/chat_hover_spec.lua spec/addon/settings_spec.lua \
  spec/addon/list_window_spec.lua spec/addon/dialogs_spec.lua spec/addon/import_spec.lua spec/harness/ui_spec.lua" \
  tools/mutate.sh --catalog spec/mutants.lua LY01 ... LY96
```

The "Killed by" column names the failing spec labels on the targeted specs (TAP), the same tests in each
profile counted once.

| Mutant | Bug | After | Killed by |
| --- | --- | --- | --- |
| LY01 | status icon 6 from the top again | KILLED (1025 / 2 / 0, scoped) | LO3, NS1 |
| LY02 | status label 5 under the icon again | KILLED (1024 / 3 / 0, scoped) | LO2, LO3 (+1 more) |
| LY03 | status label: no two-line cap | KILLED (1025 / 2 / 0, scoped) | LO2, NS1 |
| LY04 | dates: no right bound | KILLED (1026 / 1 / 0, scoped) | LO1 |
| LY05 | dates: wraps | KILLED (1026 / 1 / 0, scoped) | LO1 |
| LY06 | gold labels: no right bound | KILLED (1026 / 1 / 0, scoped) | LO1 |
| LY07 | gold labels: wrap | KILLED (1026 / 1 / 0, scoped) | LO1 |
| LY08 | the Note label runs under the counter | KILLED (1026 / 1 / 0, scoped) | LO1 |
| LY09 | chat hover: the name line does not wrap | KILLED (1023 / 4 / 0, scoped) | LH2 (+2 more) |
| LY10 | Truncate: no wide character (every one a column) | KILLED (1012 / 15 / 0, scoped) | LH3 (+13 more) |
| LY11 | Truncate: Hangul syllables are narrow | KILLED (1025 / 2 / 0, scoped) | Format Truncate cuts "가나다라" at 1 lines of 6 to "가나…", Format Truncate counts two columns for each edge of every wi |
| LY12 | Truncate: fullwidth forms are narrow | KILLED (1025 / 2 / 0, scoped) | Format Truncate cuts "ＡＢＣ" at 1 lines of 4 to "Ａ…", Format Truncate counts two columns for each edge of every wi |
| LY13 | Truncate: the cut keeps no column for the ellipsis | KILLED (993 / 34 / 0, scoped) | ChatHover a noted player's link shows the name and comment a, Format Escape escapes what Truncate returned, after the cut (+34 more) |
| LY14 | Truncate: a split line always takes width columns | KILLED (1026 / 1 / 0, scoped) | Format Truncate cuts "a长长长长 bb" at 2 lines of 6 to "a长长长长…" |
| LY15 | Truncate: CJK extension B is narrow | KILLED (1025 / 2 / 0, scoped) | Format Truncate cuts "𠀀𠀀𠀀" at 1 lines of 4 to "𠀀…", Format Truncate counts two columns for each edge of every wi |
| LY16 | the discard popup gets a fixed height (a long translation is clipped) | KILLED (1025 / 2 / 0, scoped) | LD1 |
| LY17 | settings: a check box label is not bounded | KILLED (1026 / 1 / 0, scoped) | LS2 |
| LY18 | settings: a check box label takes any number of lines | KILLED (1026 / 1 / 0, scoped) | LS2 |
| LY19 | settings: the state is not bounded by the left column | KILLED (1023 / 4 / 0, scoped) | LS3 (+2 more) |
| LY20 | settings: the count follows the state on its line | KILLED (1000 / 1 / 26, scoped) | LS1 (+25 more) |
| LY21 | settings: the import button keeps 210 whatever its text | KILLED (1014 / 13 / 0, scoped) | LS1 (+11 more) |
| LY22 | settings: the import block is 150 high again | KILLED (1025 / 2 / 0, scoped) | LS2, LY4 |
| LY23 | list: the strip text is one line again | KILLED (1022 / 5 / 0, scoped) | LL2 (+3 more) |
| LY24 | list: the strip keeps 20 whatever its text | KILLED (1023 / 4 / 0, scoped) | LL2 (+2 more) |
| LY25 | list: the rows start 20 under the strip's top whatever its height | KILLED (1024 / 3 / 0, scoped) | LL2 (+1 more) |
| LY26 | list: the empty window never grows | KILLED (1025 / 2 / 0, scoped) | LL3, LL7 |
| LY27 | list: the import line is not bounded | KILLED (1024 / 3 / 0, scoped) | LL3 (+1 more) |
| LY28 | list: the import area only as wide as the copy | KILLED (1025 / 2 / 0, scoped) | LL3, ListWindow LB building (lazy, LB7 |
| LY29 | list: the disabled Options tooltip does not wrap | KILLED (1025 / 2 / 0, scoped) | LL5 |
| LY30 | list: the import area refreshed after the layout (the window does not count its line) | KILLED (1025 / 2 / 0, scoped) | LL3, LL7 |
| LY31 | text model: no character is wide | KILLED (1025 / 2 / 0, scoped) | TX2, TX4 |
| LY32 | text model: Latin advance 0.5 | KILLED (1019 / 8 / 0, scoped) | TX2, TX3 (+6 more) |
| LY33 | text model: the small font 10 in zhCN, not 15 | KILLED (1025 / 2 / 0, scoped) | TX1, FS1 |
| LY34 | fake.rect: a centre counts as an edge | KILLED (979 / 48 / 0, scoped) | RC5, LN1 (+46 more) |
| LY35 | fake.rect: a FontString's width ignores SetWidth | KILLED (1014 / 13 / 0, scoped) | RC6, LA1 (+11 more) |
| LY36 | FontString: SetMaxLines ignored | KILLED (1023 / 4 / 0, scoped) | FS2, LO2 (+2 more) |
| LY37 | FontString: a cut no-wrap line is not truncated | KILLED (1025 / 2 / 0, scoped) | FS2, LO1 |
| LY38 | FontString: an explicit height does not cap the lines | KILLED (1026 / 1 / 0, scoped) | FS2 |
| LY39 | FontString: GetStringHeight wraps at the anchored width | KILLED (1026 / 1 / 0, scoped) | FS2 |
| LY40 | layout.inside: the window is not checked | KILLED (1026 / 1 / 0, scoped) | LA1 |
| LY41 | layout.inside: a check box label held by its button | KILLED (1006 / 21 / 0, scoped) | LA1, LS1 (+19 more) |
| LY42 | layout.apart: rects, not drawn boxes | KILLED (1026 / 1 / 0, scoped) | LA2 |
| LY43 | layout.tooltip: no gap in a double line | KILLED (1026 / 1 / 0, scoped) | LA3 |
| LY44 | layout.tooltip: line 1 in the body font | KILLED (1026 / 1 / 0, scoped) | LA3 |
| LY45 | pseudo long: +30%, not +40% | KILLED (1025 / 2 / 0, scoped) | PS1, PS3 |
| LY46 | pseudo: plain conversions (%s, %d) are rewritten as words | KILLED (1022 / 5 / 0, scoped) | PS1, PS2 (+3 more) |
| LY47 | pseudo cjk: a short word may vanish | KILLED (1026 / 1 / 0, scoped) | PS2 |
| LY48 | ui.load registers the strings after every file | KILLED (1024 / 3 / 0, scoped) | LA5, LO2 (+1 more) |
| LY49 | ui.load does not set fake.locale | KILLED (1024 / 3 / 0, scoped) | FS1, LA5 (+1 more) |
| LY50 | tooltip SetText drops wrap | KILLED (1024 / 3 / 0, scoped) | LA3, LL5 (+1 more) |
| LY51 | the import result popup gets a fixed height | KILLED (1023 / 4 / 0, scoped) | LD1, LD2 (+2 more) |
| LY52 | settings: the state takes any number of lines | KILLED (1026 / 1 / 0, scoped) | LY3 |
| LY53 | settings: the count wraps | KILLED (1026 / 1 / 0, scoped) | LY3 |
| LY54 | list: the import area keeps 26 whatever its line | KILLED (1022 / 5 / 0, scoped) | LL3 (+3 more) |
| LY55 | list: the empty heading is not bounded | KILLED (1025 / 2 / 0, scoped) | LL7, ListWindow LB building (lazy, LB7 |
| LY56 | list: the import line takes any number of lines | KILLED (1026 / 1 / 0, scoped) | ListWindow LB building (lazy, LB7 |
| LY57 | text model: no slack (an anchored width wraps its own text) | KILLED (1019 / 8 / 0, scoped) | TX4, LS1 (+6 more) |
| LY58 | ScrollBox fake: the scroll target has no points | KILLED (1020 / 0 / 7, scoped) | LL1, LL2 (+5 more) |
| LY59 | Settings fake: the canvas 22 short of the panel's right is 2 | KILLED (1026 / 1 / 0, scoped) | RC9 |
| LY60 | UIPanelButtonTemplate: its Text on the button's left edge | KILLED (1026 / 1 / 0, scoped) | RC8 |
| LY61 | PortraitFrameTemplate: TitleText 15 under its container's top | KILLED (999 / 28 / 0, scoped) | RC8, LN1 (+26 more) |
| LY62 | layout.inside: a text lower than its lines passes | KILLED (1026 / 1 / 0, scoped) | LA1 |
| LY63 | layout.profiles: no translation file joins | KILLED (1026 / 1 / 0, scoped) | LA4 |
| LY64 | pseudo: Russian gets English plural forms | KILLED (1026 / 1 / 0, scoped) | PS3 |
| LY65 | layout.drawn: every text drawn from its left edge | KILLED (1026 / 1 / 0, scoped) | LA2 |
| LY66 | empty content: the heading 60 down, not 70 (executor probe Q01) | KILLED (1026 / 1 / 0, scoped) | LL7 |
| LY67 | empty content: no gap over the import area (executor probe Q02) | KILLED (1026 / 1 / 0, scoped) | LL7 |
| LY68 | empty content: no margin under the last part (executor probe Q03) | KILLED (1026 / 1 / 0, scoped) | LL7 |
| LY69 | strip: no padding round its text (executor probe Q06) | KILLED (1024 / 3 / 0, scoped) | LL2 (+1 more) |
| LY70 | gold labels end 6 from the edge (executor probe Q09) | KILLED (1026 / 1 / 0, scoped) | LO1 |
| LY71 | dates end 6 from the edge (executor probe Q10) | KILLED (1026 / 1 / 0, scoped) | LO1 |
| LY72 | Note label touches the counter (executor probe Q11) | KILLED (1026 / 1 / 0, scoped) | LO1 |
| LY73 | drawn: vertical justify ignored (middle) (executor probe Q19) | KILLED (1026 / 1 / 0, scoped) | LA2 |

The plan's prototype expected LO2 to kill LY01 and LS2 to kill LY22, LY28 and LY55; on the merged code they
died only to exact-point pins (NS1, settings LY4, list LB7). LO3 (two status-label lines in koKR's 11-unit
font end exactly at the button's bottom), a longer LS2 reason, the import button inside its area (LL3) and
a long empty-state heading (LL7) now kill them by behaviour. LY59 (the Settings canvas geometry) survived
everything; RC9 pins Blizzard's 665 x 601 container.

### Validation iteration 1: the test-quality review's survivors (LY74-LY96)

The review's mutants left the alignment of the new code, `layout.inside`'s vertical and left terms and
the wrapped tooltip line unpinned (reviewer A02, A03, A06, A52, B40-B42, D01, B45, B48). None showed a
production defect: each mutant changed correct code (the labels name `LEFT`, the helper does measure
all four edges), so the fix is the specs. "Before" is the catalog entry run against the specs as they
were (999 green on the nine scoped specs; the whole suite, 3498 green, for LY78-LY86 and LY90), "After"
the same run with the new specs (1010 green). LY74-LY77 are the reviewer's A03, A02, A06 and A52, which
survived the whole suite in the review.

| Mutant | Bug | Before | After | Killed by |
| --- | --- | --- | --- | --- |
| LY74 | gold labels: no SetJustifyH (centred, reviewer A03) | SURVIVED (scoped) | KILLED (1007 / 3 / 0) | LN4, NB6 |
| LY75 | gold labels: right-justified (reviewer A02) | SURVIVED (scoped) | KILLED (1007 / 3 / 0) | LN4, NB6 |
| LY76 | dates line: no SetJustifyH (centred, reviewer A06) | SURVIVED (scoped) | KILLED (1008 / 2 / 0) | LN4, NB6 |
| LY77 | check box label: no SetJustifyH (centred, reviewer A52) | SURVIVED (scoped) | KILLED (1007 / 3 / 0) | LS5, TG8 |
| LY78 | check box label: right-justified | SURVIVED (whole suite) | KILLED (1007 / 3 / 0) | LS5, TG8 |
| LY79 | empty state heading: left-justified, not centred | SURVIVED (whole suite) | KILLED (1007 / 3 / 0) | LL3b, LB7 |
| LY80 | empty state copy: left-justified, not centred | SURVIVED (whole suite) | KILLED (1007 / 3 / 0) | LL3b, LB7 |
| LY81 | empty state import line: left-justified, not centred | SURVIVED (whole suite) | KILLED (1007 / 3 / 0) | LL3b, LB7 |
| LY82 | layout.inside: nothing below the parent's bottom (reviewer B40) | SURVIVED (whole suite) | KILLED (1007 / 3 / 0) | LA1b, LA1c, LA1d |
| LY83 | layout.inside: nothing above the parent's top (reviewer B41) | SURVIVED (whole suite) | KILLED (1008 / 2 / 0) | LA1b, LA1c |
| LY84 | layout.inside: nothing left of the parent's left (reviewer B42) | SURVIVED (whole suite) | KILLED (1008 / 2 / 0) | LA1b, LA1c |
| LY85 | layout.inside: only the horizontal terms (reviewer D01) | SURVIVED (whole suite) | KILLED (1007 / 3 / 0) | LA1b, LA1c, LA1d |
| LY86 | layout.inside: a 1-unit overflow passes | SURVIVED (whole suite) | KILLED (1009 / 1 / 0) | LA1d |
| LY87 | empty window grows for the heading and copy, not for the import area | KILLED (997 / 2 / 0) | KILLED (1008 / 2 / 0) | LL3, LL7 |
| LY88 | Note counter ends 10 in from the window's left edge | KILLED (983 / 1 / 15) | KILLED (992 / 1 / 17) | LN1, LN4, LO1-LO3, NB6 |
| LY89 | layout.tooltip: a wrapped line's word never measured | no code | KILLED (1009 / 1 / 0) | LA3b |
| LY90 | layout.tooltip: the left offset leaves the width (reviewer B48) | SURVIVED (whole suite) | KILLED (1009 / 1 / 0) | LA3b |
| LY91 | layout.tooltip: a wrapped line's left offset leaves its word's width | no code | KILLED (1009 / 1 / 0) | LA3b |
| LY92 | layout.tooltip: a non-wrapping line may be 30 over the cap (reviewer B45) | SURVIVED in the review | KILLED (1009 / 1 / 0) | LA3b |
| LY93 | layout.tooltip: a wrapped line's word may be 30 over the cap | no code | KILLED (1009 / 1 / 0) | LA3b |
| LY94 | text.unbreakable: a wide character joins the word before it | no code | KILLED (1009 / 1 / 0) | TX5 |
| LY95 | text.unbreakable: a space does not end the word | no code | KILLED (992 / 18 / 0) | TX5, LM1, LM2, LH1, LH2, LL5, LA3, LA3b |
| LY96 | settings: the state text starts 300 left of its label | not run (probe added with the specs) | KILLED (72 / 20 / 0, layout spec alone) | LS1, LS2, LY3 |

The specs behind them:

- **Alignment.** NB6 (gold labels, dates), TG8 (check box labels) and LB7 (the empty state keeps the client's
  centre) pin `justifyH` where the others pin it. LN4, LS5 and LL3b state the result in the layout model:
  the drawn left edge of a label equals its region's (a short label centred in its width would not), and the
  empty state's three texts are centred on the inset.
- **`layout.inside`.** LA1b measures a text 20 under its parent's bottom, 15 over its top and 30 left of its
  left edge, each by its amount; LA1c the window's own three edges (a text clean in both is clean); LA1d a
  hair over (EPS / 2) passes and half a unit over does not.
- **Real layouts that depend on those terms.** Run in a scratch copy of the worktree with one term dropped from
  `layout.inside`, scoped to layout_spec alone: without the bottom term LY22 (settings: the import block is
  150 high again) SURVIVES, with it KILLED; without the left term LY96 is killed by one spec (LS2, through the
  overlap check on the overlong label) instead of the 20 failures LS1 (every profile and lock), LS2 and the
  exact-point pin LY3 give with it. LY87 and LY88 die on other checks as well (LL3, LL7; a negative label
  width raises), so they stay as vertical and leftward cases of the real layouts but do not decide the terms.
- **Wrapped tooltip lines.** `layout.tooltip` now also reports a wrapped line whose widest unbreakable run
  (`text.unbreakable`: a word between spaces, or one wide character) plus the line's left offset is over the
  cap. LA3b pins the 41-letter word (270.6 over 268), the 40-letter word with and without a left offset of 8,
  the header font, and, for the non-wrapping lines, the cap without a 30-unit tolerance and the left offset in
  the width (single and double lines). The check found a real fixture defect in LH2: its surname was one
  37-letter word, 284.9 wide in the header font, which no real name is; the name is now 12 + 28 letters (the
  line still wraps, each word fits).

### Re-anchored entries

My edits removed or rewrote the lines these quoted (BADPATCH otherwise). Each keeps its intent on the new
text; where the old rule is gone the entry tests its replacement: FM87/FM88 (charLen and charsEnd became
colLen and colsEnd over one `step`, whose continuation-byte bounds FM85/FM86 cover) now count one column a
character in each; SP22 (the count's separator is gone) puts it back; SP94 (no fixed 150) ends the block
460 up; LW43 follows the restructured empty height (the old line made LW43 equivalent once the empty
window could grow, so the height is now computed once). Scope: the batch above plus init, static,
strict_safe, note_tooltip, tooltip and compat_chattynator specs (1413 tests).

| Mutant | Bug | After |
| --- | --- | --- |
| FM72 | Truncate: a split piece one column short (re-anchored TASK-020: colsEnd) | KILLED (1407 / 6 / 0, scoped) |
| FM75 | Truncate: a full last line keeps all its columns (the ellipsis wraps) (re-anchored TASK-020) | KILLED (1375 / 38 / 0, scoped) |
| FM79 | Truncate: width in bytes, not columns (re-anchored TASK-020) | KILLED (1395 / 18 / 0, scoped) |
| FM80 | Truncate: a cut splits a UTF-8 character (re-anchored TASK-020: step) | KILLED (1380 / 33 / 0, scoped) |
| FM85 | Truncate: byte 0x80 is no longer a continuation byte (re-anchored TASK-020: step) | KILLED (1400 / 13 / 0, scoped) |
| FM86 | Truncate: byte 0xBF is no longer a continuation byte (re-anchored TASK-020: step) | KILLED (1401 / 12 / 0, scoped) |
| FM87 | Truncate: a word counts one column a character (re-anchored TASK-020: charLen became colLen over step) | KILLED (1401 / 12 / 0, scoped) |
| FM88 | Truncate: a cut counts one column a character (re-anchored TASK-020: charsEnd became colsEnd over step) | KILLED (1402 / 11 / 0, scoped) |
| F22 | the SavedVariables are assigned before the files run (re-anchored TASK-020) | KILLED (1412 / 1 / 0, scoped) |
| F39 | ui.load does not pass the name to the files (re-anchored TASK-020) | KILLED (1411 / 2 / 0, scoped) |
| CH14 | Show: the name in white, not the class colour (re-anchored TASK-020) | KILLED (1410 / 3 / 0, scoped) |
| NW48 | the label 3 below the icon, not 2 (re-anchored TASK-020) | KILLED (1411 / 2 / 0, scoped) |
| NW137 | Note at y150 (re-anchored TASK-020) | KILLED (1412 / 1 / 0, scoped) |
| SP22 | refresh: the count keeps its old leading separator on its own line (re-anchored TASK-020: the separator went) | KILLED (1406 / 7 / 0, scoped) |
| SP86 | layout: the import block's right edge 160 from the canvas edge, not 16 (re-anchored TASK-020) | KILLED (1412 / 1 / 0, scoped) |
| SP94 | layout: the import block ends 460 up, too short for its lines (re-anchored TASK-020: no fixed 150) | KILLED (1398 / 15 / 0, scoped) |
| SP95 | layout: the count touches the state's last line (gap 0, not 4) (re-anchored TASK-020) | KILLED (1412 / 1 / 0, scoped) |
| SP96 | layout: the state touches the Status label (gap 0, not 10) (re-anchored TASK-020) | KILLED (1412 / 1 / 0, scoped) |
| LW42 | layout: the strip does not push the rows down (re-anchored TASK-020) | KILLED (1407 / 6 / 0, scoped) |
| LW101 | render: the empty state falls through to the filter (no-match hint over it) (re-anchored TASK-020) | KILLED (1407 / 6 / 0, scoped) |
| LW122 | placement: strip.Text:SetWidth(STRIP_TEXT) dropped (re-anchored TASK-020: was its RIGHT point) | KILLED (1409 / 4 / 0, scoped) |
| LW124 | placement: strip.Text:SetMaxLines(2) dropped (re-anchored TASK-020: was SetWordWrap(false)) | KILLED (1411 / 2 / 0, scoped) |
| LW129 | placement: empty.Text:SetWidth(AREA_LINE) dropped (re-anchored TASK-020) | KILLED (1408 / 5 / 0, scoped) |
| LW131 | placement: the import area's SetSize dropped (re-anchored TASK-020: was 280 x 40) | KILLED (1408 / 5 / 0, scoped) |
| LW43 | layout: the empty state keeps the list's height (re-anchored TASK-020) | KILLED (1408 / 5 / 0, scoped) |

### Families rerun on the changed specs

The NW, SP, LW and CH families and every Truncate FM mutant (587) ran through a targeted TAP pass (each
family on its own spec plus layout_spec). 548 failed there; the other 39 are killed by specs outside that
target (LW43, re-anchored above, among them) and were run through `tools/mutate.sh` with the wider scope: CH63, CH80-CH82, CH85, CH87, CH92-CH94,
CH96, CH97, SP37, SP57, SP58, SP62-SP75, SP77-SP79, SP123, LW78, LW79, LW83, LW87, LW88, LW138 (with
window_position_spec): 38 / 38 killed. SP37 (the import button's 210 minimum) had become unkillable once
the button fits its text, as the English label is wider than 170 in the model: LS4 (a short label keeps
210) kills it. FM66 first read as a survivor: the targeted script's TAP parser dropped test names holding a
newline (the corpus row `"a\n\n\nb"`); it is killed.

### Fresh probes (the executor's)

- **Range edges (PR01-PR48, a scratch catalog):** each of the twelve wide ranges' first code point moved up
  one and its last down one, in `Format.lua` and in `text.lua`: 48 / 48 killed by the boundary specs both
  files now share (`spec/helpers/wide.lua`: each range's edges two columns / one font height, a narrow code
  point outside each edge one column / 0.55).
- **Layout (Q01-Q20):**

| Probe | Bug | After | Killed by |
| --- | --- | --- | --- |
| Q01 | empty content: the heading 60 down, not 70 | SURVIVED, then KILLED | LL7 (the grown window's last part 12 above the inset's bottom); catalog LY66 |
| Q02 | empty content: no gap over the import area | SURVIVED, then KILLED | LL7; catalog LY67 |
| Q03 | empty content: no margin under the last part | SURVIVED, then KILLED | LL7; catalog LY68 |
| Q04 | import area: no gap between button and line | KILLED | LL3 |
| Q05 | strip text 372 wide, past the strip's end | KILLED | LL2 |
| Q06 | strip: no padding round its text | SURVIVED, then KILLED | LL2 (strip = max(20, text + 8)); catalog LY69 |
| Q07 | check box labels 300 wide | KILLED | LS3 |
| Q08 | state bounded 4 short of the middle | KILLED | LS3 |
| Q09 | gold labels end 6 from the edge | SURVIVED, then KILLED | LO1 (cut at the 16-unit gutter); catalog LY70 |
| Q10 | dates end 6 from the edge | SURVIVED, then KILLED | LO1; catalog LY71 |
| Q11 | Note label touches the counter | SURVIVED, then KILLED | LO1 (8 short of the counter); catalog LY72 |
| Q12 | colsEnd: every split takes the whole rest | KILLED | LH3 |
| Q13 | colsEnd: a character ending at the edge does not fit | KILLED | format corpus, chat hover |
| Q14 | layout EPS 5 | KILLED | LA1, LA2 |
| Q15 | textLayout ignores the anchored width | KILLED | FS2, LO1 |
| Q16 | rect: a FontString's height ignores its wrap width | KILLED | RC6, LL3 |
| Q17 | text: a space is no break | KILLED | TX4 |
| Q18 | text: wide characters do not break | KILLED | TX4 |
| Q19 | drawn: vertical justify ignored | SURVIVED, then KILLED | LA2 (a TOP- and a BOTTOM-justified line); catalog LY73 |
| Q20 | the empty window measured from the list's top | KILLED | LL3 |

### Equivalent mutants (not in the catalog)

- `step`'s `j - i < 3` guard dropped: a truncated 3-byte sequence decodes from fewer bytes to at most
  0x3FF, below every wide range.
- `b % (b >= 0xF0 and 8 or 16)` as `b % 16`: valid 4-byte leads are F0-F4, where both give the same value.
- `b < 0xE0` as `b < 0xC0`: a 2-byte character decodes below 0x800, in no wide range.
- `cp <= 0x9FFF` as `cp <= 0xA000`: 0xA000 starts the next (Yi) range.
- `layout.load` keeping translation files in a pseudo profile: no `Locales/<code>.lua` exists before
  TASK-019, so the file list is the same; it becomes observable (and must be killed) when TASK-019 merges.
  TASK-019 merged: it is now catalog entry TR65 and KILLED (text_spec LA5 first).

### Departures from the task, and the model's stated parts

- **Line height = the font height**, not the task's 1.25 x the size (CJK 1.3 x 1.25 x). Blizzard's own
  layout counts lines as the font height plus explicit spacing (`GameTooltip_InsertFrame`,
  SharedTooltipTemplates.lua:203-221; TitleText 5 down a 20-high container holds GameFontNormal's 15 in
  zhCN, SharedUIPanelTemplates.xml:600-616). With 1.25 x the model claimed Blizzard's own title overflows in
  zhCN. Heights are Fonts.xml's per alphabet (koKR 11 / zhCN 15 for the small font against roman 10), and
  the pessimism lives in the pseudo-locales (+40%; CJK 0.45 glyphs an English character at zhCN heights).
- **DESIGN.md Localization gains six bullets** stating these layouts (the task asked only to honor DESIGN);
  the Settings status line moves the count under the state, and the import button's 200-210 becomes a
  default width rather than a cap. Recorded in specs/architecture/04-components/ui-layer.md as well.
- **The English import button is 218.2 in the model** (27 x 0.55 x 12 + 40), not the plan's "210 in
  English": FitToText decides; the real Friz Quadrata width is checked in game (TASK-021).
- Stated, not measured: the 0.55 / 1.0 advances, the 20-unit double-line gap, the client's wrapped-tooltip
  width, menu widths and StaticPopup geometry (the client sizes them). TASK-021's checklist calibrates them.
## Mutants added by TASK-019

The translations (TR01-TR19, TR37, TR39, TR41, TR42: the ten `PlayerCodex/Locales/<code>.lua`
tables and the TOC), the new locale checks in `spec/helpers/locale_check.lua` (TR20-TR36,
TR43: English left, escapes, exclamation marks, the KEEP list's stale entries), a DESIGN.md
fixed string reworded in code (TR18, `UI/Dialogs.lua`) and the slash reply prefix, now a key
of its own built when the reply is printed (TR38, TR40, `Integrations/Slash.lua`).
TR01-TR36 are the plan's catalog re-anchored to the final files; TR37-TR41 pin what the plan
left out (the French no-break space before the prefix's colon, the prefix built at call time,
the CJK full-width punctuation); TR42 and TR43 are executor probes that first SURVIVED.
TR44-TR64 are the test-quality review's survivors (names, escapes, esMX, terms, plural forms), see
"Validation iteration 1" below.

SL16 ("say: no addon prefix") and SL35 ("the prefix is not Blizzard Gold") quoted the old
`local PREFIX = …` line and `print(PREFIX .. text)`; both now quote the new `say` body (same
bug, unique anchor) and are KILLED. Every mutant on the two edited files (C01-C36 on
locale_check.lua; SL01-SL36 and SL38-SL40 on Slash.lua, SL16 and SL35 included) was rerun: 75 / 75 killed.
The translation files now load in init_spec's `boot()` (every file before Init): IN01-IN54
rerun scoped (280-test baseline): 54 / 54 killed.

How they were run: `MUTATE_SPECS` scoped to locale_keys, locale_wiring, the locale_check
harness, sanity, purity, slash and static (about 420 tests), two parallel groups. TR03, TR11,
TR13, TR18, SL16 and SL35 were rerun on the whole suite (3437 tests): all killed. The killing
tests come from a TAP run of the covering specs (falling back to the whole suite).

| Mutant | Bug | After | Killed by |
| --- | --- | --- | --- |
| TR01 | deDE: a translation left in English | KILLED (419 / 1 / 0) | locale_keys_spec: Locale files of the addon have exactly the source keys, matching placeholders and plural forms, valid escapes, no exclamation mark and no English left |
| TR02 | ruRU: Latin letters in a translation | KILLED (419 / 1 / 0) | locale_keys_spec: Locale files of the addon have exactly the source keys, matching placeholders and plural forms, valid escapes, no exclamation mark and no English left |
| TR03 | koKR: a key missing | KILLED (416 / 4 / 0); KILLED whole suite (3433 / 4 / 0) | locale_keys_spec: Locale files of the addon have exactly the source keys, matching placeholders and plural forms, valid escapes, no exclamation mark and no English left; locale_wiring_spec: Locale wiring WT2 gives every key its registered koKR text through L and Locale.plural +2 more |
| TR04 | zhCN: a stale key | KILLED (419 / 1 / 0) | locale_keys_spec: Locale files of the addon have exactly the source keys, matching placeholders and plural forms, valid escapes, no exclamation mark and no English left |
| TR05 | frFR: the name placeholder dropped | KILLED (419 / 1 / 0) | locale_keys_spec: Locale files of the addon have exactly the source keys, matching placeholders and plural forms, valid escapes, no exclamation mark and no English left |
| TR06 | koKR: a position used twice | KILLED (419 / 1 / 0) | locale_keys_spec: Locale files of the addon have exactly the source keys, matching placeholders and plural forms, valid escapes, no exclamation mark and no English left |
| TR07 | ruRU: other instead of few | KILLED (418 / 1 / 1) | locale_keys_spec: Locale files of the addon have exactly the source keys, matching placeholders and plural forms, valid escapes, no exclamation mark and no English left; locale_wiring_spec: Locale wiring WT2 gives every key its registered ruRU text through L and Locale.plural |
| TR08 | itIT: an exclamation mark | KILLED (419 / 1 / 0) | locale_keys_spec: Locale files of the addon have exactly the source keys, matching placeholders and plural forms, valid escapes, no exclamation mark and no English left |
| TR09 | ptBR: a colour code the key lacks | KILLED (419 / 1 / 0) | locale_keys_spec: Locale files of the addon have exactly the source keys, matching placeholders and plural forms, valid escapes, no exclamation mark and no English left |
| TR10 | esMX: gated on the table code, so the overrides never register | KILLED (418 / 2 / 0) | locale_wiring_spec: Locale wiring WT3 lets esMX override the shared Spanish table and leaves esES on it; locale_wiring_spec: Locale wiring WT3b lets esMX register only overrides that differ from the shared Spanish table |
| TR11 | esES: registered under esES, so esMX lacks the shared table | KILLED (414 / 6 / 0); KILLED whole suite (3431 / 6 / 0) | locale_keys_spec: Locale files of the addon have exactly the source keys, matching placeholders and plural forms, valid escapes, no exclamation mark and no English left; locale_wiring_spec: Locale wiring WT2 gives every key its registered esMX text through L and Locale.plural +4 more |
| TR12 | deDE: gated on another locale | KILLED (414 / 6 / 0) | locale_keys_spec: Locale files of the addon have exactly the source keys, matching placeholders and plural forms, valid escapes, no exclamation mark and no English left; locale_wiring_spec: Locale wiring WT2 gives every key its registered deDE text through L and Locale.plural +4 more |
| TR13 | zhTW is not in the TOC | KILLED (414 / 6 / 0); KILLED whole suite (3431 / 6 / 0) | locale_wiring_spec: Locale wiring WT1 are the 10 translation files, listed in the TOC right after Locale.lua (Spanish before Mexican); locale_wiring_spec: Locale on each client (zhTW) CL1 sees zhTW text and no English in the note window, its popups, the menu and the slash replies +4 more |
| TR14 | esMX loads before esES (the shared table wins) | KILLED (418 / 2 / 0) | locale_wiring_spec: Locale wiring WT1 are the 10 translation files, listed in the TOC right after Locale.lua (Spanish before Mexican); locale_wiring_spec: Locale on each client (esMX) CL2 sees esMX text and no English in the list window, the settings panel and the paused strip |
| TR15 | deDE's Notes left in English | KILLED (419 / 1 / 0) | locale_keys_spec: Locale keys in the addon TN1 translate the TOC's Notes in every locale, keep the Title, and add no exclamation mark |
| TR16 | frFR's Title translated | KILLED (419 / 1 / 0) | locale_keys_spec: Locale keys in the addon TN1 translate the TOC's Notes in every locale, keep the Title, and add no exclamation mark |
| TR17 | an exclamation mark in the enUS Notes | KILLED (419 / 1 / 0) | locale_keys_spec: Locale keys in the addon EX1 hold no exclamation mark in any enUS source text: keys, English plural forms and the TOC's Title and Notes |
| TR18 | a DESIGN.md fixed string reworded in code | KILLED (397 / 23 / 0); KILLED whole suite (3408 / 29 / 0) | locale_keys_spec: Locale keys in the addon include the note window's and the popups' strings; locale_keys_spec: Locale keys in the addon FS1 make every DESIGN.md fixed string a key, so every locale must translate it +21 more |
| TR19 | esMX: an override equal to the shared table | KILLED (419 / 1 / 0) | locale_wiring_spec: Locale wiring WT3b lets esMX register only overrides that differ from the shared Spanish table |
| TR20 | englishLeft: words of five letters or more only | KILLED (417 / 3 / 0) | locale_keys_spec: Locale files of the addon have exactly the source keys, matching placeholders and plural forms, valid escapes, no exclamation mark and no English left; locale_check_spec: locale check: English left in a translation finds an English word of four letters or more that the key has, in a Latin-script locale +1 more |
| TR21 | englishLeft: case-sensitive words | KILLED (414 / 6 / 0) | locale_keys_spec: Locale files of the addon have exactly the source keys, matching placeholders and plural forms, valid escapes, no exclamation mark and no English left; locale_check_spec: locale check: English left in a translation finds an English word of four letters or more that the key has, in a Latin-script locale +4 more |
| TR22 | englishLeft: the names are not removed | KILLED (417 / 3 / 0) | locale_keys_spec: Locale files of the addon have exactly the source keys, matching placeholders and plural forms, valid escapes, no exclamation mark and no English left; locale_check_spec: locale check: English left in a translation ignores case, words under four letters, the names, conversions and escapes +1 more |
| TR23 | englishLeft: every locale judged as Latin script | KILLED (418 / 2 / 0) | locale_keys_spec: Locale files of the addon have exactly the source keys, matching placeholders and plural forms, valid escapes, no exclamation mark and no English left; locale_check_spec: locale check: English left in a translation allows no Latin letter in ruRU, koKR, zhCN and zhTW beyond the names and KEEP tokens, case-sensitive |
| TR24 | englishLeft: KEEP ignored for other scripts | KILLED (418 / 2 / 0) | locale_keys_spec: Locale files of the addon have exactly the source keys, matching placeholders and plural forms, valid escapes, no exclamation mark and no English left; locale_check_spec: locale check: English left in a translation allows no Latin letter in ruRU, koKR, zhCN and zhTW beyond the names and KEEP tokens, case-sensitive |
| TR25 | englishLeft: a short English text is never judged | KILLED (417 / 3 / 0) | locale_keys_spec: Locale files of the addon have exactly the source keys, matching placeholders and plural forms, valid escapes, no exclamation mark and no English left; locale_check_spec: locale check: English left in a translation judges a short English text (no word of four letters) as a whole, case and all +1 more |
| TR26 | englishLeft: a KEEP word is not marked used | KILLED (417 / 3 / 0) | locale_keys_spec: Locale files of the addon have exactly the source keys, matching placeholders and plural forms, valid escapes, no exclamation mark and no English left; locale_check_spec: locale check: English left in a translation lets a KEEP word through and marks it used; any other word still counts +1 more |
| TR27 | escapes: a doubled pipe is not an escape | KILLED (419 / 1 / 0) | locale_check_spec: locale check: escapes and exclamation marks accepts the key's own escape sequences in any order, and a doubled pipe |
| TR28 | escapeProblem: line breaks not compared | KILLED (419 / 1 / 0) | locale_check_spec: locale check: escapes and exclamation marks rejects an escape the key lacks, a lost one, a stray pipe and a changed line count |
| TR29 | exclaims: the full-width form missed | KILLED (419 / 1 / 0) | locale_check_spec: locale check: escapes and exclamation marks finds !, ¡ and the full-width ！ |
| TR30 | exclaims: the Spanish form missed | KILLED (419 / 1 / 0) | locale_check_spec: locale check: escapes and exclamation marks finds !, ¡ and the full-width ！ |
| TR31 | textProblems: exclamation marks not checked | KILLED (419 / 1 / 0) | locale_check_spec: locale check: translation policy over a tree reports English left, an escape and an exclamation mark, each once, with the file and the key |
| TR32 | textProblems: escapes not checked | KILLED (419 / 1 / 0) | locale_check_spec: locale check: translation policy over a tree reports English left, an escape and an exclamation mark, each once, with the file and the key |
| TR33 | checkLocales: stale KEEP entries never reported | KILLED (419 / 1 / 0) | locale_check_spec: locale check: translation policy over a tree passes a KEEP word and reports a KEEP entry no translation needs as stale |
| TR34 | plural forms judged against the key, not the English forms | KILLED (419 / 1 / 0) | locale_keys_spec: Locale files of the addon have exactly the source keys, matching placeholders and plural forms, valid escapes, no exclamation mark and no English left |
| TR35 | NAMES: Blizzard counts as English | KILLED (419 / 1 / 0) | locale_keys_spec: Locale files of the addon have exactly the source keys, matching placeholders and plural forms, valid escapes, no exclamation mark and no English left |
| TR36 | LATIN: ptBR judged as another script | KILLED (418 / 2 / 0) | locale_keys_spec: Locale keys in the addon TN1 translate the TOC's Notes in every locale, keep the Title, and add no exclamation mark; locale_keys_spec: Locale files of the addon have exactly the source keys, matching placeholders and plural forms, valid escapes, no exclamation mark and no English left |
| TR37 | frFR: the slash prefix without the no-break space before its colon | KILLED (419 / 1 / 0) | locale_keys_spec: Locale files of the addon FR1 put a no-break space before every French colon, question mark and semicolon, the slash prefix included |
| TR38 | say: the prefix built once at file load (a later locale switch never reaches it) | KILLED (419 / 1 / 0) | slash_spec: Slash printing prints its replies through L and Locale.format (PR3) |
| TR39 | frFR: a plain space before a question mark | KILLED (419 / 1 / 0) | locale_keys_spec: Locale files of the addon FR1 put a no-break space before every French colon, question mark and semicolon, the slash prefix included |
| TR40 | say: the untranslated prefix (English colon on every client) | KILLED (415 / 5 / 0) | locale_keys_spec: Locale files of the addon have exactly the source keys, matching placeholders and plural forms, valid escapes, no exclamation mark and no English left; locale_wiring_spec: Locale on each client (frFR) CL1 sees frFR text and no English in the note window, its popups, the menu and the slash replies +3 more |
| TR41 | zhCN: the slash prefix with an ASCII colon | KILLED (876 / 1 / 0) | locale_keys_spec: Locale files of the addon CJ1 write Chinese punctuation full-width: no ASCII colon, comma, question mark, semicolon or parenthesis |
| TR42 | deDE: the gate reads ns.Locale.code without checking ns.Locale (an error when Locale.lua failed) | KILLED (421 / 1 / 0) | locale_wiring_spec: Locale wiring WT5 load every translation file without error into a namespace that has no Locale |
| TR43 | escapes: the list is not sorted (two colour codes in swapped order differ) | KILLED (421 / 1 / 0) | locale_check_spec: locale check: escapes and exclamation marks accepts the key's own escape sequences in any order, and a doubled pipe |
| TR44 | escapes: compared by count only (a colour code swapped for another passes) | KILLED (371 / 2 / 0) | locale_check_spec: escapes: an escape that is another one of the same kind or of another kind, count unchanged; a hyperlink and an atlas as one escape each |
| TR45 | escapes: the |H...|h hyperlink pattern removed (a hyperlink reads as a stray pipe) | KILLED (372 / 1 / 0) | locale_check_spec: a hyperlink and an atlas as one escape each, in any order |
| TR46 | stringProblems: positional conversions allowed only for a key with two or more | KILLED (372 / 1 / 0) | locale_check_spec: accepts one positional conversion for a one-conversion plain key |
| TR47 | esMX: the boss encounter override dropped | KILLED (372 / 1 / 0) | locale_wiring_spec WT3b: exactly the regional overrides |
| TR48 | esMX: the status icons override dropped | KILLED (372 / 1 / 0) | locale_wiring_spec WT3b |
| TR49 | esMX: gated on any client that has a Locale (registers for every client) | KILLED (372 / 1 / 0) | locale_wiring_spec WT3c: the esMX overrides for the esMX client alone |
| TR50 | deDE: Delete reads Speichern (the same text as Save) | KILLED (372 / 1 / 0) | locale_keys_spec TM1: the Blizzard-sourced terms |
| TR51 | deDE: the Character Notes name translated in the import label | KILLED (371 / 2 / 0) | locale_keys_spec: the files case (a name not kept as written), NM1 |
| TR52 | deDE: the example command translated | KILLED (371 / 2 / 0) | the files case, NM1 |
| TR53 | deDE: /reload translated | KILLED (371 / 2 / 0) | the files case, NM1 |
| TR54 | zhCN: the example name translated | KILLED (371 / 2 / 0) | the files case, NM1 |
| TR55 | ruRU: the few and many texts of %d notes swapped | KILLED (372 / 1 / 0) | locale_keys_spec PL1: each plural form's text under its own form |
| TR56 | deDE: the one and other texts of %d days ago swapped | KILLED (372 / 1 / 0) | PL1 |
| TR57 | nameProblems: a name one too many is no problem (only a lost name counts) | KILLED (372 / 1 / 0) | locale_check_spec: names: counts each name |
| TR58 | nameProblems: only whether a name is present, not how many times | KILLED (372 / 1 / 0) | locale_check_spec: names: counts each name |
| TR59 | nameProblems: Blizzard has no native writing in koKR, zhCN and zhTW | KILLED (371 / 2 / 0) | locale_check_spec: names: Blizzard in Korean and Chinese; the files case |
| TR60 | textProblems: names are not checked | KILLED (371 / 2 / 0) | locale_check_spec: names over a tree (a text, a plural form) |
| TR61 | pluralProblems: a form is judged against both English forms joined (a name counts twice) | KILLED (372 / 1 / 0) | locale_check_spec: a name inside a plural form, against the form's own English |
| TR62 | LC.NAMES: /reload is not a name | KILLED (368 / 5 / 0) | locale_check_spec: names: the documented exception and the list; the files case; NM1 |
| TR63 | nameProblems: Blizzard has the wrong native writing in Korean | KILLED (369 / 4 / 0) | locale_check_spec: names: Blizzard in Korean and Chinese; the files case; NM1 |
| TR64 | deDE: the addon name translated (the list title key) | KILLED (371 / 2 / 0) | the files case, NM1 |
| TR65 | layout.load: a pseudo profile keeps the translation files (the real deDE table overwrites the pseudo strings) | KILLED (506 / 5 / 1 on layout_spec; 27 / 1 on text_spec) | text_spec LA5 (a pseudo profile is what the window shows); layout_spec LY specs in the long profile |
| SL16 | say: no addon prefix | KILLED (396 / 24 / 0); KILLED whole suite (3413 / 24 / 0) | locale_keys_spec: Locale files of the addon have exactly the source keys, matching placeholders and plural forms, valid escapes, no exclamation mark and no English left; locale_wiring_spec: Locale on each client (deDE) CL1 sees deDE text and no English in the note window, its popups, the menu and the slash replies +22 more |
| SL35 | the prefix is not Blizzard Gold | KILLED (397 / 23 / 0); KILLED whole suite (3414 / 23 / 0) | locale_wiring_spec: Locale on each client (deDE) CL1 sees deDE text and no English in the note window, its popups, the menu and the slash replies; locale_wiring_spec: Locale on each client (frFR) CL1 sees frFR text and no English in the note window, its popups, the menu and the slash replies +21 more |

### Fresh probes (not in the catalog unless noted)

| Probe | Mutation | Result |
| --- | --- | --- |
| PR01 | `LC.CODES` without zhTW | KILLED (7 failing: WT1, TN1, the files case) |
| PR02 | NoteWindow's Positive label read untranslated (`Locale.bare`) at file load | KILLED (10 failing: CL1 on every client, the lint) |
| PR03 | `/reload` dropped from `LC.NAMES` | KILLED (the files case: "reload" left in every Latin locale) |
| PR04 | `Locale.register` ignores the client code (the esMX overrides never register) | KILLED (WT3, WT3b, CL esMX) |
| PR05 | esES gated on `Locale.client == "esES"` (esMX gets no shared table) | KILLED (the files case: esMX misses keys; WT2, CL esMX) |
| PR06 | deDE's gate without its `ns.Locale and` half | SURVIVED, then pinned: WT5 (no cascade error when Locale.lua failed) and TR42 |
| PR07 | `escapes` returns its list unsorted | SURVIVED, then pinned: a harness case with two colour codes swapped, and TR43 |
| PR09 | ruRU "%d days ago" many form written as the few form | SURVIVED: a content error, not a checkable rule (see Limits) |
| PR10 | frFR "Neutral" left in English | KILLED (the files case) |

Manual probes during the TDD steps (each reverted): deDE "Search notes" left in English
(files case), `Locales\deDE.lua` moved below `UI\ListWindow.lua` (WT1, CL1 deDE: the labels
read at load), the koKR gate on a wrong code (files case, WT2, CL koKR), ListWindow's labels
as literals (the lint).

### Equivalent mutants (not in the catalog)

- `%a` in `LC.englishLeft` is ASCII by design: an accented letter splits a word, and a
  non-ASCII word is never English.

### Limits

- The checks prove form, not meaning: every key present, placeholders, plural forms, no
  English left, no exclamation mark, escapes, French and Chinese punctuation. A wrong but
  well-formed translation (PR09) passes; native-speaker review through
  `docs/localization/glossary.md` is the guard there. TM1 and PL1 pin the ten
  GlobalStrings-sourced terms and every plural form of two keys, so the swaps the review
  found (Delete as Save, one/other, few/many) fail; any other term is still unchecked.
- `locale_wiring_spec`'s English sweep treats a piece that any of the client's own texts
  holds as a cognate, so English left inside the client's own table is the files case's job
  (`LC.englishLeft`), not CL's. CL proves the wiring: no English fallback reaches a surface.

### Validation iteration 1: the test-quality review's survivors (TR44-TR64)

The review (60 of 94 fresh mutants, scoped runs on the 351-test baseline) left these alive, all
alive on the 7-spec scope: the names every translation must keep (V23-V26, V29), the
escape identity (W15, W14), the esMX override set (V20, V21), the term and plural-form swaps
(V22, V27, V28) and a positional rule (W29). Each is catalog entry TR44-TR64 below; the
"Before" run is the catalog entry against the specs as they were (351 green), the "After"
run the same entry with the new specs (373 green). TR51 (V26), TR52 (V24), TR53 (V25),
TR54 (V29) and TR64 (V23) are the names; TR55 (V27) and TR56 (V28) the plural forms.

None of them was a defect in a locale file: every translation kept its names, its
escapes and the esMX terms, and the Blizzard terms matched their tags; the specs did not
notice a change. The fix is therefore in the specs and the checker, written first and watched alive:

- **Names** (`LC.nameProblems`, `LC.NATIVE`): each name of `LC.NAMES` must be in a
  translation as many times as in its English text (a plural form against its own English form).
  The only exception is the plan's D3: Blizzard in koKR, zhCN and zhTW, written 블리자드 / 暴雪.
  Fixture cases in the harness, the files case on the real tree, NM1 (each name is in some enUS
  text, and in every locale's matching text), and TN1 for the TOC's Notes.
- **Escapes**: harness cases with the same count and other content (a colour code, `|r` for
  `|n`, `|T` for `|A`, a doubled pipe), and accepting cases for a `|H...|h` hyperlink and an `|A...|a`
  atlas. The comparison is the sorted list of escapes (a multiset), as before.
- **esMX**: WT3b pins the exact override keys, each with the regional term of the glossary, and
  WT3c the gating (nothing registers for any other client).
- **Terms and plural forms**: TM1 pins the ten GlobalStrings-sourced terms (Save, Cancel,
  Delete, Okay, Options, Status, yes, no, none, unknown) for every client, with their tags;
  PL1 pins every form of "%d days ago" and "%d notes" for every client, so a swapped one/other
  or few/many fails. This pins what a check can see; the rest of PR09 stays a content limit.

| Mutant | Before | After |
| --- | --- | --- |
| TR44-TR64 | SURVIVED (14: TR44-TR56 and TR64, on the old specs; TR57-TR63 mutate the new checker, so there is no old run) | KILLED, 21 of 21 |

Rerun after the edits to `locale_check.lua` (scoped, 373 green): C01-C36, TR20-TR36 and TR43,
all KILLED. TR34's anchor moved with the plural code (`local en = forEn and ...`) and is
re-anchored; it is KILLED.

Not killed, and not a finding of the two majors: W33 (`LC.formsOf` scanning 0..4 instead of
0..200) is equivalent for the ten clients, since every form of every locale (ruRU's many at 0)
occurs below 5; W34 (`bareKey` ignored for the English text of a plain key), V30-V32 (a
three-letter English word in ptBR, ASCII punctuation in koKR, a trailing space in deDE) are
other rules than the ones the majors name and are left to the review's minors.

### Minor todos

- Absorbed: :81 (the Locales block precedes `# Core`, WT1), :101 (the slash keys are
  translated), :143 and :162 (the labels read at load are translated: CL1/CL2 through the TOC
  order), :178 (CL1-CL3 sweep every visible string), :82 and :253 (the slash prefix is built
  when the reply is printed, through its own key; PR3 pins it, TR38).
## Mutants added by TASK-021

TASK-021 adds `tools/check-docs.lua` (the in-game checklist's format and, with `--prd`, PRD
section 4's In-game trace) and `spec/tools/check_docs_spec.lua`: CK1-CK21 on the tool with inline
fixtures and as a command, DO1-DO10 on the real docs against the build (the commands the
addon's own help prints, the settings page's labels, the TOC's interface list, the shipped
locales, the chat adapters, links, the CHANGELOG section check-release sends, one language
count in both texts). No addon code, helper or fake changed, so no existing mutant was rerun;
`compat_glass_spec` GS3 now reads the reworded Glass line (no catalog entry quotes it).

Runs: DK01-DK62 scoped to `spec/tools/check_docs_spec.lua` and `spec/addon/compat_glass_spec.lua`
(the only specs that load the tool or read these docs; 54 green, 1 pending): 62 / 62 KILLED.
DK02, DK40, DK45, DK47 and DK49 again on the whole suite: 5 / 5 KILLED (3428 green, 1 pending).
DK51-DK62 are the executor's fresh probes: DK51-DK57 survived first and are killed since by
CK18-CK21 and the blank-text CK3 case; DK58-DK62 were killed at once and are kept as pins.

| Mutant | File | Bug | After | Killed by |
|---|---|---|---|---|
| DK01 | `tools/check-docs.lua` | lines: CRLF is not read as LF | KILLED | check_docs_spec: CK6 |
| DK02 | `tools/check-docs.lua` | tierOf: every tier heading counts as must-check | KILLED | check_docs_spec: CK1, CK2, CK3, CK4, CK5, CK18, CK6, CK14, CK15, CK16, DO1 |
| DK03 | `tools/check-docs.lua` | checklist: the tier survives another ## heading | KILLED | check_docs_spec: CK4, CK18 |
| DK04 | `tools/check-docs.lua` | checklist: indented and star task items are not looked at | KILLED | check_docs_spec: CK3 |
| DK05 | `tools/check-docs.lua` | checklist: an id may have one digit | KILLED | check_docs_spec: CK3 |
| DK06 | `tools/check-docs.lua` | checklist: an id may have one capital | KILLED | check_docs_spec: CK3 |
| DK07 | `tools/check-docs.lua` | checklist: a ticked item is accepted | KILLED | check_docs_spec: CK3 |
| DK08 | `tools/check-docs.lua` | checklist: any client name is accepted | KILLED | check_docs_spec: CK3 |
| DK09 | `tools/check-docs.lua` | checklist: a lower-case client is accepted | KILLED | check_docs_spec: CK3 |
| DK10 | `tools/check-docs.lua` | checklist: a second item with an id already used is accepted | KILLED | check_docs_spec: CK2, CK15 |
| DK11 | `tools/check-docs.lua` | checklist: an item outside both tiers is accepted | KILLED | check_docs_spec: CK4, CK18 |
| DK12 | `tools/check-docs.lua` | checklist: items are not counted per tier | KILLED | check_docs_spec: CK1, CK2, CK3, CK4, CK5, CK18, CK6, CK14, CK15, CK16, DO1 |
| DK13 | `tools/check-docs.lua` | checklist: an empty tier is accepted | KILLED | check_docs_spec: CK5 |
| DK14 | `tools/check-docs.lua` | criteria: the numbering runs on across feature blocks | KILLED | check_docs_spec: CK7, CK9, CK10, CK12 |
| DK15 | `tools/check-docs.lua` | criteria: the bullets of any bold block count | KILLED | check_docs_spec: CK7, CK9, CK10, CK12, CK13 |
| DK16 | `tools/check-docs.lua` | criteria: the list runs on past the next bold line | KILLED | check_docs_spec: CK7, CK9, CK10, CK12, CK13, CK20 |
| DK17 | `tools/check-docs.lua` | requirements: the id's number is cut to one digit | KILLED | check_docs_spec: CK7, CK9, CK10, CK12, CK21 |
| DK18 | `tools/check-docs.lua` | trace: the table runs on past the next heading | KILLED | check_docs_spec: CK8, CK9, CK10, CK12 |
| DK19 | `tools/check-docs.lua` | trace: the separator row is read as a row | KILLED | check_docs_spec: CK8, CK9, CK10, CK12 |
| DK20 | `tools/check-docs.lua` | trace: the empty cell after the last pipe is kept | KILLED | check_docs_spec: CK8, CK9, CK10, CK11, CK12, CK16 |
| DK21 | `tools/check-docs.lua` | trace: the header row is read as a row | KILLED | check_docs_spec: CK8, CK9, CK10, CK12 |
| DK22 | `tools/check-docs.lua` | trace: a backticked spec file keeps its backticks | KILLED | check_docs_spec: CK8, CK9, CK10, CK12 |
| DK23 | `tools/check-docs.lua` | trace: a PRD without rows passes | KILLED | check_docs_spec: CK13 |
| DK24 | `tools/check-docs.lua` | traceProblems: a requirement row is unknown | KILLED | check_docs_spec: CK9, CK10, CK12 |
| DK25 | `tools/check-docs.lua` | traceProblems: a second row for one criterion passes | KILLED | check_docs_spec: CK12 |
| DK26 | `tools/check-docs.lua` | traceProblems: empty opening words pass | KILLED | check_docs_spec: CK11 |
| DK27 | `tools/check-docs.lua` | traceProblems: the opening words may sit anywhere | KILLED | check_docs_spec: CK11 |
| DK28 | `tools/check-docs.lua` | traceProblems: the opening words ignore case | KILLED | check_docs_spec: CK11 |
| DK29 | `tools/check-docs.lua` | traceProblems: a row covered by nothing passes | KILLED | check_docs_spec: CK11 |
| DK30 | `tools/check-docs.lua` | traceProblems: a checklist id is matched unanchored | KILLED | check_docs_spec: CK11 |
| DK31 | `tools/check-docs.lua` | traceProblems: an id missing from the checklist passes | KILLED | check_docs_spec: CK11, CK16 |
| DK32 | `tools/check-docs.lua` | traceProblems: any .lua file counts as a spec | KILLED | check_docs_spec: CK11 |
| DK33 | `tools/check-docs.lua` | traceProblems: a missing spec file passes | KILLED | check_docs_spec: CK11, CK16 |
| DK34 | `tools/check-docs.lua` | traceProblems: a criterion without a row passes | KILLED | check_docs_spec: CK10, CK13 |
| DK35 | `tools/check-docs.lua` | cli: the checklist is read from the current directory | KILLED | check_docs_spec: CK14, CK15, CK16 |
| DK36 | `tools/check-docs.lua` | cli: spec files are looked up from the current directory | KILLED | check_docs_spec: CK16 |
| DK37 | `tools/check-docs.lua` | cli: exits 0 with problems | KILLED | check_docs_spec: CK15, CK16 |
| DK38 | `tools/check-docs.lua` | cli: an argument after --prd <file> is accepted | KILLED | check_docs_spec: CK17 |
| DK39 | `tools/check-docs.lua` | cli: an unknown argument is accepted | KILLED | check_docs_spec: CK17 |
| DK40 | `README.md` | README: the debug command is not listed | KILLED | check_docs_spec: DO2 |
| DK41 | `README.md` | README: a command the addon does not have | KILLED | check_docs_spec: DO3 |
| DK42 | `README.md` | README: a settings label the page does not show | KILLED | check_docs_spec: DO4 |
| DK43 | `README.md` | README: a Retail version of the TOC is missing | KILLED | check_docs_spec: DO5 |
| DK44 | `README.md` | README: Chattynator is not named | KILLED | check_docs_spec: DO7 |
| DK45 | `README.md` | README: Glass is claimed to show the note on hover | KILLED | check_docs_spec: DO7, with no hover (README and the in-game checklist); compat_glass_spec: GS3 |
| DK46 | `README.md` | README: a link to a file that does not exist | KILLED | check_docs_spec: DO8 |
| DK47 | `docs/curseforge.md` | curseforge.md: the wrong language count | KILLED | check_docs_spec: DO10 |
| DK48 | `docs/testing/in-game-checklist.md` | checklist: two items with one id | KILLED | check_docs_spec: DO1 |
| DK49 | `CHANGELOG.md` | CHANGELOG: the heading lacks the beta marker and the date | KILLED | check_docs_spec: DO9 |
| DK50 | `CHANGELOG.md` | CHANGELOG: no known issues | KILLED | check_docs_spec: DO9 |
| DK51 | `tools/check-docs.lua` | tierOf: a tier name anywhere in the heading opens the tier | KILLED | check_docs_spec: CK18 |
| DK52 | `tools/check-docs.lua` | checklist: an item whose text is only spaces is accepted | KILLED | check_docs_spec: CK3 |
| DK53 | `tools/check-docs.lua` | trace: any heading that mentions In-game trace opens the table | KILLED | check_docs_spec: CK19 |
| DK54 | `tools/check-docs.lua` | criteria: a blank or indented bullet counts as a criterion | KILLED | check_docs_spec: CK20 |
| DK55 | `tools/check-docs.lua` | requirements: an indented requirement bullet is not read | KILLED | check_docs_spec: CK21 |
| DK56 | `tools/check-docs.lua` | criteria: the feature block runs on past a heading outside it | KILLED | check_docs_spec: CK20 |
| DK57 | `tools/check-docs.lua` | criteria: a rule line does not end the list | KILLED | check_docs_spec: CK20 |
| DK58 | `tools/check-docs.lua` | traceProblems: a row does not mark its criterion done | KILLED | check_docs_spec: CK9, CK10, CK12, CK16 |
| DK59 | `tools/check-docs.lua` | cli: an unreadable file exits 1, not 2 | KILLED | check_docs_spec: CK17 |
| DK60 | `tools/check-docs.lua` | trace: cells keep their trailing spaces | KILLED | check_docs_spec: CK8, CK9, CK10, CK11, CK12, CK16 |
| DK61 | `tools/check-docs.lua` | checklist: a ### group heading resets the tier | KILLED | check_docs_spec: CK1, CK2, CK3, CK4, CK5, CK18, CK6, CK9, CK10, CK12, CK14, CK15, CK16, DO1 |
| DK62 | `tools/check-docs.lua` | trace: a row with 4 cells is accepted | KILLED | check_docs_spec: CK11 |

### Equivalent mutants (not in the catalog)

- `lines` keeping a final empty line: no rule reads an empty last line.

### Limits

- **DO6 waits for TASK-019.** Main ships English only until TASK-019's `Locales\<code>.lua`
  files are in the TOC, and DO6 is pending until then (a marked slot in the spec). DK47 is killed
  by DO10 meanwhile; once DO6 runs it kills DK47 too.
- **The PRD side runs outside busted** (plan D3): the public mirror has no planning docs, so a
  spec cannot read the PRD. Busted pins the trace logic on fixtures; `luajit tools/check-docs.lua
  --prd <the PRD>` runs on the real one after every PRD change.
- **Prose is out of scope.** The checks tie facts to the code, the TOC and the locale table:
  commands, subcommands, quoted strings, frame names, ids, versions, the note limit, defaults,
  licence, project id, chat addons, hover claims, dates. Wording around them (what a feature
  is for, "Color-blind friendly", "Looks like the game", the Known limitations lists, the
  claim that no Lua error appears in a battleground) cannot be checked by a machine and is not.
- **A quote may be a fragment.** DO11 accepts a straight-quoted string that is a run of words
  of one string of the addon ("Recent errors" of "Recent errors: %s", "adapter off"), so a
  truncated quote of a real string passes. A reworded or invented one fails. Numbers the code
  formats itself ("1000 / 1000") are not locale keys: they sit in curly quotes and DO17 ties
  the number to `Store.MAX_COMMENT`.
- **Curly quotes are not checked.** Text of Blizzard, what the player types and the German,
  French and Spanish strings of LO-01 and LO-14 to LO-16 sit in curly quotes by the convention
  in the checklist's header; nothing reads them. Once TASK-019's `Locales\<code>.lua` files are
  in the TOC the translated ones can be checked against them (with the DO6 slot).
- **The subcommand rule is a heuristic.** The addon reads any text after its command as a
  character name, so `/charactercodex dbg` is a name lookup, not an error. DO3 therefore
  refuses a lone lower-case word that is not a subcommand of the help, and accepts a
  `<placeholder>`, a Capitalised name or one with a hyphen. A lower-case single-word name
  would be refused too (none is used).
- **Hand lists.** Blizzard's commands the docs may name (DO3), the checklist items the beta
  depends on (DO1) and Glass as the one chat addon without a hover (DO7) are lists in the
  spec: they are decisions about the beta, not facts of the code (DO7 asserts Glass has no
  adapter, so an adapter for it fails until the list is revisited).
- **Hover sentences.** DO7 and DO16 read what a sentence says about hovering from its words
  ("shows no note", "shows no Player Codex tooltip", "shows your note", "shows the note"); a
  doc reworded to other words fails until `hoverClaim` in the spec learns them.
- **The PRD side runs where the PRD exists.** DO15 runs `luajit tools/check-docs.lua --prd
  specs/product_specs.md` only when that file is there (pending on the public mirror).
- **The text model's numbers in LO-04** (39.6 / 12 / 12, 44 / 10 / 10, 24 / 12) follow TASK-020's
  `spec/helpers/text.lua` (0.55 x the font height per character, Fonts.xml heights); a retune
  there needs LO-04 updated.

## Mutants added by TASK-025

TASK-025 adds the marker renderer (`Core/Marker.lua`, pure) and the frame helper
(`UI/MarkerSlot.lua`), `Format.MAX_WORD`/`CleanWord`/`Columns`, the five M6 settings in Store
(refusals and repairs), and switches every surface that shows a rating to them: stock chat,
the ElvUI plugin string, Prat, Chattynator, Glass, the chat hover, the unit tooltip
(`NoteTooltip.AddNoteBlock`, `WordRoom`), the list rows and filter tooltips, the note window's
labels and the menu entry. The list strip reads "Chat ratings paused: %s. Back when it ends."
in all 11 locales.

The catalog gains 133 MR entries: MR01-MR135 without MR81 and MR99 (the planner's prototype
dropped two equivalents before numbering was final; the ids are not reused). MR134 and MR135
are the executor's probes XP05 and XP06, promoted after a spec pinned them (below).

Runs (all through `tools/mutate.sh --catalog`, at most two at once, scoped with `MUTATE_SPECS`
to the specs that load each file plus static, globals, purity and sanity; the TOC entries on
the whole suite, 4399 green):

| Group | Files | Scope (besides the hygiene specs) | Result |
|---|---|---|---|
| A | Core/Format, Store, Marker, UI/MarkerSlot (FM, SP, ST, CI, MR) | format, store, marker, marker_slot, init, import, note_tooltip, chat_hover, tooltip, settings, list_window, note_window (1316 tests) | 296 / 296 killed |
| B | ChatDecor, ChatHover, Tooltip, NoteTooltip (CD, CA, CH, CY, UT, MR) | chatdecor, compat, compat_chattynator, compat_glass, chat_hover, tooltip, note_tooltip, marker, init (588) | 172 / 172 killed |
| C | Menu (ME, MR) | menu, init, locale_keys (481) | 63 / 63 killed |
| D | ListWindow (LW, MR) | list_window, window_position, locale_wiring, init, slash | 139 / 139 killed |
| E | NoteWindow (NW, MR) | note_window, dialogs, window_position, init, slash, locale_wiring (552) | 199 / 199 killed |
| F | the LY entries on Format, ChatHover, ListWindow, NoteWindow | layout, list_window, note_window, chat_hover, format, locale_wiring (1474) | 41 / 41 killed |
| G | Locales (TR, MR), in-game checklist (DK) | locale_keys, locale_wiring, locale, check_docs, compat_glass, list_window, slash, init, settings, layout (1426) | 51 / 51 killed |
| T | the TOC (MD, CD, NW, LW, SL, CY, ME, CA, SP, CI, TR, MR) | the whole suite (4399) | 18 / 18 killed |
| N | MR134, MR135 | marker, list_window, chatdecor, tooltip, static (367) | 2 / 2 killed |

That is every catalog entry on a file this task changed: 981 / 981 killed, with no scoped
survivor to rerun. The ST and CD families, which the planner had rerun on the prototype, ran
again here on the final code. The "Killed by" column comes from a separate TAP pass that
applies each MR mutant to a copy and runs the specs of its file (the tag of the failing test,
or its name).

| Mutant | File | Bug | After | Killed by |
|---|---|---|---|---|
| MR01 | `Core/Format.lua` | CleanWord: control characters are kept | KILLED (734 / 4 / 0, scoped; re-anchored in iteration 1) | CW1, ST-words, ST-migrate2, MK-blank |
| MR02 | `Core/Format.lua` | CleanWord: DEL (127) is kept | KILLED (737 / 1 / 0, scoped; re-anchored in iteration 1) | CW1 |
| MR03 | `Core/Format.lua` | CleanWord: the trailing edge is not trimmed | KILLED (734 / 4 / 0, scoped; re-anchored in iteration 1) | CW1, ST-words, ST-migrate2, MK-blank |
| MR04 | `Core/Format.lua` | CleanWord: a non-string is returned as it is | KILLED (734 / 4 / 0, scoped; re-anchored in iteration 1) | CW3, ST-words, ST-migrate, MK-blank |
| MR05 | `Core/Format.lua` | CleanWord: 13 letters kept | KILLED (731 / 7 / 0, scoped; re-anchored in iteration 1) | CW2, ST-words, ST-migrate2, MK-blank |
| MR06 | `Core/Format.lua` | CleanWord: a letter cut short by the end of the string is kept (a dangling lead) | KILLED (737 / 1 / 0, scoped; re-anchored in iteration 1) | CW6 |
| MR07 | `Core/Format.lua` | CleanWord: leading spaces take a letter's place | KILLED (736 / 2 / 0, scoped; re-anchored in iteration 1) | CW1, MK-blank |
| MR08 | `Core/Format.lua` | MAX_WORD is 13 | KILLED (1311 / 5 / 0, scoped) | CW2, ST-words, ST-migrate2, MK-show (+1 more) |
| MR09 | `Core/Format.lua` | Columns: a non-string counts as 1 | KILLED (1315 / 1 / 0, scoped) | CW6 |
| MR10 | `Core/Format.lua` | Columns: bytes, not columns | KILLED (1314 / 2 / 0, scoped) | CW6 |
| MR11 | `Core/Store.lua` | DEFAULTS: the word shows by default | KILLED (1258 / 58 / 0, scoped) | store_spec: fresh store (FRESH) (+30 more) |
| MR12 | `Core/Store.lua` | DEFAULTS: Group Finder notes off | KILLED (1289 / 27 / 0, scoped) | store_spec: fresh store (FRESH) (+23 more) |
| MR13 | `Core/Store.lua` | DEFAULTS: the custom source by default | KILLED (1286 / 30 / 0, scoped) | store_spec: fresh store (FRESH) (+26 more) |
| MR14 | `Core/Store.lua` | WORD_SOURCES: custom is not a source | KILLED (1290 / 4 / 22, scoped) | ST-show, ST-words, ST-migrate (+6 more) |
| MR15 | `Core/Store.lua` | Migrate: both choices off is kept (MARK-003) | KILLED (1315 / 1 / 0, scoped) | ST-migrate |
| MR16 | `Core/Store.lua` | Migrate: both off turns the word on instead | KILLED (1315 / 1 / 0, scoped) | ST-migrate |
| MR17 | `Core/Store.lua` | Migrate: an unknown source is kept (MARK-005) | KILLED (1315 / 1 / 0, scoped) | ST-migrate |
| MR18 | `Core/Store.lua` | Migrate: the stored words are not cleaned (MARK-010) | KILLED (1314 / 2 / 0, scoped) | ST-migrate, ST-migrate2 |
| MR19 | `Core/Store.lua` | Migrate: a table default is shared between stores | KILLED (1314 / 2 / 0, scoped) | Store Migrate settings gives each store its own windows table, ST-migrate |
| MR20 | `Core/Store.lua` | SetSetting: the icon may go off while the word is off (MARK-002) | KILLED (1315 / 1 / 0, scoped) | ST-show |
| MR21 | `Core/Store.lua` | SetSetting: the word may go off while the icon is off (MARK-002) | KILLED (1315 / 1 / 0, scoped) | ST-show |
| MR22 | `Core/Store.lua` | SetSetting: turning the icon on is refused while the word is off | KILLED (1315 / 1 / 0, scoped) | ST-show |
| MR23 | `Core/Store.lua` | SetSetting: the icon checks itself, not the word | KILLED (1315 / 1 / 0, scoped) | ST-show |
| MR24 | `Core/Store.lua` | SetSetting: any word source is stored (MARK-005) | KILLED (1315 / 1 / 0, scoped) | ST-show |
| MR25 | `Core/Store.lua` | SetSetting: the words are stored as given (MARK-009) | KILLED (1313 / 2 / 1, scoped) | ST-words |
| MR26 | `Core/Store.lua` | SetSetting: a refused marker choice still reports success | KILLED (1314 / 2 / 0, scoped) | ST-show |
| MR27 | `Core/Store.lua` | cleanWords: a secret word is cleaned unvetted (raises) | KILLED (1315 / 0 / 1, scoped) | ST-words |
| MR28 | `Core/Store.lua` | cleanWords: the caller's table is cleaned in place and kept | KILLED (1315 / 1 / 0, scoped) | ST-words |
| MR29 | `Core/Marker.lua` | ShowWord: on whenever the store is not loaded | KILLED (1315 / 1 / 0, scoped) | MK-show |
| MR30 | `Core/Marker.lua` | ShowIcon: both off reads as nothing (never-empty broken) | KILLED (1315 / 1 / 0, scoped) | MK-show |
| MR31 | `Core/Marker.lua` | ShowIcon: the icon shows whatever is stored | KILLED (1300 / 16 / 0, scoped) | MK-show, MK-blank, MK-chat (+11 more) |
| MR32 | `Core/Marker.lua` | WordSource: any stored value is the source | KILLED (1315 / 1 / 0, scoped) | MK-show |
| MR33 | `Core/Marker.lua` | Word: the word shows even while it is off (MARK-008) | KILLED (1295 / 21 / 0, scoped) | MK-words, marker_spec: NamePrefix/TooltipLabel, TIP-001 (+12 more) |
| MR34 | `Core/Marker.lua` | Word: the custom source is ignored (MARK-007) | KILLED (1296 / 20 / 0, scoped) | MK-words, MK-blank, MK-chat, MK-escape (+8 more) |
| MR35 | `Core/Marker.lua` | Word: a blank custom word shows as blank (MARK-011) | KILLED (1312 / 4 / 0, scoped) | MK-words, MK-blank |
| MR36 | `Core/Marker.lua` | Word: a stored word is shown uncleaned | KILLED (1315 / 1 / 0, scoped) | MK-blank |
| MR37 | `Core/Marker.lua` | Word: a non-status gets a word | KILLED (1313 / 3 / 0, scoped) | MK-words, Marker NamePrefix and TooltipLabel (MARK-018, MARK-019) give "" and ni |
| MR38 | `Core/Marker.lua` | defaultWord: positive reads Neutral | KILLED (1301 / 15 / 0, scoped) | MK-words, MK-chat (+5 more) |
| MR39 | `Core/Marker.lua` | defaultWord: neutral reads Bad | KILLED (1303 / 13 / 0, scoped) | MK-words, MK-blank (+4 more) |
| MR40 | `Core/Marker.lua` | defaultWord: the status label key, not the rating word's | KILLED (1315 / 1 / 0, scoped) | MK-words |
| MR41 | `Core/Marker.lua` | statusLabel: positive reads Neutral | KILLED (1306 / 10 / 0, scoped) | MK-words, marker_spec: NamePrefix/TooltipLabel, TIP-001 (+1 more) |
| MR42 | `Core/Marker.lua` | statusLabel: neutral reads Negative | KILLED (1308 / 8 / 0, scoped) | MK-words, marker_spec: NamePrefix/TooltipLabel, TIP-001 (+1 more) |
| MR43 | `Core/Marker.lua` | statusLabel: negative reads Positive | KILLED (1299 / 17 / 0, scoped) | MK-words, marker_spec: NamePrefix/TooltipLabel, TIP-001 (+10 more) |
| MR44 | `Core/Marker.lua` | HEX: negative in the fill hue (Two-Tone Status) | KILLED (1313 / 3 / 0, scoped) | MK-chat, MK-escape, CD-style (+4 more) |
| MR45 | `Core/Marker.lua` | HEX: positive in neutral's hue | KILLED (1312 / 4 / 0, scoped) | MK-chat, MK-escape (+3 more) |
| MR46 | `Core/Marker.lua` | NamePrefix: the icon while it is off | KILLED (1311 / 5 / 0, scoped) | MK-escape, marker_spec: NamePrefix/TooltipLabel, TT-style (+1 more) |
| MR47 | `Core/Marker.lua` | NamePrefix: the icon at the row size (16), not 13 | KILLED (1295 / 21 / 0, scoped) | marker_spec: NamePrefix/TooltipLabel and its cut, TIP-001 (+17 more) |
| MR48 | `Core/Marker.lua` | NamePrefix: no space after the icon | KILLED (1298 / 18 / 0, scoped) | marker_spec: NamePrefix/TooltipLabel and its cut, TIP-001 (+14 more) |
| MR49 | `Core/Marker.lua` | TooltipLabel: the word unescaped (MARK-012) | KILLED (1313 / 3 / 0, scoped) | MK-escape, marker_spec: TooltipLabel cut, TT-style |
| MR50 | `Core/Marker.lua` | TooltipLabel: no icon | KILLED (1303 / 12 / 1, scoped) | marker_spec: NamePrefix/TooltipLabel and its cut, TIP-001 (+9 more) |
| MR51 | `Core/Marker.lua` | TooltipLabel: the columns are ignored (the tooltip widens past 268) | KILLED (1314 / 2 / 0, scoped) | marker_spec: TooltipLabel cut, TT-style |
| MR52 | `Core/Marker.lua` | Chat: the icon while it is off | KILLED (1311 / 5 / 0, scoped) | MK-blank, MK-chat (+6 more) |
| MR53 | `Core/Marker.lua` | Chat: the icon at 13, not the chat font height (CHAT-003) | KILLED (1311 / 5 / 0, scoped) | MK-chat, ChatDecor registration (D1, D10) registers during a restriction and de (+38 more) |
| MR54 | `Core/Marker.lua` | Chat: no word while it shows | KILLED (1310 / 6 / 0, scoped) | MK-blank, MK-chat (+9 more) |
| MR55 | `Core/Marker.lua` | Chat: the word unescaped (MARK-012) | KILLED (1315 / 1 / 0, scoped) | MK-escape, CD-style |
| MR56 | `Core/Marker.lua` | Chat: no space after the word ([BadThrallica]) | KILLED (1312 / 4 / 0, scoped) | MK-blank, MK-chat, MK-escape (+6 more) |
| MR57 | `Core/Marker.lua` | Chat: the word before the icon | KILLED (1312 / 4 / 0, scoped) | MK-blank, MK-chat, MK-escape (+6 more) |
| MR58 | `Core/Marker.lua` | SIGNATURE: the alpha ff every colour code has (a coloured name reads decorated) | KILLED (1309 / 7 / 0, scoped) | MK-show, MK-blank, MK-chat (+27 more) |
| MR59 | `Core/Marker.lua` | Chat: a non-status gives "" (ElvUI stops asking) | KILLED (1315 / 1 / 0, scoped) | MK-chat, CD-elvui |
| MR60 | `Core/Marker.lua` | IsDecorated: the word's signature is not looked for (twice decorated, two words) | KILLED (1315 / 1 / 0, scoped) | MK-decorated, CD-style |
| MR61 | `Core/Marker.lua` | IsDecorated: the icon is not looked for | KILLED (1315 / 1 / 0, scoped) | MK-decorated, AC2, CD-style (+3 more) |
| MR62 | `Core/Marker.lua` | IsDecorated: a pattern find (\|c.e matches any colour) | KILLED (1315 / 1 / 0, scoped) | MK-decorated |
| MR63 | `Core/Marker.lua` | IsDecorated: only a marker at the very start counts | KILLED (1315 / 1 / 0, scoped) | MK-decorated, ChatDecor Decorate (D5) an icon anywhere in the text counts, a colour- |
| MR64 | `Core/Marker.lua` | IsDecorated: a non-string is searched (raises) | KILLED (1315 / 0 / 1, scoped) | MK-decorated |
| MR65 | `UI/MarkerSlot.lua` | New: the regions start shown | KILLED (1315 / 1 / 0, scoped) | MS-new |
| MR66 | `UI/MarkerSlot.lua` | New: the word in another font object | KILLED (1312 / 4 / 0, scoped) | MS-new, MS-fit, MS-min |
| MR67 | `UI/MarkerSlot.lua` | fit: the budget is ignored | KILLED (1311 / 5 / 0, scoped) | MS-fit (+1 more) |
| MR68 | `UI/MarkerSlot.lua` | fit: no ellipsis after a cut | KILLED (1312 / 4 / 0, scoped) | MS-fit, MS-min |
| MR69 | `UI/MarkerSlot.lua` | fit: escaped before the cut (a \|\| pair can be split) | KILLED (1315 / 1 / 0, scoped) | MS-fit |
| MR70 | `UI/MarkerSlot.lua` | fit: the cut keeps a trailing space before … | KILLED (1315 / 1 / 0, scoped) | MS-fit |
| MR71 | `UI/MarkerSlot.lua` | fit: the word unescaped (MARK-012) | KILLED (1315 / 1 / 0, scoped) | MS-fit |
| MR72 | `UI/MarkerSlot.lua` | fit: a cut that does not fit counts as fitting (no icon fallback) | KILLED (1315 / 1 / 0, scoped) | MS-min |
| MR73 | `UI/MarkerSlot.lua` | letters: bytes, not UTF-8 letters (a CJK letter split) | KILLED (1315 / 1 / 0, scoped) | MS-fit |
| MR74 | `UI/MarkerSlot.lua` | Set: no icon fallback when the word cannot show (an empty slot) | KILLED (1315 / 1 / 0, scoped) | MS-min |
| MR75 | `UI/MarkerSlot.lua` | Set: the word while it is off | KILLED (1314 / 2 / 0, scoped) | MS-modes, MS-reuse |
| MR76 | `UI/MarkerSlot.lua` | Set: the word in white, not its lifted hue | KILLED (1315 / 1 / 0, scoped) | MS-modes |
| MR77 | `UI/MarkerSlot.lua` | Set: no gap between icon and word | KILLED (1315 / 1 / 0, scoped) | MS-modes |
| MR78 | `UI/MarkerSlot.lua` | Set: the gap is not counted in the width | KILLED (1315 / 1 / 0, scoped) | MS-modes |
| MR79 | `UI/MarkerSlot.lua` | Set: the word alone over the hidden icon's right edge, not the slot's start | KILLED (1314 / 2 / 0, scoped) | MS-modes, MS-reuse |
| MR80 | `UI/MarkerSlot.lua` | Set: the word's width is not counted | KILLED (1313 / 3 / 0, scoped) | MS-modes, MS-fit, MS-min |
| MR82 | `UI/MarkerSlot.lua` | Set: the icon's texture is not set | KILLED (1313 / 3 / 0, scoped) | MS-modes, MS-min, MS-reuse |
| MR83 | `UI/MarkerSlot.lua` | Set: a non-status leaves the slot as it was | KILLED (1315 / 1 / 0, scoped) | MS-hide |
| MR84 | `UI/MarkerSlot.lua` | Hide: the word stays shown | KILLED (1314 / 2 / 0, scoped) | MS-new, MS-hide |
| MR85 | `Integrations/ChatDecor.lua` | SenderIcon: the icon string whatever the choices (MARK-016) | KILLED (586 / 2 / 0, scoped) | CD-elvui |
| MR86 | `Integrations/ChatDecor.lua` | Decorate: only the icon counts as decorated (a word doubles) | KILLED (587 / 1 / 0, scoped) | CD-style |
| MR87 | `Integrations/ChatHover.lua` | line 1: the icon whatever the choices (MARK-019) | KILLED (587 / 1 / 0, scoped) | CH-style |
| MR88 | `Integrations/ChatHover.lua` | line 2: the word unescaped (MARK-012) | KILLED (587 / 1 / 0, scoped) | CH-style |
| MR89 | `Integrations/ChatHover.lua` | line 2: the word not cut beside the date (the tooltip widens past 268) | KILLED (587 / 1 / 0, scoped) | CH-style |
| MR90 | `UI/NoteTooltip.lua` | WordRoom: the right text is not counted | KILLED (584 / 4 / 0, scoped) | WR1, WR2, TT-style, CH-style |
| MR91 | `UI/NoteTooltip.lua` | WordRoom: no minimum (an empty marker "…") | KILLED (587 / 1 / 0, scoped) | WR2 |
| MR92 | `UI/NoteTooltip.lua` | WordRoom: the client's gap is not counted | KILLED (584 / 4 / 0, scoped) | WR1, WR2, TT-style, CH-style |
| MR93 | `UI/NoteTooltip.lua` | AddNoteBlock: the marker uncut, whatever its width | KILLED (587 / 1 / 0, scoped) | TT-style |
| MR94 | `UI/NoteTooltip.lua` | AddNoteBlock: the icon's columns are not counted | KILLED (587 / 1 / 0, scoped) | TT-style |
| MR95 | `Integrations/Menu.lua` | Resolve: the icon initializer while the icon is off (MARK-021) | KILLED (430 / 2 / 0, scoped) | MN-style |
| MR96 | `Integrations/Menu.lua` | Resolve: no word while it shows (MARK-021) | KILLED (424 / 8 / 0, scoped) | MN-style (+4 more) |
| MR97 | `Integrations/Menu.lua` | Resolve: the word unescaped (MARK-012) | KILLED (430 / 2 / 0, scoped) | MN-style |
| MR98 | `Integrations/Menu.lua` | colored: the word in the fill hue | KILLED (424 / 8 / 0, scoped) | MN-style (+4 more) |
| MR100 | `Integrations/Menu.lua` | the word is not added to the label | KILLED (424 / 8 / 0, scoped) | MN-style (+4 more) |
| MR101 | `Integrations/Menu.lua` | the word runs into the label | KILLED (424 / 8 / 0, scoped) | MN-style (+4 more) |
| MR102 | `UI/ListWindow.lua` | row: the icon while it is off | KILLED (479 / 2 / 0, scoped) | LW-style |
| MR103 | `UI/ListWindow.lua` | row: the icon column never closes up (MARK-020) | KILLED (480 / 1 / 0, scoped) | LW-style |
| MR104 | `UI/ListWindow.lua` | row: the word is never shown | KILLED (477 / 4 / 0, scoped) | LW-style |
| MR105 | `UI/ListWindow.lua` | row: the word unescaped (MARK-012) | KILLED (480 / 1 / 0, scoped) | LW-style |
| MR106 | `UI/ListWindow.lua` | row: the word in white, not its lifted hue | KILLED (479 / 2 / 0, scoped) | LW-style |
| MR107 | `UI/ListWindow.lua` | row: the name does not move past the word (they overlap) | KILLED (479 / 2 / 0, scoped) | LW-style |
| MR108 | `UI/ListWindow.lua` | row: the word in the name's font | KILLED (480 / 1 / 0, scoped) | LW-style |
| MR109 | `UI/ListWindow.lua` | row: the preview stays at 34 with the word only | KILLED (480 / 1 / 0, scoped) | LW-style |
| MR110 | `UI/ListWindow.lua` | row: the word over the name, not before it | KILLED (479 / 2 / 0, scoped) | LW-style |
| MR111 | `UI/ListWindow.lua` | toggles: the tooltip names the status label, not the word (MARK-022) | KILLED (479 / 2 / 0, scoped) | LW-tips |
| MR112 | `UI/ListWindow.lua` | store: a marker setting schedules no pass (LIST-015) | KILLED (479 / 2 / 0, scoped) | LW-style, LW-tips |
| MR113 | `UI/ListWindow.lua` | store: a marker setting rebuilds the snapshot | KILLED (480 / 1 / 0, scoped) | LW-style |
| MR114 | `UI/ListWindow.lua` | store: an open toggle tooltip keeps the old word | KILLED (480 / 1 / 0, scoped) | LW-tips |
| MR115 | `UI/ListWindow.lua` | store: every toggle takes the tooltip (owned or not) | KILLED (480 / 1 / 0, scoped) | LW-tips |
| MR116 | `UI/ListWindow.lua` | MARKER_KEYS: the custom words are not one | KILLED (480 / 1 / 0, scoped) | LW-style |
| MR117 | `UI/ListWindow.lua` | strip: the 0.1 copy | KILLED (459 / 22 / 0, scoped) | RS2, RS5, WT2 (+18 more) |
| MR118 | `UI/NoteWindow.lua` | labels: the status labels whatever the choices (MARK-022) | KILLED (546 / 6 / 0, scoped) | NW-style (+2 more) |
| MR119 | `UI/NoteWindow.lua` | labels: the word unescaped (MARK-012) | KILLED (551 / 1 / 0, scoped) | NW-style |
| MR120 | `UI/NoteWindow.lua` | relabel: an open tooltip keeps the old word | KILLED (551 / 1 / 0, scoped) | NW-style |
| MR121 | `UI/NoteWindow.lua` | show: no relabel (a change while hidden shows old labels) | KILLED (537 / 15 / 0, scoped) | NS1, NW-style (+1 more) |
| MR122 | `UI/NoteWindow.lua` | OnChange: a marker setting does not relabel the open window (NOTE-017) | KILLED (549 / 3 / 0, scoped) | NW-style |
| MR123 | `UI/NoteWindow.lua` | OnChange: any setting relabels | KILLED (551 / 1 / 0, scoped) | NW-style |
| MR124 | `UI/NoteWindow.lua` | OnChange: a hidden window relabels too | KILLED (551 / 1 / 0, scoped) | NW-style |
| MR125 | `UI/NoteWindow.lua` | labels: two lines in zhCN fonts too (the label leaves its button) | KILLED (551 / 1 / 0, scoped) | NW-style |
| MR126 | `PlayerCodex_Mainline.toc` | Marker is not in the TOC | KILLED (3609 / 347 / 1093) | the addon TOC reports no problems for the real addon tree, MK-show (+26 more) |
| MR127 | `PlayerCodex_Mainline.toc` | MarkerSlot is not in the TOC | KILLED (4377 / 1 / 21) | the addon TOC reports no problems for the real addon tree, MarkerSlot before_each |
| MR128 | `Locales/deDE.lua` | deDE: the rating word Bad left in English | KILLED (1425 / 1 / 0, scoped) | locale_keys: the lint |
| MR129 | `Locales/zhCN.lua` | zhCN: no Good rating word | KILLED (1423 / 3 / 0, scoped) | locale_keys: the TASK-025 keys, locale_keys: the lint, WT2 |
| MR131 | `UI/NoteWindow.lua` | MARKER_KEYS: the custom words are not one (a new word leaves the old label) | KILLED (551 / 1 / 0, scoped) | NW-style |
| MR132 | `UI/ListWindow.lua` | store: a hidden tooltip's last owner shows it again | KILLED (480 / 1 / 0, scoped) | LW-tips |
| MR133 | `UI/NoteWindow.lua` | relabel: a hidden tooltip's last owner shows it again | KILLED (551 / 1 / 0, scoped) | NW-style |
| MR130 | `Locales/frFR.lua` | frFR: the strip keeps the old key | KILLED (1422 / 3 / 1, scoped) | locale_keys: the TASK-025 keys, locale_keys: the lint, WT2, CL2 |
| MR134 | `Core/Marker.lua` | ShowIcon: any stored value but false shows the icon (a forced non-boolean beside the word) | KILLED (366 / 1 / 0, scoped) | MK-show |
| MR135 | `UI/ListWindow.lua` | store: every setting but chatIcons redraws the rows | KILLED (366 / 1 / 0, scoped) | LW-style |
| MR136 | `UI/ListWindow.lua` | MARKER_KEYS: the word source is not one | KILLED (1131 / 1 / 0, scoped) | LW-style-keys |
| MR137 | `UI/ListWindow.lua` | MARKER_KEYS: the icon choice is not one | KILLED (1131 / 1 / 0, scoped) | LW-style-keys |
| MR138 | `UI/NoteWindow.lua` | MARKER_KEYS: the word source is not one | KILLED (1131 / 1 / 0, scoped) | NW relabel |
| MR139 | `Integrations/ChatHover.lua` | hover word: escaped before it is cut | KILLED (1131 / 1 / 0, scoped) | CH pipe word |
| MR140 | `UI/MarkerSlot.lua` | letters: a 4-byte letter is not one | KILLED (737 / 1 / 0, scoped) | MS-fit 4-byte |
| MR141 | `Core/Format.lua` | CleanWord: a 4-byte letter is dropped | KILLED (736 / 2 / 0, scoped) | CW5 |
| MR142 | `Core/Format.lua` | CleanWord: the bytes after a lead are not checked | KILLED (736 / 2 / 0, scoped) | CW6 |
| MR143 | `Core/Format.lua` | CleanWord: a stray continuation byte starts a letter | KILLED (737 / 1 / 0, scoped) | CW6 |
| MR144 | `Core/Format.lua` | CleanWord: no cap on the letters kept | KILLED (731 / 7 / 0, scoped) | CW2, CW5, CW7 (+ Store, Marker) |
| MR145 | `Core/Format.lua` | CleanWord: 192 and 193 lead a 2-byte letter | KILLED (737 / 1 / 0, scoped) | CW6 |
| MR146 | `Core/Format.lua` | CleanWord: 245-247 lead a 4-byte letter | KILLED (737 / 1 / 0, scoped) | CW6 |
| MR147 | `Core/Format.lua` | CleanWord: 194 does not lead a 2-byte letter | KILLED (730 / 1 / 0, scoped) | CW9 |
| MR148 | `Core/Format.lua` | CleanWord: 223 does not lead a 2-byte letter | KILLED (730 / 1 / 0, scoped) | CW9 |
| MR149 | `Core/Format.lua` | CleanWord: 224 does not lead a 3-byte letter (Thai, Devanagari) | KILLED (730 / 1 / 0, scoped) | CW9 |
| MR150 | `Core/Format.lua` | CleanWord: 239 does not lead a 3-byte letter | KILLED (730 / 1 / 0, scoped) | CW9 |
| MR151 | `Core/Format.lua` | CleanWord: 244 does not lead a 4-byte letter | KILLED (730 / 1 / 0, scoped) | CW9 |
| MR152 | `Core/Format.lua` | CleanWord: the tilde (126) is dropped | KILLED (730 / 1 / 0, scoped) | CW9 |
| MR153 | `Core/Format.lua` | CleanWord: 192 is accepted as a continuation byte | KILLED (730 / 1 / 0, scoped) | CW11 |
| MR154 | `Core/Format.lua` | CleanWord: DEL (127) is accepted as a continuation byte | KILLED (730 / 1 / 0, scoped) | CW11 |
| MR155 | `Core/Format.lua` | CleanWord: 224 leads a 2-byte letter | KILLED (730 / 1 / 0, scoped) | CW9 |
| MR156 | `Core/Format.lua` | CleanWord: 240 leads a 3-byte letter | KILLED (727 / 4 / 0, scoped) | CW9 |

### Re-anchored entries

The code these quoted now asks Marker (ChatDecor, ChatHover, Menu, the note block moved from
`Integrations/Tooltip.lua` into `NoteTooltip.AddNoteBlock`), or Store and the windows were
restructured; DK87 follows BG-09's new strip copy. Each keeps its intent on the new text.
MR01-MR07 were re-anchored again in validation iteration 1, when `CleanWord` was rewritten to
keep only whole, well-formed UTF-8 letters; each was rerun and is KILLED.

| Mutant | Bug | After |
| --- | --- | --- |
| ST24 | Migrate: every store shares the default windows table | KILLED (1314 / 2 / 0, scoped) |
| ST85 | SetSetting: tells about a value that did not change | KILLED (1314 / 2 / 0, scoped) |
| ST86 | SetSetting: an unchanged value reports failure | KILLED (1270 / 2 / 44, scoped) |
| ST88 | SetSetting: the value is not stored | KILLED (1254 / 31 / 31, scoped) |
| CD10 | Decorate: an unknown status is concatenated | KILLED (584 / 2 / 40, scoped) |
| CD11 | Decorate: not idempotent (COMPAT-003) | KILLED (576 / 12 / 0, scoped) |
| CD13 | Decorate: the icon after the name | KILLED (529 / 59 / 0, scoped) |
| CD14 | Decorate: always the positive icon | KILLED (543 / 45 / 0, scoped) |
| CH16 | Show: the raw status token, not its label | KILLED (578 / 10 / 0, scoped) |
| CH17 | Show: the edited date in Source Ink | KILLED (586 / 2 / 0, scoped) |
| NW34 | the tooltip shows the status id, not its label | KILLED (549 / 3 / 0, scoped) |
| NW35 | the tooltip is never shown | KILLED (550 / 2 / 0, scoped) |
| UT15 | no gap line | KILLED (565 / 20 / 3, scoped) |
| UT16 | the gap after the status line | KILLED (577 / 10 / 2, scoped) |
| UT17 | status text in the icon fill hue (Two-Tone Status) | KILLED (577 / 10 / 1, scoped) |
| UT20 | every status shows the neutral label | KILLED (579 / 9 / 0, scoped) |
| UT22 | the source label in the status hue, not Source Ink | KILLED (582 / 6 / 0, scoped) |
| UT23 | no source label | KILLED (578 / 10 / 0, scoped) |
| UT28 | the comment is not escaped (\|c, \|H, \|T run) | KILLED (585 / 2 / 1, scoped) |
| UT29 | escaped before the cut (a pipe pair can be cut to \|…) | KILLED (587 / 1 / 0, scoped) |
| UT33 | lines added before the comment is worked out (a failure leaves half a note) | KILLED (587 / 0 / 2, scoped) |
| UT37 | a note is never shown | KILLED (558 / 16 / 14, scoped) |
| ME23 | Resolve: always the neutral icon | KILLED (424 / 8 / 0, scoped) |
| CA06 | SenderIcon: "" for nobody (ElvUI then never asks with the sender) | KILLED (586 / 2 / 0, scoped) |
| CA07 | SenderIcon: keyed as link data, not as a sender | KILLED (577 / 11 / 0, scoped) |
| LW37 | toggle tooltip: the raw status | KILLED (478 / 3 / 0, scoped) |
| LW53 | store: a setting change re-renders | KILLED (479 / 2 / 0, scoped) |
| LW54 | store: a save does not rebuild | KILLED (463 / 18 / 0, scoped) |
| LW96 | preview at the name's line | KILLED (480 / 1 / 0, scoped) |
| LW97 | name at x 10 | KILLED (476 / 5 / 0, scoped) |
| LY03 | status label: no two-line cap | KILLED (1465 / 9 / 0, scoped) |
| DK87 | checklist BG-09: a strip text the addon does not show | KILLED (1425 / 1 / 0, scoped) |

### Retired entries (deleted from the catalog)

- CD12 (only an icon at the very start counts) and CD15 (a fixed-size chat icon): the test
  and the icon moved to `Marker.IsDecorated` and `Marker.Chat` (MR60-MR64, MR53).
- CH12 (the hover's title icon at 16): moved to `Marker.NamePrefix` (MR47).
- CH60-CH63 (`NoteTooltip.StatusLabel`): the function is gone; `Marker.Word`'s status labels
  are MR41-MR43.
- NW08 (the LABELS table): gone; the labels are `Marker.Word` (MR118, MR41-MR43).
- UT18, UT19, UT21 (the tooltip icon's size, no icon, the raw key): moved to Marker (MR47,
  MR50, MR41-MR43).
- UT30-UT32 (the unit tooltip's own comment line): the comment line is one shared private
  `addComment` now; CH67-CH69 cover it from both tooltips.
- CA08 (a fixed-size ElvUI icon): it is `Marker.Chat`'s icon now (MR53, MR85).

### Fresh probes (the executor's, a scratch catalog)

Thirteen probes beyond the catalog, scoped to every spec this task touched (1924 tests):

- Killed at once (7): Migrate forcing the icon on beside the word; the fit loop never trying
  one letter; the hover's word cut as if an icon led it; the slot's texture never sized; the
  note block's lines and columns swapped; a list row's word never hidden again; `CleanWord`
  keeping 11 letters.
- Survived, then pinned (2): XP05, `ShowIcon` reading any stored value but false as on (a
  forced `markerShowIcon = "yes"` beside the word showed the icon): marker_spec's MK-show
  forced case now asserts only `true` shows it; promoted as MR134. XP06, every setting but
  `chatIcons` redrawing the list: LW-style now also writes `tooltipNotes` and `lfgNotes` and
  expects no timer; promoted as MR135.
- Survived, equivalent (4), below.

### Equivalent mutants (not in the catalog)

- **The note window's `LABEL_ROOM` without its 2-unit gap (24, not 22):** the label's line
  heights are 10 (roman), 11 (koKR) and 15 (zhCN/zhTW); `floor(22 / h)` and `floor(24 / h)`
  agree for each (2, 2, 1). They differ only for a 12-unit line, which no client font has.
- **The menu's `colored` rounding down:** the lifted hues are whole bytes over 255
  (6f e0 64, ff cf 4a, ff 6e 5c), and `floor(b / 255 * 255)` is `b` for each in LuaJIT, so the
  hex is the same.
- **Cleaning `markerWords` only when it is a table:** `SetSetting` refuses a value of the
  wrong type before it gets there.
- **The word added to a disabled menu entry's label:** the disabled entry returns before the
  label line, and an enabled one always has a reason of nil.
- From the planner: a `ClearAllPoints` before the slot word's `SetPoint` changes nothing
  (both anchors are "LEFT", which `SetPoint` replaces), and was left out of the code.

### Validation iteration 1: the security and test-quality findings (MR136-MR146)

- security-reviewer-iter1-1 (major): `CleanWord` counted only the bytes that start a letter,
  so a run of continuation bytes, or any malformed UTF-8, came back whole (5 MiB in, 5 MiB
  out). It is rewritten to rebuild the word from whole letters only (stray continuation bytes,
  cut-short sequences, 192, 193 and 245-255 are dropped), stopping at 12 letters, so at most
  48 bytes for any byte string. CW5 (which blessed a 1 MiB result) is replaced by CW5-CW7;
  MR141-MR146 and the re-anchored MR01-MR07 pin the new code.
- test-quality-reviewer-iter1-1/2: single-key live relabel in the list (the word source, the
  icon choice) and the note window (the word source): MR136-MR138.
- test-quality-reviewer-iter1-3: the hover's cut before escape: MR139 (twelve pipes fit as
  typed, 24 escaped).
- test-quality-reviewer-iter1-4 (the 4-byte letter in `CleanWord` and in the slot's cut):
  MR140, MR141.

Runs (two at most at once, scoped with `MUTATE_SPECS` plus static, sanity and globals):
MR01-MR08 and MR140-MR146 on format, store, marker, marker_slot (738 baseline): 15 / 15
killed; MR136-MR139 on list_window, note_window, chat_hover, layout (1132 baseline): 4 / 4
killed. The whole suite is 4404 green.

### Validation iteration 2: CleanWord's byte-class edges (MR147-MR156)

test-quality-reviewer-iter2-1 (major): the rewritten `CleanWord` was only spot-checked, and 8
of 14 boundary probes survived (194-, 223-, 224-, 239- and 244-led letters, the tilde, 192 and
DEL accepted after a lead). New specs: CW9 keeps a whole letter at each edge of every range
(`~`, NBSP, `\195\191`, `\223\191`, Thai and Devanagari, `\239\188\161`, `\239\191\191`,
U+10000, U+20000, U+10FFFF, each alone, between others and thirteen in a row cut to twelve);
CW10 drops 31, 127, 128, 191, 192, 193, 245 and 255 between letters; CW11 drops a lead
whose next byte is 127, 192 or 255, and that byte. No code bug: a test gap only. MR147-MR154
are the reviewer's probes; MR155, MR156 widen the 2-byte and 3-byte upper edges. Run on
format, store, marker (731 baseline) with static, sanity and globals: 10 / 10 killed. The
whole suite is 4407 green.

### Limits

- **`|cfe` renders like `|cff`** is an in-game fact the fakes cannot prove (OQ-011): the
  in-game check for TASK-029 carries it.
- **Text widths are the model's** (`spec/helpers/text.lua`): the word cuts in the two
  tooltips (`NoteTooltip.WordRoom`) count columns as `Format.Truncate` does, an estimate;
  LY-words-2 checks the result within 268 in every profile.

## Mutants added by TASK-027

TASK-027 adds the Group Finder: the shared core `Integrations/GroupFinder/GroupFinder.lua`
(`Paused`, `Noted`, `Worst`, `FillTooltip`, `FitName`) and the Forever integration
`Integrations/GroupFinder/Forever.lua` (two allowlisted `hooksecurefunc` post-hooks, one
`HookScript("OnHide")` and the next-frame placement, four `Guard.Safe` entry points, each
paused first). The static `hook` rule becomes DR-014's allowlist. The specs run on a faithful
fake of Blizzard_GroupFinder_VanillaStyle and `C_LFGList` (`spec/helpers/lfg_forever.lua`,
pinned by `spec/harness/lfg_forever_spec.lua`) and the client's `hooksecurefunc`
(`spec/helpers/ui.lua`). "leader" and "and %d more" are in all 11 locales.

The catalog gains 160 GR entries (GR01-GR160): GR01-GR123 are the plan's, GR124-GR126 the
executor's probes P6-P8, promoted once a spec pinned them (below), GR127-GR160 validation
iteration 1's. No id collided (TASK-026
uses SC).

Where main differed from the plan's prototype (it was built on TASK-025's prototype): main's
`Format.CleanWord` rewrite, `NoteTooltip.WordRoom`/`LINE_COLUMNS` and `MarkerSlot.Set`'s
word-only budget changed nothing here. `NoteTooltip.Comment`, `lfgNotes` (Store, default true,
stored by TASK-025) and `spec/helpers/marker_style.lua` are on main as the plan assumed, and
every shared spec helper, spec and locale table this task edits was byte-identical to the
prototype's base, so the prototype's change set applied as it was. Only DESIGN.md had moved
(TASK-026's "Disabled reasons" bullet): the "Group Finder tooltip" bullet was moved by hand.

Runs (all through `tools/mutate.sh --catalog`, at most two at once, scoped with `MUTATE_SPECS`):

| Group | Entries | Scope | Result |
|---|---|---|---|
| A | GR01-GR60 | groupfinder, groupfinder_forever, harness lfg_forever, layout, static (984 tests) | 60 / 60 killed |
| B | GR61-GR113, GR117-GR123 | the same five (984) | 60 / 60 killed |
| C | GR124-GR126 | the same five, with the probe specs (987) | 3 / 3 killed |
| L | GR114-GR116 | locale_keys (25) | 3 / 3 killed |
| X | S04-S11, LF01-LF06 (static_rules.lua), TR65, LY40-LY44, LY62, LY63, LY65, LY73, LY82-LY86, LY89-LY93 (layout.lua) | static, harness text, layout, purity (954) | 34 / 34 killed |
| Y | TR01-TR09, TR11, TR12, TR37, TR39, TR41, TR42, TR50-TR56, TR64, MR128-MR130 (the tables this task changed), LP01-LP04, CI77-CI80 (Locale.lua) | locale_keys, locale_wiring, locale, format, import, layout, check_docs (1393) | 34 / 34 killed |

The TOC entries GR90 and GR91 were killed in the scoped run (a real kill). The other TOC
entries (MD27, CD38, NW178, LW143, SL37, CY40, ME52, CA45, SP54, LW71, CI67, TR13-TR17, MR126,
MR127) and the other entries on `spec/helpers/ui.lua` (F07-F106, CH80-CH85, UT38-UT44, SL65,
CA48, SP74-SP77, SP122, SP123, LW84-LW88, LY34-LY39, LY48-LY50, LY60, LY61) were not rerun: this task only added lines there (two TOC lines; one block before
`apis.install`), no entry quotes an edited line, and every anchor still occurs once.

The "Killed by" column comes from a separate TAP pass that applies each mutant to a copy and
runs groupfinder, groupfinder_forever, harness lfg_forever and static (the test's tag, or its
name for a static or harness test); GR21 and GR59 fail none of those and were found with
layout_spec (FT-widest, FL-widest).

| Mutant | File | Bug | After | Killed by |
|---|---|---|---|---|
| GR01 | `Integrations/GroupFinder/GroupFinder.lua` | Paused: the lock is ignored (LFG-003) | KILLED (976 / 8 / 0, scoped) | GF-paused, FR-locked (+4 more) |
| GR02 | `Integrations/GroupFinder/GroupFinder.lua` | Paused: the setting is read before the lock (SAFE-009) | KILLED (978 / 6 / 0, scoped) | GF-paused, FR-locked (+2 more) |
| GR03 | `Integrations/GroupFinder/GroupFinder.lua` | Paused: a missing setting counts as on | KILLED (982 / 2 / 0, scoped) | GF-paused, GroupFinder.Paused asks the lock first and only then the set |
| GR04 | `Integrations/GroupFinder/GroupFinder.lua` | Paused: lfgNotes is ignored (LFG-001) | KILLED (980 / 4 / 0, scoped) | GF-paused, FR-setting, FT-off, GroupFinder.Paused asks the lock first and only then the set |
| GR05 | `Integrations/GroupFinder/GroupFinder.lua` | vetted: the type is asked before Guard.CanRead | KILLED (982 / 2 / 0, scoped) | GF-secret, vetted vets v with Guard.CanRead before any other use |
| GR06 | `Integrations/GroupFinder/GroupFinder.lua` | vetted: a secret of the right kind passes (LFG-005) | KILLED (977 / 4 / 4, scoped) | GF-secret (+5 more) |
| GR07 | `Integrations/GroupFinder/GroupFinder.lua` | Noted: the result id is not vetted | KILLED (979 / 3 / 2, scoped) | GF-secret (+1 more) |
| GR08 | `Integrations/GroupFinder/GroupFinder.lua` | Noted: numMembers is not vetted | KILLED (982 / 1 / 1, scoped) | GF-secret |
| GR09 | `Integrations/GroupFinder/GroupFinder.lua` | Noted: the leader is never read | KILLED (918 / 59 / 7, scoped) | GF-noted, GF-secret (+15 more) |
| GR10 | `Integrations/GroupFinder/GroupFinder.lua` | Noted: 41 members scanned (LFG-019) | KILLED (983 / 1 / 0, scoped) | GF-secret |
| GR11 | `Integrations/GroupFinder/GroupFinder.lua` | Noted: the member flagged isLeader is listed as a member | KILLED (981 / 3 / 0, scoped) | GF-secret, FR-locked |
| GR12 | `Integrations/GroupFinder/GroupFinder.lua` | Noted: isLeader is not vetted | KILLED (983 / 1 / 0, scoped) | GF-secret |
| GR13 | `Integrations/GroupFinder/GroupFinder.lua` | add: a first name alone keys a note (LFG-006) | KILLED (983 / 1 / 0, scoped) | GF-secret |
| GR14 | `Integrations/GroupFinder/GroupFinder.lua` | add: a key listed twice (the leader once) | KILLED (982 / 2 / 0, scoped) | GF-noted, GF-secret |
| GR15 | `Integrations/GroupFinder/GroupFinder.lua` | add: no entry is the leader | KILLED (950 / 32 / 2, scoped) | GF-noted, FR-leader, FR-member (+6 more) |
| GR16 | `Integrations/GroupFinder/GroupFinder.lua` | add: an unnoted name is listed | KILLED (972 / 7 / 14, scoped) | GF-noted, GF-secret (+11 more) |
| GR17 | `Integrations/GroupFinder/GroupFinder.lua` | sort: the leader last | KILLED (951 / 32 / 1, scoped) | GF-noted, GF-secret (+5 more) |
| GR18 | `Integrations/GroupFinder/GroupFinder.lua` | sort: the least severe first | KILLED (983 / 1 / 0, scoped) | GF-noted |
| GR19 | `Integrations/GroupFinder/GroupFinder.lua` | sort: names in reverse | KILLED (983 / 1 / 0, scoped) | GF-noted |
| GR20 | `Integrations/GroupFinder/GroupFinder.lua` | Noted: not sorted | KILLED (983 / 1 / 0, scoped) | GF-noted |
| GR21 | `Integrations/GroupFinder/GroupFinder.lua` | Noted: the total stops at MAX_PLAYERS (no and N more) | KILLED (960 / 0 / 24, scoped) | FT-widest (+20 more) |
| GR22 | `Integrations/GroupFinder/GroupFinder.lua` | Worst: the leader is never skipped | KILLED (978 / 6 / 0, scoped) | GF-worst, FR-leader, FR-solo, FR-setting (+2 more) |
| GR23 | `Integrations/GroupFinder/GroupFinder.lua` | Worst: the least severe (LFG-009) | KILLED (982 / 2 / 0, scoped) | GF-worst, FR-member |
| GR24 | `Integrations/GroupFinder/GroupFinder.lua` | FillTooltip: no logo line | KILLED (950 / 31 / 3, scoped) | GF-tooltip (+6 more) |
| GR25 | `Integrations/GroupFinder/GroupFinder.lua` | FillTooltip: every noted player listed | KILLED (959 / 25 / 0, scoped) | GF-tooltip |
| GR26 | `Integrations/GroupFinder/GroupFinder.lua` | FillTooltip: the leader tag on every name | KILLED (981 / 3 / 0, scoped) | GF-tooltip, FT-raid |
| GR27 | `Integrations/GroupFinder/GroupFinder.lua` | FillTooltip: the name unescaped | KILLED (983 / 1 / 0, scoped) | GF-tooltip |
| GR28 | `Integrations/GroupFinder/GroupFinder.lua` | FillTooltip: the word unescaped (MARK-012) | KILLED (983 / 1 / 0, scoped) | GF-tooltip |
| GR29 | `Integrations/GroupFinder/GroupFinder.lua` | FillTooltip: the comment cut to 3 lines | KILLED (983 / 1 / 0, scoped) | GF-tooltip |
| GR30 | `Integrations/GroupFinder/GroupFinder.lua` | FillTooltip: the separator in white | KILLED (983 / 1 / 0, scoped) | GF-tooltip |
| GR31 | `Integrations/GroupFinder/GroupFinder.lua` | FillTooltip: the word in the fill hue | KILLED (983 / 1 / 0, scoped) | GF-tooltip |
| GR32 | `Integrations/GroupFinder/GroupFinder.lua` | FillTooltip: names in white, not class colour | KILLED (983 / 1 / 0, scoped) | GF-tooltip |
| GR33 | `Integrations/GroupFinder/GroupFinder.lua` | FillTooltip: and N more counts every noted player | KILLED (959 / 25 / 0, scoped) | GF-tooltip |
| GR34 | `Integrations/GroupFinder/GroupFinder.lua` | FillTooltip: and 0 more after exactly 5 | KILLED (983 / 1 / 0, scoped) | GF-tooltip |
| GR35 | `Integrations/GroupFinder/GroupFinder.lua` | FillTooltip: the name line does not wrap | KILLED (982 / 2 / 0, scoped) | GF-tooltip |
| GR36 | `Integrations/GroupFinder/GroupFinder.lua` | FitName: a short name gets a fixed width too | KILLED (982 / 2 / 0, scoped) | GF-fit, FR-leader |
| GR37 | `Integrations/GroupFinder/GroupFinder.lua` | FitName: no floor (a negative width) | KILLED (983 / 1 / 0, scoped) | GF-fit |
| GR38 | `Integrations/GroupFinder/GroupFinder.lua` | FitName: the slot is not taken from the room (LFG-012) | KILLED (934 / 50 / 0, scoped) | GF-fit |
| GR39 | `Integrations/GroupFinder/GroupFinder.lua` | FitName: the text width is not vetted | KILLED (982 / 1 / 2, scoped) | GF-fit, FR-secret, suite after_each |
| GR40 | `Integrations/GroupFinder/GroupFinder.lua` | FillTooltip: a blank comment still adds the separator | KILLED (982 / 2 / 0, scoped) | GF-tooltip |
| GR41 | `Integrations/GroupFinder/Forever.lua` | number: the type is asked before Guard.CanRead | KILLED (983 / 1 / 0, scoped) | number vets v with Guard.CanRead before any other use |
| GR42 | `Integrations/GroupFinder/Forever.lua` | frame: a secret row is indexed | KILLED (982 / 2 / 0, scoped) | FR-secret, frame vets v with Guard.CanRead before any other use |
| GR43 | `Integrations/GroupFinder/Forever.lua` | shown: IsShown is truth-tested unvetted | KILLED (983 / 1 / 0, scoped) | shown vets v with Guard.CanRead before any other use |
| GR44 | `Integrations/GroupFinder/Forever.lua` | hideAll: the tooltip stays (LFG-004) | KILLED (979 / 5 / 0, scoped) | FR-locked (+1 more) |
| GR45 | `Integrations/GroupFinder/Forever.lua` | hideAll: the slots stay (LFG-003) | KILLED (978 / 6 / 0, scoped) | FR-setting, FR-locked (+2 more) |
| GR46 | `Integrations/GroupFinder/Forever.lua` | hideSlot: the + stays | KILLED (977 / 7 / 0, scoped) | FR-pool, FR-locked (+3 more) |
| GR47 | `Integrations/GroupFinder/Forever.lua` | drawRow: the row is not vetted | KILLED (983 / 1 / 1, scoped) | FR-secret, suite after_each |
| GR48 | `Integrations/GroupFinder/Forever.lua` | drawRow: a pooled row keeps its slot (LFG-008) | KILLED (982 / 2 / 0, scoped) | FR-pool, FR-secret, FR-delisted |
| GR49 | `Integrations/GroupFinder/Forever.lua` | drawRow: a member shown as the leader | KILLED (983 / 1 / 0, scoped) | FR-member |
| GR50 | `Integrations/GroupFinder/Forever.lua` | drawRow: the member part counts the leader | KILLED (979 / 5 / 0, scoped) | FR-leader, FR-solo, FR-setting, FR-split (+1 more) |
| GR51 | `Integrations/GroupFinder/Forever.lua` | drawRow: an unreadable name width still moves the name | KILLED (983 / 1 / 0, scoped) | FR-secret |
| GR52 | `Integrations/GroupFinder/Forever.lua` | drawRow: the name is not moved (LFG-018) | KILLED (932 / 52 / 0, scoped) | FR-leader, FR-member, FR-solo, FR-setting |
| GR53 | `Integrations/GroupFinder/Forever.lua` | drawRow: the shift is added to the current offset (twice moves twice) | KILLED (983 / 1 / 0, scoped) | FR-twice |
| GR54 | `Integrations/GroupFinder/Forever.lua` | drawRow: no gap between slot and name | KILLED (980 / 4 / 0, scoped) | FR-leader, FR-member, FR-solo, FR-setting |
| GR55 | `Integrations/GroupFinder/Forever.lua` | geometry: solo and group anchors swapped | KILLED (956 / 28 / 0, scoped) | FR-leader, FR-member, FR-solo, FR-setting (+1 more) |
| GR56 | `Integrations/GroupFinder/Forever.lua` | geometry: the icons' widths are not taken from the room | KILLED (935 / 49 / 0, scoped) | FR-plus |
| GR57 | `Integrations/GroupFinder/Forever.lua` | geometry: an unreadable icon width counts as 0 | KILLED (983 / 1 / 0, scoped) | FR-secret |
| GR58 | `Integrations/GroupFinder/Forever.lua` | fill: no room kept for the member part (the slot passes 40%) | KILLED (958 / 26 / 0, scoped) | FR-split, FR-plus |
| GR59 | `Integrations/GroupFinder/Forever.lua` | wordBudget: the icon is not taken from the word's budget | KILLED (960 / 24 / 0, scoped) | FL-widest (+20 more) |
| GR60 | `Integrations/GroupFinder/Forever.lua` | fill: the + keeps its font's colour | KILLED (982 / 0 / 2, scoped) | FR-member |
| GR61 | `Integrations/GroupFinder/Forever.lua` | fill: the + touches the leader's part | KILLED (983 / 1 / 0, scoped) | FR-member |
| GR62 | `Integrations/GroupFinder/Forever.lua` | fill: the member's marker over the + | KILLED (982 / 2 / 0, scoped) | FR-member, FR-plus |
| GR63 | `Integrations/GroupFinder/Forever.lua` | row icons at 13, not Icons.SIZES.row | KILLED (981 / 3 / 0, scoped) | FR-leader, FR-member, FR-solo |
| GR64 | `Integrations/GroupFinder/Forever.lua` | place: the slot above the name line's middle | KILLED (983 / 1 / 0, scoped) | FR-leader |
| GR65 | `Integrations/GroupFinder/Forever.lua` | slotFor: the + in another font than the word | KILLED (983 / 1 / 0, scoped) | FR-member |
| GR66 | `Integrations/GroupFinder/Forever.lua` | showTip: one noted player is not enough | KILLED (979 / 1 / 4, scoped) | FT-show, FT-hide, FT-lock, FT-none (+1 more) |
| GR67 | `Integrations/GroupFinder/Forever.lua` | showTip: owned by UIParent, not Blizzard's tooltip | KILLED (983 / 1 / 0, scoped) | FT-show |
| GR68 | `Integrations/GroupFinder/Forever.lua` | showTip: no 268 width | KILLED (958 / 26 / 0, scoped) | FT-show, FT-edge |
| GR69 | `Integrations/GroupFinder/Forever.lua` | showTip: the placement is never queued (LFG-020) | KILLED (977 / 3 / 4, scoped) | FR-locked (+4 more) |
| GR70 | `Integrations/GroupFinder/Forever.lua` | showTip: a timer for every refresh | KILLED (983 / 1 / 0, scoped) | FT-show |
| GR71 | `Integrations/GroupFinder/Forever.lua` | showTip: a refresh drops the spot | KILLED (983 / 1 / 0, scoped) | FT-edge |
| GR72 | `Integrations/GroupFinder/Forever.lua` | spot: below fits without our height | KILLED (982 / 2 / 0, scoped) | FT-edge |
| GR73 | `Integrations/GroupFinder/Forever.lua` | spot: right fits without our width | KILLED (983 / 1 / 0, scoped) | FT-edge |
| GR74 | `Integrations/GroupFinder/Forever.lua` | spot: left where right fits (order) | KILLED (982 / 2 / 0, scoped) | FT-edge |
| GR75 | `Integrations/GroupFinder/Forever.lua` | spot: none fits goes right, not below clamped | KILLED (983 / 1 / 0, scoped) | FT-edge |
| GR76 | `Integrations/GroupFinder/Forever.lua` | spot: below ignores the screen's right edge | KILLED (983 / 1 / 0, scoped) | FT-edge |
| GR77 | `Integrations/GroupFinder/Forever.lua` | placeTip: the spot is not applied | KILLED (982 / 2 / 0, scoped) | FT-edge |
| GR78 | `Integrations/GroupFinder/Forever.lua` | anchor: right of Blizzard's with no gap | KILLED (982 / 2 / 0, scoped) | FT-edge |
| GR79 | `Integrations/GroupFinder/Forever.lua` | rowHook: the lock check moved below the first read (SAFE-009) | KILLED (979 / 5 / 0, scoped) | FR-setting, FR-locked, FT-lock (+1 more) |
| GR80 | `Integrations/GroupFinder/Forever.lua` | tipHook: the lock check moved below the first read (SAFE-009) | KILLED (981 / 3 / 0, scoped) | FR-locked, FT-lock, tipHook starts with the lock check (SAFE-009) |
| GR81 | `Integrations/GroupFinder/Forever.lua` | hideHook: hides only when paused | KILLED (982 / 2 / 0, scoped) | FT-edge, FT-hide |
| GR82 | `Integrations/GroupFinder/Forever.lua` | placeHook: the lock check moved below the placement (SAFE-009) | KILLED (982 / 2 / 0, scoped) | FR-locked, placeHook starts with the lock check (SAFE-009) |
| GR83 | `Integrations/GroupFinder/Forever.lua` | rowHook: never paused | KILLED (979 / 5 / 0, scoped) | FR-setting, FR-locked, FT-lock (+1 more) |
| GR84 | `Integrations/GroupFinder/Forever.lua` | activate: hooks without a tooltip frame | KILLED (982 / 2 / 2, scoped) | FL-missing, suite after_each |
| GR85 | `Integrations/GroupFinder/Forever.lua` | activate: the tooltip update gets the row hook | KILLED (946 / 25 / 13, scoped) | FR-locked (+11 more) |
| GR86 | `Integrations/GroupFinder/Forever.lua` | activate: OnHide is not hooked (LFG-021) | KILLED (979 / 4 / 1, scoped) | FR-locked, FT-edge, FT-hide, FL-load (+1 more) |
| GR87 | `Integrations/GroupFinder/Forever.lua` | activate: reports itself off | KILLED (983 / 1 / 0, scoped) | FL-load |
| GR88 | `Integrations/GroupFinder/Forever.lua` | watches Blizzard_GroupFinder (Retail's) instead | KILLED (877 / 82 / 25, scoped) | FR-leader, FR-member, FR-solo (+33 more) |
| GR89 | `Integrations/GroupFinder/Forever.lua` | activates at file load, not through Init (LFG-002) | KILLED (983 / 1 / 0, scoped) | FL-load |
| GR90 | `PlayerCodex_Mainline.toc` | Forever.lua is not in the TOC | KILLED (877 / 82 / 25, scoped) | FR-leader, FR-member, FR-solo (+33 more) |
| GR91 | `PlayerCodex_Mainline.toc` | GroupFinder.lua is not in the TOC | KILLED (847 / 80 / 160, scoped) | GF-paused, GF-noted (+65 more) |
| GR92 | `spec/helpers/static_rules.lua` | hook rule: the allowlist applies anywhere | KILLED (982 / 2 / 0, scoped) | the hook rule fails any other hooksecurefunc there: another , the hook rule fails an allowlisted hook anywhere else |
| GR93 | `spec/helpers/static_rules.lua` | hook rule: any string-named global passes | KILLED (983 / 1 / 0, scoped) | the hook rule fails any other hooksecurefunc there: another  |
| GR94 | `spec/helpers/static_rules.lua` | hook rule: a line with one allowed hook passes whole | KILLED (983 / 1 / 0, scoped) | the hook rule fails any other hooksecurefunc there: another  |
| GR95 | `spec/helpers/static_rules.lua` | hook rule: a sixth global allowed | KILLED (983 / 1 / 0, scoped) | the hook rule allows exactly DR-014's five globals |
| GR96 | `spec/helpers/static_rules.lua` | hook rule: sub-folders and XML allowed | KILLED (983 / 1 / 0, scoped) | the hook rule fails any other hooksecurefunc there: another  |
| GR97 | `spec/helpers/lfg_forever.lua` | fake: the solo name at the crown's TOPRIGHT | KILLED (981 / 3 / 0, scoped) | FR-pool, FR-setting, FK2 |
| GR98 | `spec/helpers/lfg_forever.lua` | fake: the name's width is not reset | KILLED (980 / 4 / 0, scoped) | FR-pool, FR-locked, FR-secret, FK4 |
| GR99 | `spec/helpers/lfg_forever.lua` | fake: the cap ignores the Discord icon | KILLED (983 / 1 / 0, scoped) | FK4 |
| GR100 | `spec/helpers/lfg_forever.lua` | fake: OnEnter calls the tooltip function it saw at load | KILLED (945 / 26 / 13, scoped) | FR-locked (+12 more) |
| GR101 | `spec/helpers/lfg_forever.lua` | fake: the tooltip lists members past 10 | KILLED (982 / 2 / 0, scoped) | FT-raid, FK6 |
| GR102 | `spec/helpers/lfg_forever.lua` | fake: Blizzard's own reads are counted as the addon's | KILLED (981 / 3 / 0, scoped) | FR-locked, FT-lock, FK7 |
| GR103 | `spec/helpers/lfg_forever.lua` | fake: loading fires no ADDON_LOADED | KILLED (877 / 82 / 25, scoped) | FR-leader, FR-member, FR-solo (+33 more) |
| GR104 | `spec/helpers/lfg_forever.lua` | fake: the tooltip is not clamped | KILLED (982 / 2 / 0, scoped) | FT-edge, FK8 |
| GR105 | `spec/helpers/lfg_forever.lua` | fake: a secret argument is accepted | KILLED (983 / 1 / 0, scoped) | FK7 |
| GR106 | `spec/helpers/lfg_forever.lua` | fake: a hidden Discord icon keeps its width | KILLED (983 / 1 / 0, scoped) | FK10 |
| GR107 | `spec/helpers/lfg_forever.lua` | fake: Show does not lay a template tooltip out | KILLED (980 / 4 / 0, scoped) | FT-edge, FK9 |
| GR108 | `spec/helpers/lfg_forever.lua` | fake: an update under the cursor does not end in OnEnter | KILLED (983 / 1 / 0, scoped) | FK5 |
| GR109 | `spec/helpers/ui.lua` | hooksecurefunc: the hook runs before the original | KILLED (929 / 55 / 0, scoped) | FR-leader, FR-member, FR-solo, FR-twice (+3 more) |
| GR110 | `spec/helpers/ui.lua` | hooksecurefunc: the original's results are lost | KILLED (982 / 2 / 0, scoped) | HS1, HS2 |
| GR111 | `spec/helpers/ui.lua` | hooksecurefunc: the global counts as the addon's write | KILLED (983 / 1 / 0, scoped) | HS1 |
| GR112 | `spec/helpers/ui.lua` | hooksecurefunc: strict_safe does not check the hook | KILLED (983 / 1 / 0, scoped) | HS3 |
| GR113 | `spec/helpers/ui.lua` | hooksecurefunc: a missing target is accepted | KILLED (983 / 1 / 0, scoped) | HS2 |
| GR114 | `Locales/deDE.lua` | deDE: leader left in English | KILLED (24 / 1 / 0, scoped) |  |
| GR115 | `Locales/zhCN.lua` | zhCN: no and %d more | KILLED (23 / 1 / 1, scoped) |  |
| GR116 | `Locales/Locale.lua` | and %d more has no English forms | KILLED (23 / 1 / 1, scoped) |  |
| GR117 | `Integrations/GroupFinder/Forever.lua` | rowHook: paused, it returns with our regions shown (LFG-003) | KILLED (980 / 4 / 0, scoped) | FR-setting, FR-locked, rowHook starts with the lock check (SAFE-009) |
| GR118 | `Integrations/GroupFinder/Forever.lua` | tipHook: paused, it returns with ours shown (LFG-004) | KILLED (982 / 2 / 0, scoped) | FR-locked, tipHook starts with the lock check (SAFE-009) |
| GR119 | `Integrations/GroupFinder/Forever.lua` | hideHook: paused, it hides nothing | KILLED (982 / 2 / 0, scoped) | FR-locked, hideHook starts with the lock check (SAFE-009) |
| GR120 | `Integrations/GroupFinder/Forever.lua` | placeHook: paused, it returns with ours shown | KILLED (982 / 2 / 0, scoped) | FR-locked, placeHook starts with the lock check (SAFE-009) |
| GR121 | `Integrations/GroupFinder/Forever.lua` | showTip: a new show starts at the last spot | KILLED (983 / 1 / 0, scoped) | FT-edge |
| GR122 | `Integrations/GroupFinder/Forever.lua` | the tooltip is not clamped to the screen | KILLED (983 / 1 / 0, scoped) | FT-edge |
| GR123 | `Integrations/GroupFinder/Forever.lua` | the tooltip in the default strata, under the Group Finder | KILLED (983 / 1 / 0, scoped) | FT-show |
| GR124 | `Integrations/GroupFinder/GroupFinder.lua` | Noted: a member with an unreadable leader flag is skipped (probe P6) | KILLED (986 / 1 / 0, scoped) | GF-secret |
| GR125 | `Integrations/GroupFinder/Forever.lua` | geometry: an unreadable offset key is used (probe P7) | KILLED (986 / 1 / 1, scoped) | FR-secret, suite after_each |
| GR126 | `Integrations/GroupFinder/Forever.lua` | spot: an unreadable position is compared (probe P8) | KILLED (986 / 1 / 0, scoped) | FT-edge |

### Validation iteration 1

Findings fixed here: design-consistency-1 (ActivityName), code-quality-1 and test-quality-1 to 6
(the pending flag, the tooltip refresh, per-read secret vetting, the spot edges, non-interference,
the FitName floor), security-1 and security-2.

- **ActivityName** (design-consistency-1): no longer a known limit. It is counter-anchored to the
  name's BOTTOMLEFT at x = -slot width while the slot shifts the name, and put back at 0, -2 when
  the slot is hidden, the row has nobody noted, `lfgNotes` is off, or the hooks are paused (that
  write reads nothing). Specs: FR-activity (drawn exactly where Blizzard's unshifted layout puts
  it for a long activity and for "3 activities", solo, group and with icons; once however often
  the hook runs; a recycled row, a setting and a lock restore it; a row never noted is never
  touched), FL-activity (in every profile and style mode its right edge stays at or left of
  DataDisplay's right less 104, for the widest text Blizzard's own line fits), FK11 (the fake's
  ActivityName: 0 x 15, TOPLEFT on the name's BOTTOMLEFT, text from the update). GR151-GR155.
- **Surviving probes, now killed:** P5/E1 (`hideTip` without `pending = false`, GR128; no longer
  an equivalent mutant: a lock while a placement is queued strands the next show), the
  pending flag after a placement (GR127), P6 the stale placement (GR133), P7 and Q35 the refresh
  of a shown tooltip (GR129, GR130), P3 and P4 the left width and the exact-fit right edge
  (GR131, GR132), P10 to P14 and the per-operand secret reads (GR134-GR150: NameMaxWidth,
  PartyIcon, Name, ActivityName, the side icons, each of the seven reads in `spot`, the two
  `C_LFGList` answers, and the type halves of `frame`, `number` and `vetted`, tested with a
  secret and with a readable number or string), Q16/Q17 non-interference (GR159, GR160: unlocked,
  every Blizzard frame is wrapped and the hooks may only call Name:SetPoint, Name:SetWidth and
  ActivityName:SetPoint), Q20 the FitName floor (GR158). P1 (`l >= 0`) and `t <= sh` were dead
  terms (Blizzard's tooltip is clamped to the screen, Browse.xml:361); they and the `sh` read are
  removed from `spot`, and GR72, GR73, GR74, GR76 and GR126 re-anchored on the new lines.
- **security-2:** `Noted` and `FitName` ask `Paused()` themselves (GR156, GR157; GF-lock, and
  the static lock-first rule for both).

Runs (one at a time, `MUTATE_SPECS` = groupfinder, groupfinder_forever, static, sanity, globals;
326 tests, baseline passing): GR127-GR160 34 / 34 killed (GR149 first survived, then a
readable-string case for the number keys killed it); GR72-GR76 and GR126 re-anchored, 6 / 6
killed. The whole catalog GR01-GR126 was rerun on the same specs plus harness lfg_forever, purity
and locale_keys (396): 124 / 126 killed; GR21 and GR59 are killed by layout_spec only (as before:
FT-widest, FL-widest) and were rerun with it (1215 tests): 2 / 2 killed. GR152 also with it:
killed.

| Mutant | File | Bug | After | Killed by |
|---|---|---|---|---|
| GR127 | `Integrations/GroupFinder/Forever.lua` | placeTip: the pending flag stays set after a placement (validation: code-quality-1) | KILLED (328 / 1 / 0, scoped) | FT-refresh |
| GR128 | `Integrations/GroupFinder/Forever.lua` | hideTip: pending is not reset (validation: test-quality-1, was E1) | KILLED (327 / 2 / 0, scoped) | FT-lock, FT-hide |
| GR129 | `Integrations/GroupFinder/Forever.lua` | showTip: a listing with nobody noted leaves the shown tooltip up (validation: test-quality-2, P7) | KILLED (328 / 1 / 0, scoped) | FT-refresh |
| GR130 | `Integrations/GroupFinder/Forever.lua` | showTip: SetOwner only when not shown, a refresh appends (validation: test-quality-2, Q35) | KILLED (328 / 1 / 0, scoped) | FT-refresh |
| GR131 | `Integrations/GroupFinder/Forever.lua` | spot: left fits without its width (validation: test-quality-4, P3) | KILLED (328 / 1 / 0, scoped) | FT-edge |
| GR132 | `Integrations/GroupFinder/Forever.lua` | spot: right needs a pixel more than the screen has (validation: test-quality-4, P4) | KILLED (328 / 1 / 0, scoped) | FT-edge |
| GR133 | `Integrations/GroupFinder/Forever.lua` | placeTip: a stale placement runs after the tooltip hid (validation: test-quality-1, P6) | KILLED (328 / 1 / 0, scoped) | FT-hide |
| GR134 | `Integrations/GroupFinder/Forever.lua` | geometry: NameMaxWidth is not vetted (validation: test-quality-3, P10) | KILLED (326 / 3 / 3, scoped) | FR-secret |
| GR135 | `Integrations/GroupFinder/Forever.lua` | geometry: PartyIcon is not vetted (validation: security-1) | KILLED (326 / 3 / 3, scoped) | FR-secret |
| GR136 | `Integrations/GroupFinder/Forever.lua` | geometry: Name is not vetted (validation: security-1) | KILLED (326 / 3 / 3, scoped) | FR-secret |
| GR137 | `Integrations/GroupFinder/Forever.lua` | geometry: ActivityName is not vetted (validation: design-consistency-1) | KILLED (325 / 4 / 4, scoped) | FR-secret |
| GR138 | `Integrations/GroupFinder/Forever.lua` | geometry: a side icon is not vetted (validation: security-1, P11) | KILLED (323 / 6 / 6, scoped) | FR-secret |
| GR139 | `Integrations/GroupFinder/Forever.lua` | spot: Blizzard's left is not checked for readability (validation: test-quality-3, per operand) | KILLED (327 / 2 / 0, scoped) | FT-edge |
| GR140 | `Integrations/GroupFinder/Forever.lua` | spot: Blizzard's right is not checked for readability (validation: test-quality-3, per operand) | KILLED (328 / 1 / 1, scoped) | FT-edge |
| GR141 | `Integrations/GroupFinder/Forever.lua` | spot: Blizzard's top is not checked for readability (validation: test-quality-3, per operand) | KILLED (328 / 1 / 1, scoped) | FT-edge |
| GR142 | `Integrations/GroupFinder/Forever.lua` | spot: Blizzard's bottom is not checked for readability (validation: test-quality-3, P12) | KILLED (328 / 1 / 1, scoped) | FT-edge |
| GR143 | `Integrations/GroupFinder/Forever.lua` | spot: our width is not checked for readability (validation: test-quality-3, per operand) | KILLED (328 / 1 / 1, scoped) | FT-edge |
| GR144 | `Integrations/GroupFinder/Forever.lua` | spot: our height is not checked for readability (validation: test-quality-3, per operand) | KILLED (328 / 1 / 1, scoped) | FT-edge |
| GR145 | `Integrations/GroupFinder/Forever.lua` | spot: the screen's width is not checked for readability (validation: test-quality-3, P13) | KILLED (328 / 1 / 1, scoped) | FT-edge |
| GR146 | `Integrations/GroupFinder/GroupFinder.lua` | Noted: GetSearchResultInfo's answer is not vetted (validation: test-quality-3, P8) | KILLED (327 / 2 / 2, scoped) | FR-secret |
| GR147 | `Integrations/GroupFinder/GroupFinder.lua` | Noted: GetSearchResultPlayerInfo's answer is not vetted (validation: test-quality-3, P9) | KILLED (327 / 2 / 2, scoped) | FR-secret |
| GR148 | `Integrations/GroupFinder/Forever.lua` | frame: a readable non-table passes (validation: test-quality-3, P14) | KILLED (319 / 10 / 10, scoped) | FR-secret |
| GR149 | `Integrations/GroupFinder/Forever.lua` | number: a readable non-number passes (validation: test-quality-3) | KILLED (326 / 3 / 3, scoped) | FR-secret |
| GR150 | `Integrations/GroupFinder/GroupFinder.lua` | vetted: a readable value of the wrong type passes (validation: test-quality-3) | KILLED (323 / 6 / 2, scoped) | GF-secret, FR-secret |
| GR151 | `Integrations/GroupFinder/Forever.lua` | hideSlot: ActivityName is not put back (validation: design-consistency-1) | KILLED (325 / 3 / 1, scoped) | FR-activity, FR-secret |
| GR152 | `Integrations/GroupFinder/Forever.lua` | drawRow: ActivityName is not counter-anchored (validation: design-consistency-1) | KILLED (318 / 11 / 0, scoped) | FR-activity, FR-nointerference |
| GR153 | `Integrations/GroupFinder/Forever.lua` | anchorActivity: the counter-offset points the wrong way (validation: design-consistency-1) | KILLED (320 / 9 / 0, scoped) | FR-activity |
| GR154 | `Integrations/GroupFinder/Forever.lua` | anchorActivity: ActivityName loses its 2 units under the name (validation: design-consistency-1) | KILLED (317 / 11 / 1, scoped) | FR-activity, FR-secret |
| GR155 | `Integrations/GroupFinder/Forever.lua` | anchorActivity: the counter-offset is half the shift (validation: design-consistency-1) | KILLED (321 / 8 / 0, scoped) | FR-activity |
| GR156 | `Integrations/GroupFinder/GroupFinder.lua` | Noted: does not ask Paused() itself (validation: security-2) | KILLED (326 / 3 / 0, scoped) | GF-lock, the static pause-check rules |
| GR157 | `Integrations/GroupFinder/GroupFinder.lua` | FitName: does not ask Paused() itself (validation: security-2) | KILLED (326 / 3 / 0, scoped) | GF-lock, the static pause-check rules |
| GR158 | `Integrations/GroupFinder/GroupFinder.lua` | FitName: the floor is 0, as wide as the text (validation: test-quality-6, Q20) | KILLED (328 / 1 / 0, scoped) | GF-fit |
| GR159 | `Integrations/GroupFinder/Forever.lua` | showTip: Blizzard's tooltip is dimmed (validation: test-quality-5, Q16) | KILLED (328 / 1 / 0, scoped) | FR-nointerference |
| GR160 | `Integrations/GroupFinder/Forever.lua` | drawRow: Blizzard's row is dimmed (validation: test-quality-5, Q17) | KILLED (327 / 2 / 0, scoped) | FR-nointerference |

### Fresh probes (the executor's, a scratch catalog)

Nine probes beyond the plan's catalog, on the targeted specs (groupfinder, groupfinder_forever,
harness lfg_forever), two of them by hand:

- Killed at once (3): `FitName` setting the width when it equals the text's (GF-fit, FR-leader);
  `drawRow` laying a slot out with nobody noted (FR-pool, FR-secret); `Worst` comparing the
  first entry with nil (GF-worst and 15 more, and the Guard ring).
- Survived, then pinned (3): P6, a member whose `isLeader` is unreadable skipped (the plan's
  spec put the secret flag on the leader only): GF-secret "lists a member whose leader flag is
  unreadable, vetted"; GR124. P7, an unreadable name offset key used in arithmetic: FR-secret
  "an unreadable name offset key: no slot, the name left as it is"; GR125. P8, an unreadable
  position of Blizzard's tooltip compared: FT-edge "an unreadable position of Blizzard's
  tooltip: under it, nothing compared"; GR126. Each would have been a Lua error caught by
  `Guard.Safe` in game (P7, P8) or a missing marker (P6).
- P2 and P3 (two hunks, by hand): `ns.MarkerSlot` read once at the top of `Forever.lua`, and
  `ns.NoteTooltip` at the top of `GroupFinder.lua` (each nil at load: UI/ loads after
  Integrations/). Killed: 167 and 83 failing tests ("attempt to index upvalue 'MarkerSlot' /
  'NoteTooltip' (a nil value)": FL-boot, every FR spec, GF-tooltip).
- E1, below.

### Equivalent mutants (not in the catalog)

- **E1, `hideTip` without `pending = false`:** was equivalent on the executor's specs; validation iteration 1 found the case that tells it apart (a lock while a placement is queued) and pinned it: GR128, killed.

### Limits

- `DataDisplay`'s frame (200 wide at RIGHT -2) already lies under Blizzard's own longest name
  line, so FL-widest checks our regions stay clear of it and the name line ends by Blizzard's.
- A comment with a run of more than 40 columns without a space: `Format.Truncate` counts it as
  split, the client draws it unbroken, wider than 268 (as in the chat hover).
- No refresh of visible rows on a setting change: the next Blizzard update shows it (LFG-013).
- The fake's stand-ins (crown 16, tooltip rows 14, padding 10, "Lvl") are not in Blizzard's
  source; every assertion is relative to them. The real GameTooltip's layout is modelled
  (`ui.TEMPLATES.GameTooltipTemplate` in lfg_forever.lua), not measured.
## Mutants added by TASK-026

TASK-026 rebuilds the settings panel as one column in `PlayerCodexSettingsScroll`, a
`ScrollFrameTemplate` frame over the Options canvas less the bar's 14-unit gutter: the title and
rule, three toggles ("Show ratings in chat", "Show notes in player tooltips", "Show notes in the
Group Finder"), "How ratings look" (Show icon / Show word, the two word radios, three word
boxes), the status line and the import block. The fakes gain `ScrollFrameTemplate` (with the
ScrollBarMixin part of `MinimalScrollBar`), `UIRadioButtonTemplate`, `InputBoxTemplate`, the
wheel, `IsShiftKeyDown`, a click into an edit box, Escape over the Settings panel, hit-rect
insets and `ChatFontNormal`'s heights. Ten strings in all 11 locales; "Show status icons in
chat" is gone.

Main differed from the plan's assumptions (the plan was prototyped on TASK-025's prototype):
TASK-025's MR ids were renumbered on main, so every re-anchored or retired entry was found by
its file and `old` text, not its id; the rewritten `Format.CleanWord` (whole letters only,
controls dropped, leading spaces skipped, trailing spaces trimmed) gives the same results for
every word the SP-type and SP-words specs type ("  Meh \t" stores "Meh", "Ninja " stores
"Ninja", "Ninja looter" keeps its space), so no spec changed. No SC id collided.

Runs (all through `tools/mutate.sh --catalog`, at most two at once, scoped with
`MUTATE_SPECS`; the hygiene specs are static, sanity, globals and purity):

| Group | Entries | Scope | Result |
|---|---|---|---|
| A1, A2 | every entry on `UI/SettingsPanel.lua`: the SP and LY families and SC01-SC92 | settings, layout and the hygiene specs (974 tests) | 187 / 187 killed |
| B2 | the fakes: F68, SC93-SC111, SC122 | ui (harness), text (harness), settings, note_window, list_window, layout and the hygiene specs (1461) | 21 / 21 killed |
| C | the strings and docs: SC112-SC118, TR48, DK76, DK89 | locale_keys, locale_wiring, check_docs, locale and the hygiene specs (465) | 10 / 10 killed |
| N | SC119-SC121 (promoted probes on SettingsPanel) | settings, layout and the hygiene specs (977) | 3 / 3 killed |

No scoped survivor to rerun. The "Killed by" column comes from a separate TAP pass that applies
each mutant to a copy and runs settings, static, purity and globals (the fakes: ui, text and
settings; the strings: locale_keys, locale_wiring and check_docs); SP37 and SC21 fail only in
layout_spec, so their killers come from a layout_spec pass. SC27 (`boxText` unvetted) is killed
by the static vet-order row and, since the secret case below, by SP-type behaviourally too.

| Mutant | File | Bug | After | Killed by |
|---|---|---|---|---|
| SC01 | `UI/SettingsPanel.lua` | the gutter leaves out the bar's 6-unit gap (the bar runs past the canvas) | KILLED (820 / 154 / 0, scoped) | TG8, SP-scroll (+6 more) |
| SC02 | `UI/SettingsPanel.lua` | the column as wide as the canvas: it scrolls sideways under the bar | KILLED (821 / 153 / 0, scoped) | TG8, SP-scroll (+5 more) |
| SC03 | `UI/SettingsPanel.lua` | rows inset 12, not DESIGN's label-x 16 | KILLED (970 / 4 / 0, scoped) | TG8, SP-layout |
| SC04 | `UI/SettingsPanel.lua` | the first toggle at 50, on the rule | KILLED (973 / 1 / 0, scoped) | SP-layout |
| SC05 | `UI/SettingsPanel.lua` | rows 8 apart, not 12 | KILLED (973 / 1 / 0, scoped) | SP-layout |
| SC06 | `UI/SettingsPanel.lua` | sections 12 apart, not 16 | KILLED (973 / 1 / 0, scoped) | SP-layout |
| SC07 | `UI/SettingsPanel.lua` | check rows counted 28 high: they overlap | KILLED (828 / 146 / 0, scoped) | SP-show, SP-layout |
| SC08 | `UI/SettingsPanel.lua` | radio rows counted 20 high | KILLED (973 / 1 / 0, scoped) | SP-layout |
| SC09 | `UI/SettingsPanel.lua` | the boxes 16 high, under their template's 20-unit art | KILLED (973 / 1 / 0, scoped) | SP-words |
| SC10 | `UI/SettingsPanel.lua` | the previews at 300, over the labels | KILLED (971 / 3 / 0, scoped) | SP-show, SP-source, SP-layout |
| SC11 | `UI/SettingsPanel.lua` | the word boxes touch their labels | KILLED (973 / 1 / 0, scoped) | SP-words |
| SC12 | `UI/SettingsPanel.lua` | boxes 120 wide: 12 CJK letters overflow | KILLED (901 / 73 / 0, scoped) | SP-words |
| SC13 | `UI/SettingsPanel.lua` | the previewed icons touch | KILLED (973 / 1 / 0, scoped) | SP-show |
| SC14 | `UI/SettingsPanel.lua` | the previewed words 2 apart | KILLED (973 / 1 / 0, scoped) | SP-source |
| SC15 | `UI/SettingsPanel.lua` | enabled labels in white, not gold (Gold Label) | KILLED (971 / 3 / 0, scoped) | SP-show, SP-source, SP-layout |
| SC16 | `UI/SettingsPanel.lua` | disabled text in Warm Muted, not Disabled Grey | KILLED (969 / 5 / 0, scoped) | SP-show, SP-source, SP-words (+1 more) |
| SC17 | `UI/SettingsPanel.lua` | defaultWord: positive reads Neutral | KILLED (972 / 1 / 1, scoped) | SP-source, SP-words |
| SC18 | `UI/SettingsPanel.lua` | defaultWord: neutral reads Bad | KILLED (972 / 2 / 0, scoped) | SP-source, SP-words |
| SC19 | `UI/SettingsPanel.lua` | statusLabel: positive reads Neutral | KILLED (972 / 1 / 1, scoped) | SP-words, SP-layout |
| SC20 | `UI/SettingsPanel.lua` | statusLabel: neutral reads Negative | KILLED (973 / 1 / 0, scoped) | SP-words |
| SC21 | `UI/SettingsPanel.lua` | tip: the reason does not wrap (wider than 268 in long locales) | KILLED (911 / 63 / 0, scoped) | LY-settings (+59 more) |
| SC22 | `UI/SettingsPanel.lua` | tip: a tooltip on an enabled control too | KILLED (969 / 5 / 0, scoped) | SP-show, SP-source (+1 more) |
| SC23 | `UI/SettingsPanel.lua` | untip: hides a tooltip it does not own | KILLED (973 / 1 / 0, scoped) | SP-show |
| SC24 | `UI/SettingsPanel.lua` | setReason: a shown reason never follows the state | KILLED (973 / 1 / 0, scoped) | SP-source |
| SC25 | `UI/SettingsPanel.lua` | setReason: a reason pops up with the cursor elsewhere | KILLED (973 / 1 / 0, scoped) | SP-source |
| SC26 | `UI/SettingsPanel.lua` | storedWord: a stored non-string goes into the box | KILLED (974 / 0 / 1, scoped) | the empty-ring hook |
| SC27 | `UI/SettingsPanel.lua` | boxText: the box's text is not vetted (DR-010) | KILLED (973 / 1 / 0, scoped) | SP-type, the empty-ring hook |
| SC28 | `UI/SettingsPanel.lua` | save: every text change saves, a refresh's own too | KILLED (968 / 5 / 1, scoped) | ST8, ST9, ST10, CT4 (+2 more) |
| SC29 | `UI/SettingsPanel.lua` | save: the raw text is compared, so a trailing space saves | KILLED (973 / 1 / 0, scoped) | SP-type |
| SC30 | `UI/SettingsPanel.lua` | save: the other two words are dropped | KILLED (973 / 1 / 0, scoped) | SP-words |
| SC31 | `UI/SettingsPanel.lua` | save: the word goes to the positive slot | KILLED (968 / 6 / 0, scoped) | SP-words, SP-type (+2 more) |
| SC32 | `UI/SettingsPanel.lua` | paintBox: a refresh rewrites the focused box | KILLED (971 / 3 / 0, scoped) | SP-type |
| SC33 | `UI/SettingsPanel.lua` | paintBox: a box being disabled keeps the focus | KILLED (973 / 1 / 0, scoped) | SP-keys |
| SC34 | `UI/SettingsPanel.lua` | paintBox: the boxes are always enabled | KILLED (971 / 3 / 0, scoped) | SP-words, SP-keys |
| SC35 | `UI/SettingsPanel.lua` | paintBox: the text in the icon fill hue (Two-Tone Status) | KILLED (973 / 1 / 0, scoped) | SP-words |
| SC36 | `UI/SettingsPanel.lua` | paintBox: a disabled box keeps its lifted hue | KILLED (972 / 2 / 0, scoped) | SP-words |
| SC37 | `UI/SettingsPanel.lua` | paintBox: a disabled placeholder in Placeholder Ink | KILLED (972 / 2 / 0, scoped) | SP-words |
| SC38 | `UI/SettingsPanel.lua` | paintBox: an enabled placeholder in Warm Muted | KILLED (973 / 1 / 0, scoped) | SP-words |
| SC39 | `UI/SettingsPanel.lua` | paintBox: the placeholder shows over a word | KILLED (972 / 2 / 0, scoped) | SP-words |
| SC40 | `UI/SettingsPanel.lua` | paintCheck: a disabled label stays gold | KILLED (971 / 3 / 0, scoped) | SP-show, SP-source |
| SC41 | `UI/SettingsPanel.lua` | paintCheck: an enabled control keeps a reason | KILLED (970 / 4 / 0, scoped) | SP-show, SP-source |
| SC42 | `UI/SettingsPanel.lua` | paintControls: Show notes in the Group Finder shows tooltipNotes | KILLED (972 / 2 / 0, scoped) | SP-toggles |
| SC43 | `UI/SettingsPanel.lua` | paintControls: Show icon never disabled (MARK-002) | KILLED (972 / 2 / 0, scoped) | SP-show |
| SC44 | `UI/SettingsPanel.lua` | paintControls: Show word never disabled (MARK-002) | KILLED (973 / 1 / 0, scoped) | SP-show |
| SC45 | `UI/SettingsPanel.lua` | paintControls: the radios enabled while the word is off | KILLED (973 / 1 / 0, scoped) | SP-source |
| SC46 | `UI/SettingsPanel.lua` | paintControls: My own words checked for the default source | KILLED (972 / 2 / 0, scoped) | SP-source |
| SC47 | `UI/SettingsPanel.lua` | paintControls: a box's reason is always the word-off one | KILLED (973 / 1 / 0, scoped) | SP-words |
| SC48 | `UI/SettingsPanel.lua` | paintControls: the boxes enabled with the default words | KILLED (972 / 2 / 0, scoped) | SP-words, SP-keys |
| SC49 | `UI/SettingsPanel.lua` | relayout: the count line is not counted | KILLED (936 / 38 / 0, scoped) | SP-scroll, SP-layout |
| SC50 | `UI/SettingsPanel.lua` | relayout: the reason line is not counted | KILLED (859 / 115 / 0, scoped) | SP-scroll (+1 more) |
| SC51 | `UI/SettingsPanel.lua` | relayout: the gap above the import block is not counted | KILLED (862 / 112 / 0, scoped) | SP-scroll |
| SC52 | `UI/SettingsPanel.lua` | relayout: the scroll child keeps no height | KILLED (822 / 152 / 0, scoped) | SP-scroll (+2 more) |
| SC53 | `UI/SettingsPanel.lua` | refresh: no relayout (the height never follows) | KILLED (819 / 146 / 9, scoped) | SP-scroll (+5 more) |
| SC54 | `UI/SettingsPanel.lua` | toggles: Group Finder writes chatIcons | KILLED (972 / 2 / 0, scoped) | SP-toggles, SP-locked |
| SC55 | `UI/SettingsPanel.lua` | Show icon writes the word's setting | KILLED (972 / 2 / 0, scoped) | SP-show |
| SC56 | `UI/SettingsPanel.lua` | Show word stores its current state | KILLED (970 / 4 / 0, scoped) | SP-show, SP-source, SP-locked |
| SC57 | `UI/SettingsPanel.lua` | My own words stores default | KILLED (972 / 2 / 0, scoped) | SP-source, SP-locked |
| SC58 | `UI/SettingsPanel.lua` | choose: the section is not repainted until the next frame | KILLED (969 / 5 / 0, scoped) | SP-show, SP-source, SP-keys (+1 more) |
| SC59 | `UI/SettingsPanel.lua` | label: the click target stops at the control (the label does not click) | KILLED (973 / 1 / 0, scoped) | SP-layout |
| SC60 | `UI/SettingsPanel.lua` | label: a label beside a preview runs under it | KILLED (972 / 2 / 0, scoped) | SP-show, SP-layout |
| SC61 | `UI/SettingsPanel.lua` | checkbox: the label measured from the box's right edge, not 2 inside it | KILLED (972 / 2 / 0, scoped) | TG8, SP-layout |
| SC62 | `UI/SettingsPanel.lua` | radio: the label measured without the template's 5-unit gap | KILLED (973 / 1 / 0, scoped) | SP-layout |
| SC63 | `UI/SettingsPanel.lua` | explained: a disabled control gets no hover, so no reason | KILLED (969 / 4 / 1, scoped) | SP-show, SP-source (+1 more) |
| SC64 | `UI/SettingsPanel.lua` | Show icon gives no reason (not explained) | KILLED (972 / 2 / 0, scoped) | SP-show |
| SC65 | `UI/SettingsPanel.lua` | the icon preview at 13, not the row size 16 | KILLED (973 / 1 / 0, scoped) | SP-show |
| SC66 | `UI/SettingsPanel.lua` | the icon preview on the row's bottom edge, not its middle | KILLED (973 / 1 / 0, scoped) | SP-show |
| SC67 | `UI/SettingsPanel.lua` | the previewed words in gold, not their lifted hues | KILLED (973 / 1 / 0, scoped) | SP-source |
| SC68 | `UI/SettingsPanel.lua` | a box keeps 13 letters | KILLED (972 / 2 / 0, scoped) | SP-words |
| SC69 | `UI/SettingsPanel.lua` | a box takes the focus by itself (autoFocus left on) | KILLED (973 / 1 / 0, scoped) | SP-keys |
| SC70 | `UI/SettingsPanel.lua` | the boxes start after the label inset, whatever the labels' width | KILLED (828 / 145 / 1, scoped) | SP-words |
| SC71 | `UI/SettingsPanel.lua` | a box's label on its row's bottom edge, not its middle | KILLED (973 / 0 / 1, scoped) | SP-words |
| SC72 | `UI/SettingsPanel.lua` | the placeholder in a small font, not the box's ChatFontNormal | KILLED (973 / 1 / 0, scoped) | SP-words |
| SC73 | `UI/SettingsPanel.lua` | typing never hides the placeholder | KILLED (973 / 1 / 0, scoped) | SP-words |
| SC74 | `UI/SettingsPanel.lua` | typing saves nothing | KILLED (966 / 8 / 0, scoped) | SP-words, SP-type (+4 more) |
| SC75 | `UI/SettingsPanel.lua` | a disabled box keeps a focus it was given | KILLED (973 / 1 / 0, scoped) | SP-keys |
| SC76 | `UI/SettingsPanel.lua` | losing the focus leaves the typed text (no cleaned word) | KILLED (971 / 3 / 0, scoped) | SP-type |
| SC77 | `UI/SettingsPanel.lua` | the focus-lost handler replaces the template's (the highlight stays) | KILLED (973 / 1 / 0, scoped) | SP-keys |
| SC78 | `UI/SettingsPanel.lua` | Enter keeps the focus | KILLED (972 / 2 / 0, scoped) | SP-type, SP-keys |
| SC79 | `UI/SettingsPanel.lua` | Escape keeps the focus (so it never leaves the box) | KILLED (973 / 1 / 0, scoped) | SP-keys |
| SC80 | `UI/SettingsPanel.lua` | Shift+Tab moves forward too | KILLED (972 / 2 / 0, scoped) | SP-keys, purity SettingsPanel reads exactly CreateFrame, Settings, C_Timer, Gam |
| SC81 | `UI/SettingsPanel.lua` | Tab from Negative stops there (no wrap) and the order is off by one | KILLED (973 / 1 / 0, scoped) | SP-keys |
| SC82 | `UI/SettingsPanel.lua` | Shift+Tab moves forward (the previous box is the next one) | KILLED (973 / 1 / 0, scoped) | SP-keys |
| SC83 | `UI/SettingsPanel.lua` | a box gives no reason on hover | KILLED (972 / 2 / 0, scoped) | SP-words |
| SC84 | `UI/SettingsPanel.lua` | the import block as wide as the column (it runs under the bar) | KILLED (863 / 111 / 0, scoped) | SP-layout |
| SC85 | `UI/SettingsPanel.lua` | the reason line has no width (a long reason never wraps) | KILLED (967 / 7 / 0, scoped) | IM1, SP-scroll, SP-layout |
| SC86 | `UI/SettingsPanel.lua` | the bar always shows (not hidden while nothing scrolls) | KILLED (972 / 2 / 0, scoped) | SP-scroll |
| SC87 | `UI/SettingsPanel.lua` | the scroll frame over the whole canvas: the bar outside it | KILLED (973 / 1 / 0, scoped) | SP-scroll |
| SC88 | `UI/SettingsPanel.lua` | the scroll child's width unset | KILLED (823 / 151 / 0, scoped) | SP-scroll (+1 more) |
| SC89 | `UI/SettingsPanel.lua` | the rule anchored at the top centre only (its own size, under the bar) | KILLED (973 / 1 / 0, scoped) | SP-layout |
| SC90 | `UI/SettingsPanel.lua` | the state runs to the column's edge, into the gutter's margin | KILLED (973 / 1 / 0, scoped) | SP-layout |
| SC91 | `UI/SettingsPanel.lua` | the status line right under the boxes (no section gap) | KILLED (973 / 1 / 0, scoped) | SP-layout |
| SC92 | `UI/SettingsPanel.lua` | the radios one inset, level with the check boxes | KILLED (973 / 1 / 0, scoped) | SP-layout |
| SC93 | `spec/helpers/ui.lua` | fake ScrollFrameTemplate: the bar inside the frame's right edge | KILLED (1459 / 2 / 0, scoped) | HS1, SP-scroll |
| SC94 | `spec/helpers/ui.lua` | fake scroll bar: hideIfUnscrollable ignored | KILLED (1458 / 3 / 0, scoped) | HS3, SP-scroll |
| SC95 | `spec/helpers/ui.lua` | fake scroll bar: a visible extent of 1 counts as scrollable | KILLED (1458 / 3 / 0, scoped) | HS3, SP-scroll |
| SC96 | `spec/helpers/ui.lua` | fake rect: the scroll child does not move with the scroll | KILLED (1459 / 2 / 0, scoped) | HS4, SP-scroll |
| SC97 | `spec/helpers/ui.lua` | fake ScrollFrame: a range below 0 when the child fits | KILLED (1460 / 1 / 0, scoped) | HS2 |
| SC98 | `spec/helpers/ui.lua` | fake ScrollFrame: OnScrollRangeChanged without a change | KILLED (1460 / 1 / 0, scoped) | HS2 |
| SC99 | `spec/helpers/ui.lua` | fake ScrollFrameTemplate: a wheel notch is 60 units | KILLED (1459 / 2 / 0, scoped) | HS4, SP-scroll |
| SC100 | `spec/helpers/ui.lua` | fake ScrollFrameTemplate: the wheel scrolls the wrong way | KILLED (1459 / 2 / 0, scoped) | HS4, SP-scroll |
| SC101 | `spec/helpers/ui.lua` | fake UIRadioButtonTemplate: the label 2 inside the button (the check box's offset) | KILLED (1460 / 1 / 0, scoped) | HS7 |
| SC102 | `spec/helpers/ui.lua` | fake UIRadioButtonTemplate: a .Text alias it does not have | KILLED (1460 / 1 / 0, scoped) | HS7 |
| SC103 | `spec/helpers/ui.lua` | fake InputBoxTemplate: the highlight stays after the focus goes | KILLED (1459 / 2 / 0, scoped) | HS9, SP-keys |
| SC104 | `spec/helpers/ui.lua` | fake InputBoxTemplate: Tab ignores Shift | KILLED (1460 / 1 / 0, scoped) | HS10 |
| SC105 | `spec/helpers/ui.lua` | fake InputBoxTemplate: the border starts at the box's left edge | KILLED (1460 / 1 / 0, scoped) | HS8 |
| SC106 | `spec/helpers/ui.lua` | fake click: a disabled or hidden edit box takes the focus | KILLED (1460 / 1 / 0, scoped) | HS11 |
| SC107 | `spec/helpers/ui.lua` | fake Escape: the Settings panel never closes | KILLED (1459 / 2 / 0, scoped) | HS12, SP-keys |
| SC108 | `spec/helpers/ui.lua` | fake EditBox: autoFocus off by default | KILLED (1460 / 1 / 0, scoped) | HS8 |
| SC109 | `spec/helpers/ui.lua` | fake HighlightText: nothing selected by default | KILLED (1459 / 2 / 0, scoped) | HS9, SP-keys |
| SC110 | `spec/helpers/text.lua` | text model: ChatFontNormal 14 in koKR too | KILLED (1460 / 1 / 0, scoped) | TX1 |
| SC111 | `spec/helpers/ui.lua` | fake SetHitRectInsets: not kept | KILLED (1459 / 2 / 0, scoped) | HS13, SP-layout |
| SC112 | `Locales/deDE.lua` | deDE: Show word left in English | KILLED (464 / 1 / 0, scoped) | Locale files of the addon have exactly the source keys, matching place |
| SC113 | `Locales/zhCN.lua` | zhCN: no How ratings look | KILLED (461 / 4 / 0, scoped) | Locale files of the addon have exactly the source keys, matching place, WT2, CL2, CL3 |
| SC114 | `Locales/frFR.lua` | frFR: an exclamation mark in a reason | KILLED (464 / 1 / 0, scoped) | Locale files of the addon have exactly the source keys, matching place |
| SC115 | `Locales/ruRU.lua` | ruRU: the 0.1 chat toggle key kept | KILLED (464 / 1 / 0, scoped) | Locale files of the addon have exactly the source keys, matching place |
| SC116 | `DESIGN.md` | DESIGN: a fixed string the code does not have | KILLED (464 / 1 / 0, scoped) | FS1 |
| SC117 | `README.md` | README: the Group Finder toggle off by default | KILLED (464 / 1 / 0, scoped) | DO13 |
| SC118 | `README.md` | README: Show icon not named | KILLED (463 / 2 / 0, scoped) | DO4, DO13 |
| SC119 | `UI/SettingsPanel.lua` | tip: the reason tooltip anchored left of the control | KILLED (976 / 1 / 0, scoped) | SP-show |
| SC120 | `UI/SettingsPanel.lua` | a word box's OnLeave leaves its reason tooltip up | KILLED (976 / 1 / 0, scoped) | SP-words |
| SC121 | `UI/SettingsPanel.lua` | save: an unreadable box text is saved anyway, wiping the stored word | KILLED (976 / 1 / 0, scoped) | SP-type |
| SC122 | `spec/helpers/ui.lua` | fake scroll bar: SetScrollPercentage not clamped to 0..1 | KILLED (1460 / 1 / 0, scoped) | HS6 |

### Re-anchored entries

The code these quoted was rebuilt into the column (`row()`, `label()`, `relayout()`, the
scroll child as parent), the esMX override moved from the old chat key to "Show icon", and the
README and checklist ST-02 name the new label. Each keeps its intent on the new text. DK89's
new text is "Show chat ratings": the planner's first try ("Show ratings") is a substring of a
key, so DO11 let it pass.

| Mutant | File | Bug | After | Killed by |
|---|---|---|---|---|
| SP23 | `UI/SettingsPanel.lua` | refresh: the import block is never refreshed | KILLED (962 / 10 / 2, scoped) | IM3, IM4, IM5, IM6 (+8 more) |
| SP35 | `UI/SettingsPanel.lua` | check box and radio labels keep the templates' small font (Gold Label) | KILLED (971 / 3 / 0, scoped) | TG8, SP-layout |
| SP42 | `UI/SettingsPanel.lua` | the title in a body font | KILLED (973 / 1 / 0, scoped) | RG3 |
| SP84 | `UI/SettingsPanel.lua` | the status state in the gold label font (Gold Label White Body) | KILLED (973 / 1 / 0, scoped) | ST1 |
| SP93 | `UI/SettingsPanel.lua` | layout: the rule 5 down, not 50 (through the title) | KILLED (973 / 1 / 0, scoped) | SP-layout |
| SP96 | `UI/SettingsPanel.lua` | layout: the state touches the Status label (gap 0, not 10) | KILLED (973 / 1 / 0, scoped) | SP-layout |
| SP98 | `UI/SettingsPanel.lua` | layout: the description has no width (it runs out of the block on one line) | KILLED (927 / 47 / 0, scoped) | SP-layout |
| SP103 | `UI/SettingsPanel.lua` | layout: the count in the gold label font | KILLED (973 / 1 / 0, scoped) | SP-layout |
| SP109 | `UI/SettingsPanel.lua` | parenting: the check boxes created with no parent (orphans on the player's screen) | KILLED (961 / 13 / 0, scoped) | RG7 |
| SP110 | `UI/SettingsPanel.lua` | parenting: the import block created with no parent | KILLED (969 / 5 / 0, scoped) | RG7, SP-scroll (+1 more) |
| SP113 | `UI/SettingsPanel.lua` | parenting: the rule created on a throwaway frame | KILLED (972 / 2 / 0, scoped) | RG7, SP-layout |
| SP119 | `UI/SettingsPanel.lua` | refresh: the tooltip notes box stays stale while the chat lock is on | KILLED (972 / 2 / 0, scoped) | SET-003 |
| LY17 | `UI/SettingsPanel.lua` | settings: a check box or radio label is not bounded | KILLED (970 / 4 / 0, scoped) | TG8, SP-layout |
| LY18 | `UI/SettingsPanel.lua` | settings: a check box or radio label takes any number of lines | KILLED (971 / 3 / 0, scoped) | TG8, SP-layout |
| LY19 | `UI/SettingsPanel.lua` | settings: the state has no width (it never wraps) | KILLED (973 / 1 / 0, scoped) | SP-layout |
| LY77 | `UI/SettingsPanel.lua` | check box label: no SetJustifyH (centred, reviewer A52) | KILLED (961 / 13 / 0, scoped) | TG8 |
| LY78 | `UI/SettingsPanel.lua` | check box label: right-justified | KILLED (961 / 13 / 0, scoped) | TG8 |
| LY96 | `UI/SettingsPanel.lua` | settings: the state text starts 300 left of its label (a leftward overflow only inside() sees) | KILLED (827 / 147 / 0, scoped) | SP-layout |
| TR48 | `Locales/esMX.lua` | esMX: the ícono override of Show icon dropped | KILLED (464 / 1 / 0, scoped) | WT3b |
| DK76 | `README.md` | README: ratings in chat are off by default | KILLED (464 / 1 / 0, scoped) | DO13 |
| DK89 | `docs/testing/in-game-checklist.md` | checklist ST-02: a checkbox label the page does not show | KILLED (464 / 1 / 0, scoped) | DO11 |

### Retired entries (deleted from the catalog)

The two-column geometry is gone:
- SP43, SP88, SP89, SP99, SP100, SP101, SP102 (the toggle and Status anchors): they are `row()`
  with TOP, LABEL_X, ROW_GAP and SECTION_GAP now (SC03-SC07, SC91).
- SP85, SP86, SP87, SP94, SP97, LY22 (the right-hand import block's points and its fixed
  height): they are `relayout()` and the block's width now (SC49-SC51, SC84, SP98).

### Fresh probes (the executor's, a scratch catalog)

Fourteen probes beyond the catalog (PR01-PR14), run through the TAP pass on settings, layout,
ui (harness) and static:
- Killed at once (7): a check box's or radio's OnLeave left empty; `storedWord` without its
  table check (the empty-ring hook: indexing a non-table store); a toggle always shown checked;
  the import block without its section gap; check boxes and radios never disabled; the fake's
  `SetVerticalScroll` without its same-offset guard (a scroll loop); a hidden frame taking the
  wheel (HS5).
- Survived, then pinned and promoted (4):
  - PR01 → SC119, the reason tooltip anchored left: SP-show now asserts ANCHOR_RIGHT, white,
    wrapping.
  - PR02 → SC120, a word box's OnLeave left empty: SP-words "leaving a disabled box hides its
    reason".
  - PR04 → SC121, `save` without its nil guard: a box text it cannot read (a secret) would
    wipe the stored word. SP-type "a box text it cannot read is vetted first and saves
    nothing" (this case also kills SC27).
  - PR13 → SC122, the fake bar's `SetScrollPercentage` unclamped: HS6 now sets 2 and expects
    1 (ScrollController.lua:178 saturates).
- Survived, equivalent on the whole suite (4463 green; 3), below.

### Equivalent mutants (not in the catalog)

- **PR09, the placeholder's `boxText(box) == ""` read raw (`box:GetText() == ""`):** a secret
  compared with "" is plainly false in Lua 5.1 (no `__eq` across types), as `boxText`'s nil
  is; on the client the comparison would raise, so the code keeps the vetted read.
  `spec/helpers/secret.lua` documents this limit.
- **PR10, the placeholder without `SetWordWrap(false)`:** it holds one default word, narrower
  than its 180-wide box in every profile (LY-settings checks the box text's width).
- **PR14, the template's pan extent not clamped before `SetPanExtentPercentage`:** the setter
  saturates itself (ScrollController.lua:148-150), so the stored value is the same.
- From the planner (§8.5 of the plan, not rerun): our Escape handler equals the template's
  `EditBox_ClearFocus` (only the static count of 21 sees it; kept because the task lists it);
  `relayout` without `max` (the state has the label's font, so never fewer lines); the
  last-checked rule written as `not (icon and not word)` (the same truth table); `show` setting
  the text even when equal (only the cost changes: the save check returns at once).

### Limits

- **Not modelled by the fakes** (in-game checklist, TASK-029): the bar's thumb, track and
  steppers; scroll interpolation; the client's offset clamp when the range shrinks; an edit
  box focusing itself on show (the fake keeps the `autoFocus` flag only); a disabled EditBox's
  motion scripts (the fake lets OnEnter through; the client runs it C side); the place of
  Settings' Escape handler among the others (after the popups here).
- **The column is a fixed 651 wide:** the Options canvas is 665 × 601 on both clients; a width
  read at the first OnShow is not laid out yet.

### Validation iteration 1: the code-quality and test-quality survivors (SC123-SC129)

The reviews ran fresh probes against settings, layout and static and found seven that survived.
Each is pinned by a spec now and promoted to the catalog; one run, scoped to settings, layout,
static, sanity, globals and purity (992 tests, baseline green):

| Mutant | File | Bug | After | Killed by |
|---|---|---|---|---|
| SC123 | `UI/SettingsPanel.lua` | `show`: the stored-word comparison reads the box's text raw (`box:GetText()`, not `boxText`) | KILLED (990 / 2 / 0, scoped) | SP-type "unreadable box text is vetted on every path", static "reads a box's text only inside boxText" |
| SC124 | `UI/SettingsPanel.lua` | `paintBox`: the placeholder reads the box's text raw (the old probe PR09, equivalent until the vetting was asserted) | KILLED (990 / 2 / 0, scoped) | SP-type "unreadable box text is vetted on every path", static "reads a box's text only inside boxText" |
| SC125 | `UI/SettingsPanel.lua` | `boxText`: a text that is not a string is handed on (a number would wipe the stored word) | KILLED (989 / 3 / 0, scoped) | SP-type "a box text that is a number / a boolean / a table saves nothing" |
| SC126 | `UI/SettingsPanel.lua` | the word boxes also need Show icon: disabled, no reason, in word-only mode | KILLED (990 / 2 / 0, scoped) | SP-show matrix "word only, My own words chosen", "word only ... take focus and typing" |
| SC127 | `UI/SettingsPanel.lua` | My own words also needs Show icon: its radio is disabled in word-only mode | KILLED (990 / 2 / 0, scoped) | SP-show matrix "word only", both source cells |
| SC128 | `UI/SettingsPanel.lua` | `relayout`: the import block's height over-counts 60 in every non-English locale (English untouched) | KILLED (884 / 108 / 0, scoped) | LY-settings (`columnFits`, every profile) |
| SC129 | `UI/SettingsPanel.lua` | `save`: an emptied box is not saved, so the old word stays stored | KILLED (991 / 1 / 0, scoped) | SP-words "emptying a box (nothing)" |

What changed in the specs:
- **SP-show matrix:** the three allowed (icon, word) pairs times default and own words, six
  cells, each with the checked state, enabled state and reason of Show icon, Show word, both
  radios and the three boxes; plus word-only with own words, where the boxes take the focus and
  save typed words.
- **SP-words:** emptying a box, and typing spaces only, stores "" and brings back the
  placeholder after the focus is lost.
- **SP-type:** an unreadable text is vetted on a refresh (unfocused and focused) and on focus
  loss; a text that is a number, nothing, a boolean or a table saves nothing. static_spec: the
  panel calls `GetText()` once, inside `boxText`.
- **Column height:** `columnFits` (LY-settings) now asserts the scroll child is exactly as tall
  as its lowest region in every profile (the long +40% pseudo-locale, the CJK one and every
  translation), also locked and with the widest own words. The import block's own Frame is left
  out of "lowest" there and in SP-scroll's `lowest()`: `relayout` sets its height, so counting
  it checked the column against itself, and an over-count of the block (an unconditional 64 for
  4 as well as SC128) survived both. The unconditional probe is killed now (879 / 113 / 0).

The in-game-only items the fakes defer are in the checklist now (ST-09 disabled tooltips,
ST-10 Escape, ST-11 the canvas size, ST-12 the bar and the wheel, ST-13 Tab and labels); the
`spec/helpers/ui.lua` comments name them.

## Mutants added by TASK-028

TASK-028 adds Retail's Premade Groups: `Integrations/GroupFinder/Retail.lua` (three allowlisted
`hooksecurefunc` post-hooks on `LFGListSearchEntry_Update`, `LFGListUtil_SetSearchEntryTooltip`
and `LFGListApplicationViewer_UpdateApplicantMember`, one `HookScript("OnEnter")` per applicant
member frame, four `Guard.Safe` entry points, each paused first) on TASK-027's core and
TASK-025's `MarkerSlot` and `NoteTooltip.AddNoteBlock`. The specs run on a faithful fake of
Retail's LFGList and `C_LFGList` (`spec/helpers/lfg_retail.lua`, pinned by
`spec/harness/lfg_retail_spec.lua` RK1-RK11) and the client's `GetMouseFoci`
(`spec/helpers/ui.lua`). It also folds in the minor todo `NoteTooltip.lua:76`: in word-only mode
the note block keeps no columns for an icon it does not draw (RP91; MR93 re-anchored).

Main differed from the plan's base (TASK-027's prototype): `GroupFinder.Noted` and `FitName` ask
`Paused()` themselves, and TASK-026's settings column is merged. Neither changes Retail: every
entry point asks first, so the RT-lock proof holds as written, and the prototype's code and
specs applied unchanged on main (4844 to 4985 tests). The executor then added RR-anchor, the
shown-state vetting and five probe-driven specs (4994 tests).

Runs: `MUTATE_SPECS="spec/addon/groupfinder_retail_spec.lua spec/harness/lfg_retail_spec.lua
spec/addon/layout_spec.lua spec/static_spec.lua"` (1161 to 1169 scoped tests), at most two runs
at a time. RP01-RP46 first ran on the code before the shown-state change (46 / 46 killed), then
again on the final code; every row below is the final code's run. RP91 and the `NoteTooltip.lua`
family ran scoped to tooltip, note_tooltip, chat_hover, layout and groupfinder_retail (1099
tests).

The "Killed by" column comes from a separate TAP pass that applies each mutant to a copy and
runs groupfinder_retail, harness lfg_retail, static and purity (the test's tag, or its name for a
static test); RP08 and RP31 fail none of those and were found with layout_spec (RL-widest).

| Mutant | File | Bug | After | Killed by |
|---|---|---|---|---|
| RP01 | `Integrations/GroupFinder/Retail.lua` | vetted: the type is asked before Guard.CanRead | KILLED (1165 / 4 / 0, scoped) | RR-secret, RA-secret (+2 more) |
| RP02 | `Integrations/GroupFinder/Retail.lua` | vetted: a secret of the right kind passes (LFG-005) | KILLED (1157 / 12 / 3, scoped) | RR-secret (+12 more) |
| RP03 | `Integrations/GroupFinder/Retail.lua` | yes: a boolean is compared unvetted | KILLED (1168 / 1 / 0, scoped) | yes vets v with Guard.CanRead before any other use |
| RP04 | `Integrations/GroupFinder/Retail.lua` | hideAll: the title slots stay (LFG-003) | KILLED (1162 / 7 / 0, scoped) | RR-pool, RR-setting (+5 more) |
| RP05 | `Integrations/GroupFinder/Retail.lua` | hideAll: the applicant slots stay (LFG-003) | KILLED (1164 / 5 / 0, scoped) | RT-lock (+4 more) |
| RP06 | `Integrations/GroupFinder/Retail.lua` | hide: a shown slot is never hidden (LFG-008) | KILLED (1149 / 20 / 0, scoped) | RR-member, RR-secret (+18 more) |
| RP07 | `Integrations/GroupFinder/Retail.lua` | slotFor: a new slot on every update | KILLED (1164 / 5 / 0, scoped) | RR-member, RR-pool (+3 more) |
| RP08 | `Integrations/GroupFinder/Retail.lua` | fill: the icon is not taken from the word's budget | KILLED (1148 / 21 / 0, scoped) | RL-widest (+20 more) |
| RP09 | `Integrations/GroupFinder/Retail.lua` | fill: the slot gets the whole room, not 40% (LFG-010) | KILLED (1120 / 49 / 0, scoped) | RA-setting |
| RP10 | `Integrations/GroupFinder/Retail.lua` | slot icons at 16, not Icons.SIZES.tooltip (13) | KILLED (1163 / 6 / 0, scoped) | RR-title (+5 more) |
| RP11 | `Integrations/GroupFinder/Retail.lua` | titleGeometry: an application's room is 176 | KILLED (1144 / 25 / 0, scoped) | RR-title |
| RP12 | `Integrations/GroupFinder/Retail.lua` | titleGeometry: the voice icon is ignored | KILLED (1144 / 25 / 0, scoped) | RR-title |
| RP13 | `Integrations/GroupFinder/Retail.lua` | titleGeometry: voice takes nothing from the room | KILLED (1144 / 25 / 0, scoped) | RR-title |
| RP14 | `Integrations/GroupFinder/Retail.lua` | titleGeometry: the slot under the voice icon's line | KILLED (1168 / 1 / 0, scoped) | RR-title |
| RP15 | `Integrations/GroupFinder/Retail.lua` | titleGeometry: the slot under the voice icon (it follows the title) | KILLED (1144 / 25 / 0, scoped) | RR-title |
| RP16 | `Integrations/GroupFinder/Retail.lua` | drawRow: the row is not vetted | KILLED (1168 / 1 / 1, scoped) | RR-secret, the Guard ring (after_each) |
| RP17 | `Integrations/GroupFinder/Retail.lua` | drawRow: the leader is skipped (LFG-022) | KILLED (1123 / 41 / 5, scoped) | RR-title (+21 more) |
| RP18 | `Integrations/GroupFinder/Retail.lua` | drawRow: the slot is not anchored | KILLED (1141 / 2 / 26, scoped) | RR-title (+3 more) |
| RP19 | `Integrations/GroupFinder/Retail.lua` | drawRow: the slot touches the title | KILLED (1166 / 3 / 0, scoped) | RR-title (+2 more) |
| RP20 | `Integrations/GroupFinder/Retail.lua` | drawRow: FitName counts no gap (title + slot past the cap) | KILLED (1141 / 28 / 0, scoped) | RR-title (+3 more) |
| RP21 | `Integrations/GroupFinder/Retail.lua` | drawRow: an unreadable title width keeps the slot | KILLED (1168 / 1 / 0, scoped) | RR-secret |
| RP22 | `Integrations/GroupFinder/Retail.lua` | TITLE_ROOM 186: the slot past Blizzard's cap | KILLED (1142 / 27 / 0, scoped) | RR-title, RR-setting (+1 more) |
| RP23 | `Integrations/GroupFinder/Retail.lua` | addList: the tooltip is not vetted | KILLED (1168 / 1 / 1, scoped) | RR-secret, the Guard ring (after_each) |
| RP24 | `Integrations/GroupFinder/Retail.lua` | addList: a listing with nobody noted gets the list's header | KILLED (1168 / 1 / 0, scoped) | RT-lines |
| RP25 | `Integrations/GroupFinder/Retail.lua` | addList: no gap before our lines (LFG-023) | KILLED (1168 / 1 / 0, scoped) | RT-lines |
| RP26 | `Integrations/GroupFinder/Retail.lua` | addList: no Show after our lines (LFG-023) | KILLED (1168 / 1 / 0, scoped) | RT-lines |
| RP27 | `Integrations/GroupFinder/Retail.lua` | noteFor: the applicant ID and member index are not vetted | KILLED (1166 / 3 / 2, scoped) | RA-secret, the Guard ring (after_each) (+2 more) |
| RP28 | `Integrations/GroupFinder/Retail.lua` | noteFor: a first name alone keys a note (LFG-006) | KILLED (1168 / 1 / 0, scoped) | RR-realm |
| RP29 | `Integrations/GroupFinder/Retail.lua` | applicantGeometry: the friend icon is ignored | KILLED (1143 / 26 / 0, scoped) | RA-slot, RA-secret |
| RP30 | `Integrations/GroupFinder/Retail.lua` | applicantGeometry: the leaver icon wins over the friend icon | KILLED (1144 / 25 / 0, scoped) | RA-slot |
| RP31 | `Integrations/GroupFinder/Retail.lua` | applicantGeometry: the icons' widths are not taken from the room | KILLED (1148 / 21 / 0, scoped) | RL-widest (+20 more) |
| RP32 | `Integrations/GroupFinder/Retail.lua` | applicantGeometry: an unreadable icon width counts as 0 | KILLED (1168 / 1 / 0, scoped) | RA-secret |
| RP33 | `Integrations/GroupFinder/Retail.lua` | applicantGeometry: the room runs to the role icons at 104 | KILLED (1157 / 12 / 0, scoped) | RA-setting |
| RP34 | `Integrations/GroupFinder/Retail.lua` | applicantGeometry: the name starts at x 0 | KILLED (1156 / 13 / 0, scoped) | RA-slot, RA-setting |
| RP35 | `Integrations/GroupFinder/Retail.lua` | drawApplicant: the name is not shifted (LFG-024) | KILLED (1142 / 27 / 0, scoped) | RA-slot, RA-setting (+1 more) |
| RP36 | `Integrations/GroupFinder/Retail.lua` | drawApplicant: the shift is added to the current offset (twice moves twice) | KILLED (1168 / 1 / 0, scoped) | RA-slot |
| RP37 | `Integrations/GroupFinder/Retail.lua` | drawApplicant: the slot is not anchored | KILLED (1143 / 2 / 24, scoped) | RA-slot (+1 more) |
| RP38 | `Integrations/GroupFinder/Retail.lua` | NAME_GAP 0: slot and name touch | KILLED (1161 / 8 / 0, scoped) | RR-title (+7 more) |
| RP39 | `Integrations/GroupFinder/Retail.lua` | drawApplicant: OnEnter hooked on every update | KILLED (1167 / 2 / 0, scoped) | RA-tip (+1 more) |
| RP40 | `Integrations/GroupFinder/Retail.lua` | drawApplicant: OnEnter never hooked (LFG-025) | KILLED (1158 / 4 / 7, scoped) | RR-secret, RT-lock (+9 more) |
| RP41 | `Integrations/GroupFinder/Retail.lua` | drawApplicant: the hooked frame is not recorded | KILLED (1167 / 2 / 0, scoped) | RA-tip (+1 more) |
| RP42 | `Integrations/GroupFinder/Retail.lua` | drawApplicant: the member frame is not vetted | KILLED (1168 / 1 / 1, scoped) | RR-secret, the Guard ring (after_each) |
| RP43 | `Integrations/GroupFinder/Retail.lua` | drawApplicant: a refresh under the cursor drops the block | KILLED (1166 / 3 / 0, scoped) | RT-lock, RA-secret (+1 more) |
| RP44 | `Integrations/GroupFinder/Retail.lua` | drawApplicant: every update adds a block (a role icon's tooltip gets two) | KILLED (1166 / 3 / 0, scoped) | RT-lock, RA-secret (+1 more) |
| RP45 | `Integrations/GroupFinder/Retail.lua` | focused: a focus is compared unvetted | KILLED (1168 / 1 / 0, scoped) | focused vets f with Guard.CanRead before any other use |
| RP46 | `Integrations/GroupFinder/Retail.lua` | focused: any frame under the cursor counts | KILLED (1168 / 1 / 0, scoped) | RA-tip |
| RP47 | `Integrations/GroupFinder/Retail.lua` | addNote: the owner and shown state are not checked | KILLED (1167 / 2 / 0, scoped) | RA-tip (+1 more) |
| RP48 | `Integrations/GroupFinder/Retail.lua` | addNote: a hidden tooltip still gets the block | KILLED (1168 / 1 / 0, scoped) | RA-tip |
| RP49 | `Integrations/GroupFinder/Retail.lua` | addNote: no Show after the block | KILLED (1168 / 1 / 0, scoped) | RA-tip |
| RP50 | `Integrations/GroupFinder/Retail.lua` | the note block's comment cut to 3 lines | KILLED (1168 / 1 / 0, scoped) | RA-tip |
| RP51 | `Integrations/GroupFinder/Retail.lua` | enterHook: the member frame is not vetted | KILLED (1168 / 1 / 1, scoped) | RR-secret, the Guard ring (after_each) |
| RP52 | `Integrations/GroupFinder/Retail.lua` | enterHook: applicant ID and member index swapped | KILLED (1165 / 4 / 0, scoped) | RA-secret, RA-tip (+2 more) |
| RP53 | `Integrations/GroupFinder/Retail.lua` | rowHook: the lock check moved below the first read (SAFE-009) | KILLED (1167 / 2 / 0, scoped) | RT-lock, rowHook starts with the lock check (SAFE-009) |
| RP54 | `Integrations/GroupFinder/Retail.lua` | tipHook: the lock check moved below the first read (SAFE-009) | KILLED (1167 / 2 / 0, scoped) | RT-lock, tipHook starts with the lock check (SAFE-009) |
| RP55 | `Integrations/GroupFinder/Retail.lua` | applicantHook: the lock check moved below the first read (SAFE-009) | KILLED (1167 / 2 / 0, scoped) | RT-lock, applicantHook starts with the lock check (SAFE-009) |
| RP56 | `Integrations/GroupFinder/Retail.lua` | enterHook: the lock check moved below the first read (SAFE-009) | KILLED (1167 / 2 / 0, scoped) | RT-lock, enterHook starts with the lock check (SAFE-009) |
| RP57 | `Integrations/GroupFinder/Retail.lua` | rowHook: paused, it returns with our slots shown (LFG-003) | KILLED (1165 / 4 / 0, scoped) | RR-pool, RR-setting (+2 more) |
| RP58 | `Integrations/GroupFinder/Retail.lua` | tipHook: paused, it returns with our slots shown | KILLED (1166 / 3 / 0, scoped) | RT-lock, tipHook starts with the lock check (SAFE-009) (+1 more) |
| RP59 | `Integrations/GroupFinder/Retail.lua` | applicantHook: paused, it returns with our slots shown | KILLED (1166 / 3 / 0, scoped) | RT-lock, RA-setting (+1 more) |
| RP60 | `Integrations/GroupFinder/Retail.lua` | enterHook: paused, it returns with our slots shown | KILLED (1167 / 2 / 0, scoped) | RT-lock, enterHook starts with the lock check (SAFE-009) |
| RP61 | `Integrations/GroupFinder/Retail.lua` | activate: hooks without the row update | KILLED (1168 / 1 / 0, scoped) | RL-missing, the Retail Group Finder reads exactly its hook targets, hooksecurefunc |
| RP62 | `Integrations/GroupFinder/Retail.lua` | activate: hooks without the tooltip function | KILLED (1168 / 1 / 1, scoped) | RL-missing, the Guard ring (after_each) (+1 more) |
| RP63 | `Integrations/GroupFinder/Retail.lua` | activate: hooks without the applicant update | KILLED (1168 / 1 / 1, scoped) | RL-missing, the Guard ring (after_each) (+1 more) |
| RP64 | `Integrations/GroupFinder/Retail.lua` | activate: the tooltip function gets the row hook | KILLED (1143 / 2 / 24, scoped) | RT-lines, RL-boot |
| RP65 | `Integrations/GroupFinder/Retail.lua` | activate: the applicant update gets the row hook | KILLED (1121 / 42 / 6, scoped) | RR-secret, RR-realm (+22 more) |
| RP66 | `Integrations/GroupFinder/Retail.lua` | activate: reports itself off | KILLED (1168 / 1 / 0, scoped) | RL-load |
| RP67 | `Integrations/GroupFinder/Retail.lua` | watches VanillaStyle (Forever's) instead | KILLED (856 / 275 / 38, scoped) | RR-title (+48 more) |
| RP68 | `Integrations/GroupFinder/Retail.lua` | activates at file load, not through Init (LFG-002) | KILLED (1168 / 1 / 0, scoped) | RL-load |
| RP69 | `PlayerCodex_Mainline.toc` | Retail.lua is not in the TOC | KILLED (1048 / 83 / 38, scoped) | RR-title (+48 more) |
| RP70 | `spec/helpers/lfg_retail.lua` | fake: an application's cap is 176 | KILLED (1168 / 1 / 0, scoped) | RK3 |
| RP71 | `spec/helpers/lfg_retail.lua` | fake: voice takes nothing from the cap | KILLED (1168 / 1 / 0, scoped) | RK3 |
| RP72 | `spec/helpers/lfg_retail.lua` | fake: the title's width is not reset | KILLED (1164 / 5 / 0, scoped) | RR-secret, RR-pool (+3 more) |
| RP73 | `spec/helpers/lfg_retail.lua` | fake: the update re-anchors the title | KILLED (1168 / 1 / 0, scoped) | RK3 |
| RP74 | `spec/helpers/lfg_retail.lua` | fake: DataDisplay stays shown for an application | KILLED (1143 / 26 / 0, scoped) | RR-title, RK3 |
| RP75 | `spec/helpers/lfg_retail.lua` | fake: an update under the cursor does not end in OnEnter | KILLED (1168 / 1 / 0, scoped) | RK5 |
| RP76 | `spec/helpers/lfg_retail.lua` | fake: OnEnter calls the tooltip function it saw at load | KILLED (1141 / 4 / 24, scoped) | RT-lines, RT-lock (+2 more) |
| RP77 | `spec/helpers/lfg_retail.lua` | fake: the search tooltip is not shown at its end | KILLED (1166 / 3 / 0, scoped) | RT-lines, RK6 (+1 more) |
| RP78 | `spec/helpers/lfg_retail.lua` | fake: a leaver's name stays at x 7 | KILLED (1167 / 2 / 0, scoped) | RA-secret, RK8 |
| RP79 | `spec/helpers/lfg_retail.lua` | fake: a friend icon alone stays after the hidden leaver icon | KILLED (1168 / 1 / 0, scoped) | RK8 |
| RP80 | `spec/helpers/lfg_retail.lua` | fake: a member update under the cursor does not end in OnEnter | KILLED (1166 / 3 / 0, scoped) | RA-secret, RA-tip (+1 more) |
| RP81 | `spec/helpers/lfg_retail.lua` | fake: the applicant's realm is shown | KILLED (1168 / 1 / 0, scoped) | RK8 |
| RP82 | `spec/helpers/lfg_retail.lua` | fake: later members are not indented | KILLED (1168 / 1 / 0, scoped) | RK8 |
| RP83 | `spec/helpers/lfg_retail.lua` | fake: the member's OnEnter fills without a listing | KILLED (1166 / 3 / 0, scoped) | RA-tip, RK9 (+1 more) |
| RP84 | `spec/helpers/lfg_retail.lua` | fake: a secret argument is accepted | KILLED (1168 / 1 / 0, scoped) | RK10 |
| RP85 | `spec/helpers/lfg_retail.lua` | fake: Blizzard's own reads are counted as the addon's | KILLED (1161 / 5 / 3, scoped) | RR-secret (+7 more) |
| RP86 | `spec/helpers/lfg_retail.lua` | fake: the role icons at 100 | KILLED (1167 / 2 / 0, scoped) | RA-slot, RK7 |
| RP87 | `spec/helpers/lfg_retail.lua` | fake: the applicant name has no right anchor | KILLED (1161 / 8 / 0, scoped) | RA-slot, RK7 |
| RP88 | `spec/helpers/lfg_retail.lua` | fake: loading fires no ADDON_LOADED | KILLED (1048 / 83 / 38, scoped) | RR-title (+48 more) |
| RP89 | `spec/helpers/lfg_retail.lua` | fake: a width-0 title reports width 0 | KILLED (1164 / 5 / 0, scoped) | RR-secret, RR-pool (+3 more) |
| RP90 | `spec/helpers/ui.lua` | GetMouseFoci: nothing is ever under the cursor | KILLED (1167 / 2 / 0, scoped) | RA-tip, RK11 |
| RP92 | `Integrations/GroupFinder/Retail.lua` | drawRow: the title re-anchored where it already is (the anchor touched; no rect moves) | KILLED (1168 / 1 / 0, scoped) | RR-anchor |
| RP93 | `Integrations/GroupFinder/Retail.lua` | drawRow: the line under the title re-anchored where it already is (no rect moves) | KILLED (1168 / 1 / 0, scoped) | RR-anchor |
| RP94 | `Integrations/GroupFinder/Retail.lua` | titleGeometry: an unreadable shown state is read as hidden (the slot on the voice icon) | KILLED (1167 / 2 / 0, scoped) | RR-secret (+1 more) |
| RP95 | `Integrations/GroupFinder/Retail.lua` | titleGeometry: the shown states are not vetted (a secret is truthy) | KILLED (1167 / 2 / 0, scoped) | RR-secret (+1 more) |
| RP96 | `Integrations/GroupFinder/Retail.lua` | applicantGeometry: an unreadable icon state is read as hidden (the slot on the icon) | KILLED (1167 / 2 / 0, scoped) | RA-secret (+1 more) |
| RP97 | `Integrations/GroupFinder/Retail.lua` | applicantGeometry: an icon's shown state is not vetted (a secret is truthy) | KILLED (1167 / 2 / 0, scoped) | RA-secret (+1 more) |
| RP98 | `Integrations/GroupFinder/Retail.lua` | addNote: a tooltip another frame owns gets the block (Blizzard's OnEnter returned at once) | KILLED (1168 / 1 / 0, scoped) | RA-tip |
| RP99 | `Integrations/GroupFinder/Retail.lua` | focused: GetMouseFoci's result is not vetted | KILLED (1168 / 1 / 1, scoped) | RA-secret, the Guard ring (after_each) |
| RP100 | `Integrations/GroupFinder/Retail.lua` | enterHook: the member's parent is not vetted | KILLED (1168 / 1 / 1, scoped) | RA-secret, the Guard ring (after_each) |
| RP101 | `Integrations/GroupFinder/Retail.lua` | drawApplicant: OnEnter hooked only once a frame shows a noted applicant | KILLED (1168 / 1 / 0, scoped) | RA-tip |
| RP91 | `UI/NoteTooltip.lua` | AddNoteBlock: the icon's columns kept with the icon off (a fitting word cut) | KILLED (1098 / 1 / 0, scoped) | tooltip_spec TT-style "word only: a 12-letter CJK word stays whole beside Player Codex" |

### Re-anchored entries

- **MR93** (`UI/NoteTooltip.lua`, "AddNoteBlock: the marker uncut, whatever its width"): its `old`
  is now the line with `Marker.ShowIcon() and ICON_COLUMNS or 0`. Rerun with the whole
  `NoteTooltip.lua` family (CH64-CH70, UT15-UT17, UT20, UT22, UT23, UT28, UT29, UT33,
  MR90-MR94) and RP91: 22 / 22 killed (scoped, 1099 tests).
- **RP11, RP12** were re-anchored on the shown-state change (below) and rerun with RP13-RP15
  and RP29-RP32 on the final code: killed.

### The rule for Retail rows (RR-anchor, RP92, RP93)

The lines under the title never move and the title's anchor is never touched. RR-title and
RL-widest compare `ActivityName`'s rect with `lfgNotes` off and on, but a re-anchor to the same
spot moves no rect. RR-anchor counts every `SetPoint` / `ClearAllPoints` / `SetAllPoints` on
`Name` and `ActivityName`, and `SetWidth` / `SetSize` on `ActivityName`, around each direct call
of the row hook, in every state it meets: listed, voice, applied, voice and pending; a short and a
long title; noted or not; word only; `lfgNotes` off; locked; unlocked again. RP92 (the title
re-anchored where it is) and RP93 (the line under it re-anchored where it is) are killed by
RR-anchor alone.

### Fresh probes (the executor's, a scratch catalog)

Eighteen probes beyond the plan's catalog, first on the targeted specs (groupfinder_retail,
harness lfg_retail, static), three of them with two hunks:

- Killed at once (8): P3 `Show` before our search lines (RT-lines); P8 the block's owner check
  against the parent (RA-tip); P9 the leader's note instead of the most severe (RR-member); P10
  an icon width read unvetted (RA-secret, the ring); P12 the applicant slot's room up to 104
  (RA-setting); P14 a title slot laid out with nobody noted (RR-pool); P15 `Names.Key` instead
  of `FromChatSender` (RR-realm, RT-lock's control); P7, the icon's gap kept in the word's
  budget, survived the targeted specs and is killed by RL-widest in layout_spec (8 tests).
- P1 and P2 (two hunks): `ns.MarkerSlot` and `ns.NoteTooltip` read once at the top of
  `Retail.lua` (nil at load: UI/ loads after Integrations/). Killed: 44 and 6 failing tests
  ("attempt to index upvalue": RR-title, RL-boot, RA-tip, every RR spec, and the ring).
- Survived, then pinned (7), each promoted to the catalog:
  - P5, P6, P11: `IsShown()` of `DataDisplay`, `VoiceChat` and the applicant's icons used
    unvetted. A secret is truthy, so the slot would take the wrong room or sit on the icon. The
    shown states now pass `vetted(…, "boolean")`, and an unreadable one gives no slot, as an
    unreadable width does (RR-secret, RA-secret "an unreadable … shown state"). RP94-RP97.
  - P13: the block added to a shown tooltip another frame owns, when Blizzard's `OnEnter`
    returned at once (no listing). RA-tip "a tooltip another frame owns gets no block". RP98.
  - E2a, E2b (the plan called them equivalent): `GetMouseFoci()` and `GetParent()` used
    unvetted. An unreadable value is a Lua error caught by `Guard.Safe` (the ring). RA-secret
    "an unreadable GetMouseFoci list" and "an unreadable parent". RP99, RP100.
  - P4: `OnEnter` hooked only once a frame shows a noted applicant. RA-tip "every member frame
    is hooked once, on first sight, noted or not". RP101.

### Equivalent mutants (not in the catalog)

- **E1, `noteFor` without vetting the applicant's name:** `Names.FromChatSender` is
  `Names.Key`, whose `readable` asks `canRead` and then `type(s) == "string"`: the same vetting,
  so a secret, nil or non-string name still gets no key (225 / 0 / 0, targeted).

### Limits

- Hovering an applicant's role icon (x 104-160) shows Blizzard's member tooltip without our block:
  the icons call Blizzard's `OnEnter` function directly (LFGList.xml:219-221), and DR-014 allows
  only the member frame's `OnEnter` hook.
- When Blizzard's search update returns early (no result, LFGList.lua:3301-3305), our slot hides
  and the title keeps whatever width it had: that row is about to be re-initialised.
- Retail may give no member names (OQ-009): the row then reflects the leader only.
- While paused, a narrowed title or a shifted applicant name stays so, with its slot hidden, until
  Blizzard's next update of that row (as on Forever).
- The fake's stand-ins (the activity, item-level and member-count texts) are not in Blizzard's
  source; every assertion is relative to them. The fake models the member's width as the
  template's 250; Blizzard's update sets 200 or 256 (LFGList.lua:2128-2136), which moves nothing
  we anchor (every anchor is from the member's LEFT).

## Mutants added by TASK-029

TASK-029 writes the 0.2.0 docs: the TOC's `## Version: 0.2.0`, CHANGELOG's 0.2.0 section,
README and the CurseForge text (icon / word / both, the own words, the scrolling settings
column, the Group Finder on Forever and Retail and its limits), the in-game checklist's new
must-check items (MK-01..09, ST-14, ST-15 with ST-09..13 moved up, LF-01..09, PG-01..07, LO-17)
and the PRD's In-game trace rows for every M6 criterion and requirement. No addon code changes
but the TOC line. `spec/tools/check_docs_spec.lua` gains DO21-DO25 and DO1's client rule for
the Group Finder groups; DO1's required must-check ids grow by 33; DO5 accepts the CHANGELOG's
older release headings, and only older ones (`older`).

Built on task/TASK-028's head (b89c764, 4994 tests) while TASK-028 was in validation. The
suite after this task: 4999 tests (DO21-DO25).

Runs: `MUTATE_SPECS="spec/tools/check_docs_spec.lua"` (129 scoped tests), one run at a time.
RD01-RD25 and the eight re-anchored DK entries first ran before DO24 and DO25 existed
(33 / 33 killed), then all 38 again on the final spec; every row below is the final run.
RD11 and RD12 change addon code (the pause, the TOC) and also break other specs on the whole
suite. The "Killed by" column comes from a separate TAP pass that applies each mutant to a copy
and runs check_docs_spec.

| Mutant | File | Bug | After | Killed by |
|---|---|---|---|---|
| RD01 | `README.md` | README: the own words are not named | KILLED (128 / 1 / 0, scoped) | DO21 |
| RD02 | `docs/curseforge.md` | curseforge.md: a marker label the page does not show | KILLED (127 / 2 / 0, scoped) | DO11, DO21 |
| RD03 | `README.md` | README: the wrong word limit | KILLED (128 / 1 / 0, scoped) | DO21 |
| RD04 | `CHANGELOG.md` | CHANGELOG: the wrong word limit | KILLED (128 / 1 / 0, scoped) | DO21 |
| RD05 | `README.md` | README: icon or word, never both | KILLED (128 / 1 / 0, scoped) | DO21 |
| RD06 | `README.md` | README: Forever's browse list is not named | KILLED (128 / 1 / 0, scoped) | DO22 |
| RD07 | `docs/curseforge.md` | curseforge.md: Retail's Premade Groups are not named | KILLED (128 / 1 / 0, scoped) | DO22 |
| RD08 | `CHANGELOG.md` | CHANGELOG: the applicants are not named | KILLED (128 / 1 / 0, scoped) | DO22 |
| RD09 | `CHANGELOG.md` | CHANGELOG: the Group Finder's pause is not said | KILLED (128 / 1 / 0, scoped) | DO22 |
| RD10 | `CHANGELOG.md` | CHANGELOG: a Group Finder toggle the page does not show | retired | since the changelog restructure 693c833 the 0.2.0 section names the toggle twice (New and Changed), so no one-site mutant removes it, and DO11 accepts any quote holding a word run of an addon string; DO22 keeps checking the toggle is named |
| RD11 | `Integrations/GroupFinder/GroupFinder.lua` | Paused: the lock does not pause the Group Finder (the docs say it does) | KILLED (128 / 1 / 0, scoped) | DO22 |
| RD12 | `PlayerCodex_Mainline.toc` | TOC: no Retail Group Finder, but the docs claim it | KILLED (127 / 2 / 0, scoped) | DO22, DO25 |
| RD13 | `docs/testing/in-game-checklist.md` | checklist: the |cfe item MK-05 is gone | KILLED (127 / 2 / 0, scoped) | DO1, DO15 |
| RD14 | `docs/testing/in-game-checklist.md` | checklist: the Forever taint item LF-06 is gone | KILLED (127 / 2 / 0, scoped) | DO1, DO15 |
| RD15 | `docs/testing/in-game-checklist.md` | checklist: two Retail items with one id | KILLED (127 / 2 / 0, scoped) | DO1, DO15 |
| RD16 | `docs/testing/in-game-checklist.md` | checklist: the long-word item LO-17 is a nice-to-check | KILLED (128 / 1 / 0, scoped) | DO1 |
| RD17 | `CHANGELOG.md` | CHANGELOG: an older section with a newer version | KILLED (128 / 1 / 0, scoped) | DO5 |
| RD18 | `CHANGELOG.md` | CHANGELOG: a version that was never released | KILLED (128 / 1 / 0, scoped) | DO5 |
| RD19 | `docs/testing/in-game-checklist.md` | checklist RT-01: no addon version | KILLED (128 / 1 / 0, scoped) | DO23 |
| RD20 | `docs/testing/in-game-checklist.md` | checklist: the install step names no zip version | KILLED (128 / 1 / 0, scoped) | DO23 |
| RD21 | `docs/curseforge.md` | curseforge.md: no build version | KILLED (128 / 1 / 0, scoped) | DO23 |
| RD22 | `specs/product_specs.md` | PRD: an M6 criterion without its trace row | KILLED (128 / 1 / 0, scoped) | DO15 |
| RD23 | `specs/product_specs.md` | PRD: a trace row names a checklist id that does not exist | KILLED (128 / 1 / 0, scoped) | DO15 |
| RD24 | `specs/product_specs.md` | PRD: the Group Finder criteria lose their label again | KILLED (128 / 1 / 0, scoped) | DO15 |
| RD25 | `docs/testing/in-game-checklist.md` | checklist MK-04: Glass is claimed to show the note | KILLED (128 / 1 / 0, scoped) | DO16 |
| RD26 | `CHANGELOG.md` | CHANGELOG: the Retail role-icon known issue is gone | KILLED (128 / 1 / 0, scoped) | DO25 |
| RD27 | `docs/testing/in-game-checklist.md` | checklist: a Forever Group Finder item tagged Retail | KILLED (128 / 1 / 0, scoped) | DO1 |
| RD28 | `specs/product_specs.md` | PRD: an M6 requirement without its trace row | KILLED (128 / 1 / 0, scoped) | DO24 |
| RD29 | `docs/curseforge.md` | curseforge.md: the Retail role-icon limit is gone | KILLED (128 / 1 / 0, scoped) | DO25 |
| RD30 | `README.md` | README: the Retail role-icon limit is gone | KILLED (128 / 1 / 0, scoped) | DO25 |
| DK44 | `README.md` | README: Chattynator is not named | KILLED (128 / 1 / 0, scoped) | DO7 |
| DK45 | `README.md` | README: Glass is claimed to show the note on hover | KILLED (127 / 2 / 0, scoped) | DO7, DO16 |
| DK50 | `CHANGELOG.md` | CHANGELOG: no known issues | KILLED (128 / 1 / 0, scoped) | DO9 |
| DK63 | `docs/curseforge.md` | curseforge.md: Glass is claimed to show the note on hover | KILLED (128 / 1 / 0, scoped) | DO16 |
| DK68 | `README.md` | README: Chattynator's hover is not supported | KILLED (128 / 1 / 0, scoped) | DO7 |
| DK69 | `README.md` | README: ElvUI's hover is not supported | KILLED (128 / 1 / 0, scoped) | DO7 |
| DK91 | `docs/testing/in-game-checklist.md` | checklist: a zip of another version | KILLED (127 / 2 / 0, scoped) | DO5, DO23 |
| DK92 | `docs/testing/in-game-checklist.md` | checklist RT-01: another addon version | KILLED (127 / 2 / 0, scoped) | DO5, DO23 |

### Re-anchored entries

- **DK44, DK45, DK63, DK68, DK69:** the docs' "status icons" became "ratings" (README's chat
  addon bullets, curseforge.md's Glass sentence); ElvUI's bullet gained "before the name's
  brackets". Same intent, new text.
- **DK50:** CHANGELOG now has two `### Known issues` headings (0.2.0 and 0.1.0); the entry
  quotes the 0.2.0 one with its first line, so it still removes the TOC version's Known issues
  (DO9).
- **DK91, DK92:** the checklist's zip and RT-01 moved to 0.2.0; the mutants still name another
  version (0.9.0).

### Version pins

`spec/helpers/toc.lua` (`REQUIRED.Version`) and `spec/sanity_spec.lua` (the TOC case, the
`GOOD_TOC` fixture and the "a wrong version" case, which now turns 0.2.0 into 0.1.0) pin 0.2.0.
`spec/tools/build_spec.lua`'s two real-addon cases read the zip name from the TOC, so the next
release does not break them; its fixture cases build their own TOC and keep 0.1.0.
`spec/addon/compat_glass_spec.lua` GS3 follows README's new Glass wording.

### Fresh probes (the executor's, a scratch catalog)

Eleven probes beyond the plan's catalog, scoped to check_docs_spec:

- Killed at once (2): P05 `Paused` with `and` instead of `or` (DO22: unpaused when unlocked,
  paused under a PvP lock); P11 DO5 without its `released` clause (the spec itself fails on the
  real CHANGELOG's 0.1.0, so the clause is needed).
- Survived, then pinned (4), promoted to the catalog:
  - P04: an M6 requirement's trace row deleted. `--prd` asks a row for every criterion, not
    every requirement, so the task's "every M6 requirement is traced" was unchecked. DO24 asks a
    row for every MARK and LFG requirement (at least 50 seen). RD28.
  - P01, P09 (and README's line, RD30): the Retail role-icon limit removed from a public doc.
    DO25 asks each public doc for a line naming "applicant's role icons" with "hover the" while
    the TOC loads `Retail.lua` (the behaviour is RA-tip's in groupfinder_retail_spec). RD26,
    RD29, RD30.
  - P03: a Forever Group Finder item tagged [Retail]. DO1 now asks LF items for [Forever] and PG
    items for [Retail]. RD27.
- Survived, left as prose (5): P02 README's "up to five" changed to six (MAX_PLAYERS is not
  matched against number words); P06 the checklist's "0.2.x beta" changed to 0.3.x (DO5 matches
  only x.y.z); P07 README's "never hides, sorts or declines anyone" removed; P08 DB-01's
  `GroupFinder Retail` adapter name changed; P10 README's PvP bullet without the Group Finder
  (DO22 finds the pause in the Known limitations bullet).
- Spec sensitivity (plan §8, each in a scratch copy with the mutant it guards): `older` made
  to return true lets RD17 survive (129 / 0 / 0), RD17 alone is killed (128 / 1 / 0); DO22's
  `describes` without "marker" lets RD07 survive (129 / 0 / 0).

### Limits

- DESIGN.md, `group-finder.md` and the PRD's prose are not machine-checked; review and a one-off
  quote script (DESIGN.md's M6 sections against every addon string) cover them. The script found
  only example text, glyphs, copy terms and the historic "Chat icons paused".
- The checklist items are run by hand.
- DO22's SURFACES table is a hand list keyed by the TOC's Group Finder files; DO25's wording
  ("applicant's role icons", "hover the") is a hand choice.
- RD22-RD24 and RD28 mutate the PRD, which the public mirror does not ship. The export drops
  every catalog entry whose file lies under a path it removes (RE34-RE40 below), so a
  whole-catalog run in the mirror reports no BADPATCH; DO15 and DO24 still go pending there.

### Validation iteration 1

Findings fixed here: housekeeper-1 and spec-alignment-checker-1 (ST-13 now asks for the inner
space of a word box and for Enter leaving Options open; a docs check cannot see the sentence, so
it is not mutated), and the orchestrator's decision that the export drops the catalog entries of
the files it removes.

- **The export** filters spec/mutants.lua with a luajit one-shot read inside tools/export-public.sh:
  it walks the file as Lua (strings, long strings and comments skipped, so braces and a
  look-alike `{ id = ... }` inside a replacement do not count), takes each top-level entry's
  `file`, and cuts the entry (its lines, or only its text when it shares a line) when the file
  is, or is below, a removed path. The rest of the text stays as it is; a catalog that does not
  load stops the export before the target is touched.
- **Spec:** spec/tools/export_public_spec.lua, "the mutation catalog": a fixture catalog with an
  entry for each removed path (one-line and several-line ones, a header comment with braces),
  kept entries whose path only starts like a removed one (`specsheet/`, `docs/design/`,
  `PRODUCT.mdx`), the exact text of the kept entries, a catalog with nothing to drop, one of
  removed entries only, two entries on one line, an unreadable catalog and a repo without one.
  Seen red before the script change (3 failures), green after (34 / 34).
- **RE01-RE33** (the export's own mutants) rerun scoped to spec/tools/export_public_spec.lua after
  the change, none re-anchored: 33 / 33 killed.

| id | mutant | result | killed by |
|----|--------|--------|-----------|
| RE34 | the catalog is not filtered | KILLED (29 / 5 / 0, scoped) | export_public_spec: the mutation catalog (loses every entry, keeps the text, ...) |
| RE35 | a path that only starts like a removed one is dropped too | KILLED (31 / 3 / 0, scoped) | export_public_spec: the mutation catalog (specsheet, PRODUCT.mdx kept) |
| RE36 | only the exact removed path is dropped, not one below a removed folder | KILLED (30 / 4 / 0, scoped) | export_public_spec: the mutation catalog |
| RE37 | a dropped entry leaves its lines behind | KILLED (33 / 1 / 0, scoped) | export_public_spec: keeps the kept entries' text exactly |
| RE38 | braces inside a long string are counted | KILLED (12 / 22 / 0, scoped) | export_public_spec: the mutation catalog (several tests, the export stops) |
| RE39 | a brace inside a line comment is counted | KILLED (10 / 24 / 0, scoped) | export_public_spec: the mutation catalog (several tests, the export stops) |
| RE40 | a dropped entry leaves its comma behind | KILLED (11 / 23 / 0, scoped) | export_public_spec: the mutation catalog (several tests, the export stops) |
## Validation iteration 1: the security, test-quality and simplifier findings (RP102-RP130)

The reviews found two Retail room and GetMouseFoci survivors, a missing guard for the "never
write a Blizzard frame, script or field" rule, and the logic and constants Retail copied from
Forever and the core. All are fixed and promoted (29 new entries); one run, scoped to
`groupfinder_retail`, `groupfinder_forever`, `groupfinder` (core), both `lfg` harness specs,
`layout` and `static` (1339 tests, baseline green), at most two runs at once.

What changed:
- **Room 143 (test-quality 1):** a voice icon on an application takes 22 off the application's
  165. RR-title and RL-widest (both modes, every profile) now cover listed, voice, application and
  both.
- **GetMouseFoci lists (test-quality 2):** the client's function returns a list of every frame
  under the cursor, topmost first (InputDocumentation.lua:54; Blizzard walks the whole list:
  LFGList.lua:2139-2148, 3464-3473; Menu.lua:67 takes the first as the top focus). The fake now
  does too (`fake.hover(w, above)`), Blizzard's two updates in `lfg_retail.lua` walk it as the
  client does (the friend and voice icons end the walk; their own OnEnter is not modelled) and
  read it through the client's own function, not the one a test replaced. RK12-RK15 pin that;
  RA-tip covers the member second in the list (behind a frame, behind an unreadable entry) and a
  list without the member or with nothing in it.
- **Non-interference (security 1):** RN-row and RN-member: every mutating method of every
  Blizzard row, member, region and icon is logged around each hook, and each object's fields,
  points and scripts are compared before and after. Allowed: the title's `SetWidth`, the
  applicant name's `SetPoint`, one `HookScript("OnEnter")` per member frame (watched from the
  frame's creation: `F.onNewMember`), lines and `Show` on GameTooltip.
- **Shared code (simplifier 1):** `GroupFinder.WordBudget(part, iconSize)` (Forever's `wordBudget`
  and Retail's budget line), `GroupFinder.NAME_GAP`, `GroupFinder.Vetted` (Retail's `vetted` was
  GroupFinder.lua's text) and `MarkerSlot.GAP` replace the copies. Left: `yes` / `shown`,
  Forever's `number` / `frame`, `noteFor`'s key rule and the fakes' shared `copy` / `counted`
  (minor findings).

| Mutant | File | Bug | After | Killed by |
|---|---|---|---|---|
| RP102 | `Integrations/GroupFinder/Retail.lua` | titleGeometry: a voice icon on an application takes 22 off the listed room (154), not off the application's (validation: test-quality-1) | KILLED (1314 / 25 / 0, scoped) | RR-title |
| RP103 | `Integrations/GroupFinder/Retail.lua` | focused: only the first frame under the cursor counts (validation: test-quality-2) | KILLED (1336 / 2 / 1, scoped) | RA-tip, static "focused vets f" |
| RP104 | `Integrations/GroupFinder/Retail.lua` | focused: an unreadable entry in the list is compared unvetted (validation: test-quality-2) | KILLED (1337 / 2 / 0, scoped) | RA-tip, static "focused vets f" |
| RP105 | `Integrations/GroupFinder/Retail.lua` | drawApplicant: a field written on the member frame (taint) (validation: security-1a) | KILLED (1338 / 1 / 0, scoped) | RN-member |
| RP106 | `Integrations/GroupFinder/Retail.lua` | drawApplicant: the member frame's OnLeave script replaced (validation: security-1b) | KILLED (1336 / 3 / 0, scoped) | RN-member |
| RP107 | `Integrations/GroupFinder/Retail.lua` | drawApplicant: Blizzard's name text rewritten (validation: security-1c) | KILLED (1336 / 3 / 0, scoped) | RN-member |
| RP108 | `Integrations/GroupFinder/Retail.lua` | drawApplicant: a field written on the member frame on its first sight only (validation: security-1) | KILLED (1338 / 1 / 0, scoped) | RN-member |
| RP109 | `Integrations/GroupFinder/Retail.lua` | drawApplicant: the member frame's OnLeave script replaced on its first sight only (validation: security-1) | KILLED (1338 / 1 / 0, scoped) | RN-member |
| RP110 | `Integrations/GroupFinder/Retail.lua` | drawApplicant: the friend icon hidden (validation: security-1) | KILLED (1311 / 28 / 0, scoped) | RA-slot, RN-member |
| RP111 | `Integrations/GroupFinder/Retail.lua` | drawRow: Blizzard's title text rewritten (validation: security-1c) | KILLED (1306 / 33 / 0, scoped) | RR-title, RR-secret, RR-setting (+1 more) |
| RP112 | `Integrations/GroupFinder/Retail.lua` | drawRow: a field written on the search row (taint) (validation: security-1a) | KILLED (1336 / 3 / 0, scoped) | RN-row |
| RP113 | `Integrations/GroupFinder/Retail.lua` | addList: GameTooltip's strata set (validation: security-1) | KILLED (1338 / 1 / 0, scoped) | RN-row |
| RP114 | `Integrations/GroupFinder/Retail.lua` | addNote: a field written on the member frame by its OnEnter hook (validation: security-1) | KILLED (1338 / 1 / 0, scoped) | RN-member |
| RP115 | `Integrations/GroupFinder/Retail.lua` | drawApplicant: the member's OnEnter replaced, not hooked (validation: security-1) | KILLED (1322 / 9 / 8, scoped) | RR-secret, RT-lock, RA-secret (+3 more) |
| RP116 | `Integrations/GroupFinder/Retail.lua` | drawApplicant: the leaver icon moved (validation: security-1) | KILLED (1336 / 3 / 0, scoped) | RN-member |
| RP117 | `spec/helpers/ui.lua` | GetMouseFoci: the frames above the hovered one are not listed (validation: test-quality-2) | KILLED (1334 / 4 / 1, scoped) | RA-tip, RK15, RK12 (+1 more) |
| RP118 | `spec/helpers/ui.lua` | GetMouseFoci: the frames above come after the hovered one (validation: test-quality-2) | KILLED (1334 / 4 / 1, scoped) | RA-tip, RK15, RK12 (+1 more) |
| RP119 | `spec/helpers/ui.lua` | hover: the frames above are kept from the last hover (validation: test-quality-2) | KILLED (1338 / 1 / 0, scoped) | RK15 |
| RP120 | `spec/helpers/lfg_retail.lua` | fake member update: only the first frame in the list can be the member (validation: test-quality-2) | KILLED (1336 / 3 / 0, scoped) | RA-tip, RK12 |
| RP121 | `spec/helpers/lfg_retail.lua` | fake member update: a friend icon above the member does not end the walk (validation: test-quality-2) | KILLED (1338 / 1 / 0, scoped) | RK12 |
| RP122 | `spec/helpers/lfg_retail.lua` | fake row update: only the first frame in the list can be the row (validation: test-quality-2) | KILLED (1338 / 1 / 0, scoped) | RK13 |
| RP123 | `spec/helpers/lfg_retail.lua` | fake row update: a voice icon above the row does not end the walk (validation: test-quality-2) | KILLED (1338 / 1 / 0, scoped) | RK13 |
| RP124 | `spec/helpers/lfg_retail.lua` | fake updates read the cursor through the global a test or an addon replaced (validation: test-quality-4) | KILLED (1336 / 2 / 1, scoped) | RA-secret, RA-tip, RK14 |
| RP125 | `spec/helpers/lfg_retail.lua` | fake: a member frame's creation is not announced (validation: security-1) | KILLED (1338 / 0 / 1, scoped) | RN-member |
| RP126 | `Integrations/GroupFinder/GroupFinder.lua` | WordBudget: the icon's size is not taken off, only the gap (validation: simplifier-1) | KILLED (1282 / 57 / 0, scoped) | FL-widest, RL-widest (Forever and layout specs; no Retail-only spec fails) |
| RP127 | `Integrations/GroupFinder/GroupFinder.lua` | WordBudget: the gap is not taken off, only the icon's size (validation: simplifier-1) | KILLED (1330 / 9 / 0, scoped) | FL-widest, RL-widest (Forever and layout specs; no Retail-only spec fails) |
| RP128 | `Integrations/GroupFinder/GroupFinder.lua` | WordBudget: the icon is taken off even when it is not shown (word only) (validation: simplifier-1) | KILLED (1337 / 2 / 0, scoped) | RA-setting, FR-plus |
| RP129 | `UI/MarkerSlot.lua` | MarkerSlot.GAP exported as 0 while Set keeps its own 2 (validation: simplifier-1) | KILLED (1314 / 25 / 0, scoped) | FR-member, FR-plus, FL-widest (+1 more) (Forever and layout specs; no Retail-only spec fails) |
| RP130 | `Integrations/GroupFinder/GroupFinder.lua` | Vetted: the helper Retail uses is not the vetting one (validation: simplifier-1) | KILLED (1327 / 12 / 6, scoped) | RR-secret, the suite's after_each, RT-lock (+1 more) |

### Re-anchored entries (validation iteration 1)

- **GR59** (was `Forever.lua`'s `wordBudget`) and **RP08** (was Retail's budget line) now point
  at the shared code: GR59 at `GroupFinder.WordBudget`'s icon line in `GroupFinder.lua`, RP08 at
  Retail's call (`WordBudget(..., ICON)` becomes `WordBudget(..., 0)`).
- **RP09** (the slot gets the whole room) on the new call; **RP38** (`NAME_GAP` 0) on
  `GroupFinder.NAME_GAP = 4` in `GroupFinder.lua`, which now covers Forever too.
- **RP01, RP02** (`vetted`) moved to `GroupFinder.lua`'s `vetted`: the same text as GR05, GR06.
- **RP75, RP80, RP90** (the fake's OnEnter by name, GetMouseFoci) on the list walk.

### Rerun on the final code

- All 160 GR entries and RP01-RP130, scoped as above: every one KILLED except four whose killers
  are outside that scope and were rerun with them: RP91 (tooltip, note_tooltip, chat_hover, layout,
  groupfinder_retail: 1118 tests, KILLED) and GR114, GR115 (locale, locale_keys, locale_wiring: 143
  tests, KILLED, KILLED). The `MarkerSlot.lua` family (MR65-MR84, MR140, scoped to marker_slot,
  marker, layout): 20 / 20 killed.
- Catalog anchors: every `old` occurs exactly once (`check_anchors.sh`: 0 bad).

## After the changelog restructure (693c833)

DK70, DK71, DK72, RD08 and RD09 re-anchored on the new CHANGELOG text: 5 / 5 KILLED (check_docs_spec, scoped). RD10 retired (see its row).

## Mutants added by TASK-030

TASK-030 draws the plate and strip outlines one physical pixel wide (a tester's note window lost
the selected plate's left edge at 0.956 pixels per unit). `UI/Hairline.lua` sizes each edge with
`PixelUtil.GetNearestPixelSize(0, region:GetEffectiveScale(), 1)` (zero units rounded to whole
pixels, at least one: exactly one pixel; `GetNearestPixelSize(1, ...)` rounds 1 unit to two
pixels from 1.5 a unit, which PX03 shows the sweep catches), falls back to 1 unit when PixelUtil
or a value is missing or unreadable, and re-sizes on the window's OnShow and on UI_SCALE_CHANGED
/ DISPLAY_SIZE_CHANGED while it is shown. The note window's three standing plates and the list
window's three toggles and its strip use it. Fakes: `GetPhysicalScreenSize`, `Round`,
`PixelUtil`, `W:GetEffectiveScale`, UIParent's size from the display and the UI scale,
`fake.setDisplay` and `fake.setUIScale` (spec/helpers/ui.lua). The pixel model is
spec/helpers/pixels.lua.

Built on main e02b8e0 (5020 tests). The suite after this task: 5070 tests.

Runs: two scoped groups, `A` (Hairline and the windows: hairline_spec, note_window_spec,
list_window_spec, static, purity, globals, sanity; 492 tests) and `B` (the fakes and the pixel
model: harness ui_spec and pixels_spec, hairline_spec and the same hygiene specs; 501 tests);
the three TOC entries on the whole suite. The "Killed by" column comes from a separate TAP pass
(the targeted specs, one copy per mutant) and names the first three killing tests.

| Mutant | File | Bug | After | Killed by |
|---|---|---|---|---|
| NW39 | `UI/NoteWindow.lua` | the outline at alpha 0.5 (re-anchored TASK-030) | KILLED (491 / 1 / 0, scoped) | NS5 |
| NW40 | `UI/Hairline.lua` | every edge is a horizontal one (re-anchored TASK-030: Hairline) | KILLED (478 / 14 / 0, scoped) | HO2, HR1, HR2 |
| NW45 | `UI/Hairline.lua` | the top edge is vertical (re-anchored TASK-030: Hairline) | KILLED (474 / 17 / 1, scoped) | HO2, HR1, HR2 |
| NW178 | `PlayerCodex_Mainline.toc` | the TOC loads NoteWindow before Dialogs (re-anchored TASK-030) | KILLED (5053 / 4 / 22) | ND1, empty-ring check, ND2 |
| LW114 | `UI/Hairline.lua` | placement: t:SetPoint(a1) dropped (re-anchored TASK-030: Hairline) | KILLED (489 / 3 / 0, scoped) | HO1, NS5, LB6 |
| LW115 | `UI/Hairline.lua` | placement: t:SetPoint(a2) dropped (re-anchored TASK-030: Hairline) | KILLED (489 / 3 / 0, scoped) | HO1, NS5, LB6 |
| LW116 | `UI/Hairline.lua` | placement: an edge is not sized when it is made (re-anchored TASK-030: Hairline) | KILLED (488 / 4 / 0, scoped) | HO2, HR3, HR4 |
| LW143 | `PlayerCodex_Mainline.toc` | the TOC loads NoteWindow before WindowPosition (re-anchored TASK-030) | KILLED (4745 / 10 / 354) | HW1, HW2, HW3 |
| PX01 | `UI/Hairline.lua` | fit: the helper call removed, every edge 1 unit (the 0.2.0 edges) | KILLED (479 / 13 / 0, scoped) | HO2, HR1, HR2 |
| PX02 | `UI/Hairline.lua` | Size: minPixels dropped (0 units round to no pixel) | KILLED (474 / 17 / 1, scoped) | HL1, HL2, HL3 |
| PX03 | `UI/Hairline.lua` | Size: 1 unit rounded to the nearest pixel count (2 or 3 pixels from 1.5 a unit) | KILLED (483 / 8 / 1, scoped) | HL1, HL2, HL10 |
| PX04 | `UI/Hairline.lua` | watch: no re-size when the window shows | KILLED (486 / 5 / 1, scoped) | HR4, HR5, HR6 |
| PX05 | `UI/Hairline.lua` | watch: no re-size on UI_SCALE_CHANGED | KILLED (483 / 8 / 1, scoped) | HO3, HR1, HR6 |
| PX06 | `UI/Hairline.lua` | watch: no re-size on DISPLAY_SIZE_CHANGED | KILLED (487 / 4 / 1, scoped) | HO3, HR2, HR5 |
| PX07 | `UI/Hairline.lua` | onScale: hidden windows re-sized too | KILLED (487 / 5 / 0, scoped) | HR3, HR4, HR5 |
| PX08 | `UI/Hairline.lua` | onScale: no window re-sized, shown or not | KILLED (481 / 10 / 1, scoped) | HR1, HR2, HR5 |
| PX09 | `UI/Hairline.lua` | the OnShow handler is not a Guard.Safe wrapper | KILLED (243 / 0 / 255, scoped) | HO1, HO2, HO3 |
| PX10 | `UI/Hairline.lua` | the event handler is not a Guard.Safe wrapper | KILLED (243 / 0 / 255, scoped) | HO1, HO2, HO3 |
| PX11 | `UI/Hairline.lua` | positive: an unreadable value is compared unvetted | KILLED (489 / 3 / 0, scoped) | HL6, HL9, static vet order |
| PX12 | `UI/Hairline.lua` | positive: a value that is no number is compared | KILLED (490 / 2 / 0, scoped) | HL7, HL9 |
| PX13 | `UI/Hairline.lua` | positive: zero and negative values pass | KILLED (490 / 2 / 0, scoped) | HL7, HL9 |
| PX14 | `UI/Hairline.lua` | positive: an infinite value passes | KILLED (491 / 1 / 0, scoped) | HL9 |
| PX15 | `UI/Hairline.lua` | Size: the scale is not vetted | KILLED (489 / 3 / 0, scoped) | HL6, HL7, static vet order |
| PX16 | `UI/Hairline.lua` | Size: PixelUtil called unprotected | KILLED (486 / 3 / 3, scoped) | HL4, HL5, HL8 |
| PX17 | `UI/Hairline.lua` | Size: a failed call's thrown value taken as the size | KILLED (491 / 1 / 0, scoped) | HL8 |
| PX18 | `UI/Hairline.lua` | Size: the size PixelUtil returns is not vetted | KILLED (490 / 1 / 1, scoped) | HL9, static vet order |
| PX19 | `UI/Hairline.lua` | Size: PixelUtil indexed without checking it is a table | KILLED (488 / 2 / 2, scoped) | HL4, HL5, HW2 |
| PX20 | `UI/Hairline.lua` | Size: the fallback is 0, not 1 unit | KILLED (486 / 6 / 0, scoped) | HL4, HL5, HL8 |
| PX21 | `UI/Hairline.lua` | fit: the sides sized in height, the top and bottom in width | KILLED (474 / 17 / 1, scoped) | HO2, HR1, HR2 |
| PX22 | `UI/Hairline.lua` | watch: a second outline in a window forgets the first's edges | KILLED (486 / 6 / 0, scoped) | HW1, HW2, HW3 |
| PX23 | `UI/Hairline.lua` | watch: one event frame per window | KILLED (491 / 1 / 0, scoped) | HO3 |
| PX24 | `UI/Hairline.lua` | edge: the edge is never re-sized | KILLED (479 / 12 / 1, scoped) | HR1, HR2, HR4 |
| PX25 | `UI/Hairline.lua` | edge: drawn in the ARTWORK layer | KILLED (488 / 4 / 0, scoped) | HO1, HW4, HW6 |
| PX26 | `UI/Hairline.lua` | edge: the colour's alpha dropped | KILLED (488 / 4 / 0, scoped) | HO1, NS5, TG3 |
| PX27 | `UI/ListWindow.lua` | the strip's outline at the toggles' gold | KILLED (491 / 1 / 0, scoped) | RS2 |
| PX28 | `UI/ListWindow.lua` | the strip has no outline | KILLED (487 / 5 / 0, scoped) | HW4, HW6, HW7 |
| PX29 | `UI/ListWindow.lua` | the toggles' outline at alpha 0.5 | KILLED (491 / 1 / 0, scoped) | TG3 |
| PX30 | `PlayerCodex_Mainline.toc` | the TOC does not load Hairline | KILLED (4582 / 11 / 530) | HW1, HW2, HW3 |
| PX31 | `spec/helpers/ui.lua` | fake GetEffectiveScale: the parents' scale ignored | KILLED (481 / 11 / 9, scoped) | HL1, HL2, HL3 |
| PX32 | `spec/helpers/ui.lua` | fake UIParent: as high at every UI scale | KILLED (500 / 1 / 0, scoped) | PX-f6 |
| PX33 | `spec/helpers/ui.lua` | fake UIParent: always 4:3 | KILLED (500 / 1 / 0, scoped) | PX-f6 |
| PX34 | `spec/helpers/ui.lua` | fake setUIScale: UIParent keeps its size | KILLED (500 / 1 / 0, scoped) | PX-f6 |
| PX35 | `spec/helpers/ui.lua` | fake setDisplay: no DISPLAY_SIZE_CHANGED | KILLED (496 / 4 / 1, scoped) | HR2, HR5, HR6 |
| PX36 | `spec/helpers/ui.lua` | fake setUIScale: the event fires before the scale changes | KILLED (493 / 8 / 0, scoped) | HR1, HW1, HW2 |
| PX37 | `spec/helpers/ui.lua` | fake setDisplay: the physical size not kept | KILLED (480 / 21 / 0, scoped) | HL1, HL2, HL3 |
| PX38 | `spec/helpers/ui.lua` | fake Round: a negative half rounds up | KILLED (500 / 1 / 0, scoped) | PX-f2 |
| PX39 | `spec/helpers/ui.lua` | fake Round: a half rounds down | KILLED (500 / 1 / 0, scoped) | PX-f2 |
| PX40 | `spec/helpers/ui.lua` | fake PixelUtil: the factor from a fixed 1080 height | KILLED (489 / 12 / 0, scoped) | HL1, HL2, HR2 |
| PX41 | `spec/helpers/ui.lua` | fake PixelUtil: 0 with minPixels is 0 | KILLED (484 / 17 / 0, scoped) | HL1, HL2, HL3 |
| PX42 | `spec/helpers/ui.lua` | fake PixelUtil: a negative size not clamped to -minPixels | KILLED (500 / 1 / 0, scoped) | PX-f9 |
| PX43 | `spec/helpers/ui.lua` | fake PixelUtil: a positive size not clamped to minPixels | KILLED (483 / 18 / 0, scoped) | HL1, HL2, HL3 |
| PX44 | `spec/helpers/ui.lua` | fake PixelUtil: Round read when the fake was made, not at the call | KILLED (500 / 1 / 0, scoped) | PX-f11 |
| PX45 | `spec/helpers/ui.lua` | fake PixelUtil: the screen size read from the fake, not the global | KILLED (499 / 2 / 0, scoped) | HL8, PX-f11 |
| PX46 | `spec/helpers/ui.lua` | fake PixelUtil: pixels not turned back into units at the scale | KILLED (485 / 16 / 0, scoped) | HL1, HL2, HL3 |
| PX47 | `spec/helpers/pixels.lua` | pixels: no float noise strip | KILLED (498 / 3 / 0, scoped) | HW3, HW4, PXM5 |
| PX48 | `spec/helpers/pixels.lua` | pixels: ppu without the effective scale | KILLED (486 / 15 / 0, scoped) | HO2, HR1, HR2 |
| PX49 | `spec/helpers/pixels.lua` | pixels: a region under a scaled frame is counted | KILLED (500 / 1 / 0, scoped) | PXM6 |
| PX50 | `spec/helpers/pixels.lua` | pixels: sides snapped down, not to the nearest line | KILLED (499 / 2 / 0, scoped) | PXM2, PXM3 |
| PX51 | `spec/helpers/pixels.lua` | pixels: the height counted from the left and right sides | KILLED (489 / 12 / 0, scoped) | HO2, HR1, HR2 |
| PX52 | `UI/Hairline.lua` | onScale: a window under a hidden UI (Alt-Z) is skipped (fresh probe P01) | KILLED (491 / 1 / 0, scoped) | HR7 |
| PX53 | `UI/Hairline.lua` | watch: the window's own OnShow replaced, not hooked (fresh probe P06) | KILLED (491 / 1 / 0, scoped) | HO4 |
| PX54 | `spec/helpers/ui.lua` | fake setDisplay: UIParent keeps its size (fresh probe P12) | KILLED (500 / 1 / 0, scoped) | PX-f6 |

### Re-anchored entries

- **NW39:** the note window's outline alpha now sits in its `Hairline.Outline(frame, b, ...)` call.
- **NW40, NW45, LW114, LW115, LW116:** the edge code moved from NoteWindow's and ListWindow's
  `edge` into `Hairline.lua`; same intent (every edge horizontal, the top edge vertical, an
  anchor dropped). LW116 ("the size line dropped") is now "an edge is not sized when it is made":
  `fit(line)` in `edge`, killed by HO2 (an outline is sized at once, before any show or event).
- **NW178, LW143:** the TOC's `UI\Hairline.lua` sits between WindowPosition and NoteWindow.

### Fresh probes (the executor's, a scratch catalog)

Thirteen probes beyond the catalog, on the targeted specs:

- Killed at once (10): P03 `v >= 0` in `positive` (HL9); P04 `v <= math.huge` (HL9); P05 the
  bottom and left edges swapped in the outline's list (HO1, NS5, LB6); P07 the event frame named,
  a global (globals); P08 the fake's GetEffectiveScale without the frame's own scale (HL1, HL3,
  PX-f3); P09 the model's ppu over 720 (HO2, HR1); P10 Size asks at scale 1 (HL1); P13 the event
  frame forgotten on each outline (HO3); P14 only a window's first edge re-sized (HR1, HR2, HR4);
  P15 the fake's GetNearestPixelSize without the scale (PX-f8).
- Survived, then pinned (3), promoted to the catalog:
  - P01 `IsVisible` instead of `IsShown` in the event handler: a shown window under a hidden UI
    (Alt-Z) would keep stale edges after a scale change. HR7 re-sizes it while hidden. PX52.
  - P06 `SetScript` instead of `HookScript` for OnShow: neither window nor its template has an
    OnShow of its own today, so nothing saw it. HO4 gives the window one first and asks that it
    still runs. PX53.
  - P12 `fake.setDisplay` without re-sizing UIParent: PX-f6 read the size only after a scale
    change too. It now reads it after the display change alone. PX54.
- One more (PX17) survived the catalog's first TAP pass: HL8 threw `error(2)`, which Lua 5.1
  turns into a string with a position, so the thrown value was never a number. HL8 throws at
  level 0 now and kills it.

### Equivalent mutants (not in the catalog)

- `if type(nearest) ~= "function" then return 1 end` before the call: the `pcall` already returns
  false for a missing or non-function `GetNearestPixelSize`, so the check was removed rather than
  kept as an unkillable line.

### Limits

- The pixel model (`Round(right * ppu) - Round(left * ppu)`, sides rounded to 1e-6 pixel first)
  is the task's; the client's own snapping is C side. PE-01 (in-game checklist) looks at the
  edges at 0.64, 1.15 and 0.71 on both clients.
- fake.rect models no frame's own scale, so pixels.drawn refuses a region under a scaled frame;
  neither window scales itself.
- The fake runs a frame's OnShow only when that frame is shown, not when a hidden parent shows;
  both windows hook their own top frame, which is the frame that shows.
- That UI_SCALE_CHANGED fires after UIParent's new scale is in place comes from Blizzard's own
  handlers reading `GetEffectiveScale` in it (ScaleToFitFrame.lua, MarchingAnts.lua), not from a
  C-side source.
- main's catalog already had 6 BADPATCH anchors on CHANGELOG.md (DK70-DK72, RD08-RD10, since the
  changelog restructure 693c833); this task does not touch them.

## Mutants added by TASK-031

Retail 12.1.7's `UnitPopupManager:OpenMenu` writes the second name part to
`contextData.surname` (Gethe live branch, build 71263, `Blizzard_UnitPopupShared/UnitPopupShared.lua:33-50`);
12.1.5 wrote `contextData.server` (`:33-46` of the older copy). Menu.lua's `secondPart` now reads
`surname`, then `server` on Retail (`surname` only on Forever). The unit popup fake follows each
build: the `retail` profile (12.1.5, `serverPopup`) writes `server` and always splits; Forever and
`retail_ptr` (12.1.7) write `surname` and split only while `RegionalUniqueNamesEnabled()` is false
(`NameUtil.SplitPlayerNameIntoParts`, Retail `Blizzard_FrameXMLUtil/NameUtil.lua:38-41`).
menu_spec runs every case on forever, retail 12.1.5 and retail 12.1.7.

Scope: menu, ui, strict_safe, static, purity, globals, locale_wiring, layout, client, init and
sanity specs (1913-test baseline; 1915 after the probe pins). Killed by: the first failing tests on
the targeted specs (TAP).

| Id | File | Mutant | Result | Killed by |
|----|------|--------|--------|-----------|
| RS01 | `Integrations/Menu.lua` | Retail reads server before surname (a 12.1.7 surname loses to a stale server) | KILLED (1907 / 6 / 0, scoped) | menu_spec (retail 12.1.5/12.1.7): reads the second part from this client's own field; is disabled for a secret surname, whatever the other field holds (+4 more) |
| RS02 | `Integrations/Menu.lua` | Retail reads only server (the 0.2.0 bug: 12.1.7's surname is never read) | KILLED (1893 / 20 / 0, scoped) | menu_spec (retail 12.1.7): keys Thrall-Doomhammer by his own realm on every unit-less tag; acceptance on retail 12.1.7 (+ the field cases) |
| RS03 | `Integrations/Menu.lua` | Retail reads only surname (12.1.5's server is never read) | KILLED (1892 / 21 / 0, scoped) | menu_spec (retail 12.1.5): keys Thrall-Doomhammer by his own realm on every unit-less tag; secret second part (+ more) |
| RS04 | `Integrations/Menu.lua` | secondPart: no fallback, the first field only | KILLED (1891 / 22 / 0, scoped) | as RS03 |
| RS05 | `Integrations/Menu.lua` | secondPart: a secret surname falls through to server | KILLED (1903 / 10 / 0, scoped) | menu_spec: is disabled with the hidden-name tooltip for a readable name with a secret second part (every build); secret surname, whatever the other field holds |
| RS06 | `Integrations/Menu.lua` | secondPart: a value is compared before it is vetted | KILLED (1912 / 1 / 0, scoped) | static_spec: vet order secondPart vets v with Guard.CanRead before any other use |
| RS07 | `Integrations/Menu.lua` | secondPart: a surname that is no text falls through to server | KILLED (1911 / 2 / 0, scoped) | menu_spec (retail 12.1.5/12.1.7): adds nothing for a surname that is no text, and never falls back to the server |
| RS08 | `Integrations/Menu.lua` | Resolve: a hyphenated name with no second part loses its realm | KILLED (1864 / 48 / 4, scoped) | menu_spec: keys a hyphenated name with no second part as a chat sender (retail 12.1.5/12.1.7); Forever's unit-less tags; acceptance on forever (+ more) |
| RS09 | `spec/helpers/apis.lua` | fake unit popup: 12.1.7 writes server | KILLED (1901 / 12 / 0, scoped) | ui_spec: open a 12.1.7 unit popup with surname...; menu_spec (retail 12.1.7) unit-less tags |
| RS10 | `spec/helpers/apis.lua` | fake unit popup: 12.1.5 writes surname | KILLED (1901 / 12 / 0, scoped) | ui_spec: open a unit popup with each client's contextData; menu_spec (retail 12.1.5) unit-less tags |
| RS11 | `spec/helpers/apis.lua` | fake unit popup: 12.1.7 splits with regional names on | KILLED (1910 / 3 / 0, scoped) | ui_spec: open a 12.1.7 unit popup...; open a unit popup with each client's contextData; menu_spec (retail 12.1.7): hyphenated name, regional names |
| RS12 | `spec/helpers/apis.lua` | fake unit popup: 12.1.7 never splits | KILLED (1902 / 11 / 0, scoped) | menu_spec (retail 12.1.7): unit-less tags (contextData.surname); ui_spec |
| RS13 | `spec/helpers/apis.lua` | fake unit popup: split at the last hyphen | KILLED (1912 / 1 / 0, scoped) | ui_spec: open a 12.1.7 unit popup with surname, split only without regional names |
| RS14 | `spec/helpers/apis.lua` | fake profile: retail (12.1.5) gets the 12.1.7 popup | KILLED (1877 / 1 / 35, scoped) | menu_spec (retail 12.1.5): every unit-less popup (RegionalUniqueNamesEnabled is nil on 12.1.5); ui_spec |
| RS15 | `Integrations/Menu.lua` | secondPart: a false surname falls through to server (probe P01) | KILLED (1913 / 2 / 0, scoped) | menu_spec (retail 12.1.5/12.1.7): adds nothing for a surname that is no text |
| RS16 | `Integrations/Menu.lua` | secondPart: the field is read again after vetting (probe P06) | KILLED (1913 / 2 / 0, scoped) | menu_spec (retail 12.1.5/12.1.7): keys the very value it vetted: each field is read once |

### Re-anchored entries

The lines they quoted changed; each keeps its meaning on the new text, all KILLED in the same
scoped run:

- **ME01** (the other client's fields): `Client.IS_FOREVER and { "surname", "server" } or { "surname" }`. KILLED (1891 / 22 / 0).
- **ME02** (Forever reads server too): `local SECOND = { "surname", "server" }`. KILLED (1912 / 1 / 0).
- **ME18** (the menu's second part is ignored): on `name, second = contextData.name, secondPart(contextData)`. KILLED (1873 / 38 / 2).
- **ME63** (the fake: Retail does not split): now 12.1.5 does not split, `not serverPopup and not g.RegionalUniqueNamesEnabled()`. KILLED (1902 / 11 / 0).
- Rerun on the same scope because the lines around them changed: ME16 KILLED (1871 / 30 / 12),
  ME17 KILLED (1902 / 11 / 0); the fake's profile rows F17 KILLED (1911 / 2 / 0), F18 KILLED
  (1437 / 474 / 2), F21 KILLED (1886 / 27 / 0).

### Fresh probes (a scratch catalog)

| Probe | Mutant | Result |
|-------|--------|--------|
| P01 | secondPart: a false surname falls through to server | SURVIVED, then pinned (`7`, `false` and `{}` surnames give no entry) and promoted as RS15 |
| P02 | secondPart: `pairs` instead of `ipairs` over SECOND | SURVIVED: equivalent. SECOND is an array of one or two strings; LuaJIT and Lua 5.1 walk the array part in index order |
| P03 | Resolve: `server` as a last resort on every client | KILLED (1912 / 1 / 0): menu_spec (forever) reads the second part from this client's own field |
| P04 | secondPart: no field set still reads `server` | KILLED (1912 / 1 / 0): the same Forever case |
| P05 | fake: no profile counts as 12.1.5 (`serverPopup = false`) | KILLED (1877 / 1 / 35) |
| P06 | secondPart: the field is read again after vetting | SURVIVED, then pinned (a contextData whose field answers differently on a second read) and promoted as RS16 |
| P07 | fake: a split keeps the whole name | KILLED (1845 / 68 / 0) |

### Limits

- `RegionalUniqueNamesEnabled()`'s value on Retail is C-side. menu_spec sets it false on 12.1.7
  (Retail names carry realms; the comment at `UnitPopupShared.lua:44`); the case with it true (no
  split, the name keeps "-Realm") is covered too. The in-game item MN-07 checks the real menu.
- The separator `Constants.CharacterNameSeparatorConsts.CHARACTERNAME_REALMNAME_SEPARATOR` is C-side;
  the fake splits at "-", the only character Blizzard's `"^([^-]+)"` stops at.
- Pre-existing BADPATCH anchors on main (not this task's): DK70-DK72 and RD08-RD10 quote CHANGELOG
  text that 693c833 restructured.

## 0.2.1 validation (test-quality reviewer)

| id | file | mutation | result | killed by |
|---|---|---|---|---|
| PX55 | `PlayerCodex/UI/Hairline.lua` | onScale: only the first shown window is re-sized | KILLED (5190 / 1 / 0, whole suite) | hairline_spec HR8 (three shown windows, one display and one scale event) |

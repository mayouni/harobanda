# The witness's readings, kept (TCK-1)

These are the raw transcripts behind the table in `experiment/PROTOCOL.md`
under TCK-1, kept as a dated record, as the Iris desk asked
(IRIS-NEED-HAROBANDA-01 (h)): `experiment/tick_diag.sh` writes them to
`zig-out/wsl/`, which git does not track. They are readings of THIS host's
emulator and never a gate: QEMU's time is its host's, and a board gives
the first number that counts (OS-5).

Each file is one boot as the image script logged it, with only the line
ends' carriage returns and the emulator's screen-clearing bytes removed.
The settings are `tick_diag.sh`'s, read 2026-10-13 on kernel 6.12.109:

| file | the witness | woke late, median / 99th / worst (us) | past the deadline |
|---|---|---|---|
| `2026-10-13_alone.txt` | reserved on core 1, no spinners | 593 / 7618 / 12662 | 543 of 1000 |
| `2026-10-13_loose.txt` | no reservation, no spinners | 1502640 / 2972676 / 2999840 | 1000 of 1000 |
| `2026-10-13_neighbour.txt` | reserved beside the reserved spinner | 235 / 3460 / 6532 | 380 of 1000 |
| `2026-10-13_full.txt` | the machine as declared (neighbour and hog) | 1070 / 157157 / 163246 | 756 of 1000 |
| `2026-10-13_hogged.txt` | no reservation beside the hog | 1502470 / 2972449 / 2999384 | 1000 of 1000 |
| `2026-10-13_broken.txt` | lesson 12's BREAK IT: only the witness's reservation taken away | 242 / 4432 / 5428 | 247 of 1000 |

`loose` and `hogged` reserve nothing anywhere, so the image builds no timed
kernel and an absolute sleep of 1 ms costs a jiffy every period: the
lateness grows by one period each time, to three seconds after a thousand.
`broken` is better at the median than `alone`, because the neighbour keeps
the kernel timed and the witness no longer shares a core with it: a number
that reassures is the one to doubt.

`2026-11-28_pinned.txt` is the pinned `qemu_tick` boot of the regression of
2026-11-28 on kernel 6.12.119 (464 / 4948 / 8692 us, 345 of 1000 past the
deadline, signalled 0 times): the same machine read again on a newer kernel,
with its pin matched.

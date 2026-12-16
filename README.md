# geom: pull one geometry out of a Gaussian log file

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25267801.svg)](https://doi.org/10.5281/zenodo.25267801)

You ran a relaxed scan or an optimization in Gaussian and now want one
structure from it: the last one, the first one, the 7th scan point, or the
lowest- or highest-energy point. **geom.pl** finds it in the `.log` file,
prints the coordinates on screen and writes them to a small text file that is
ready to paste into a new Gaussian input. No more scrolling through the log
and copying coordinates by hand.

If geom.pl saves you time, **please consider citing it** in your publications
(see [How to cite](#how-to-cite)). It helps me keep these tools free and maintained.

| File | Needs |
|---|---|
| `geom.pl` | Perl 5 (already installed on macOS and most Linux systems; no extra modules) |

## Download

- **Download geom (zip):** https://github.com/arnabdaschem/gaussian-geom/releases/latest/download/geom.zip
- Or visit the code page on [arnabdas.net](https://arnabdas.net/code/)

Unzip it and put `geom.pl` in the folder where you run your jobs
(or anywhere on your `PATH`).

## Usage

```
perl geom.pl job.log [n|first|last|min|max] [all]
```

| Second argument | Geometry you get |
|---|---|
| *(nothing)* or `last` | the last geometry |
| `1` or `first` | the first geometry |
| `n` (a number) | the n-th geometry (1 ≤ n ≤ total number of steps) |
| `min` | the lowest-energy geometry |
| `max` | the highest-energy geometry |

Add **`all`** as the third argument to choose from every SCF step instead of
only the converged geometries (see [Converged geometries or every step](#converged-geometries-or-every-step)).
Arguments are not case sensitive (`MAX ALL` works too).

The total number of steps is always printed on the screen, so a first run
with no argument tells you which numbers are valid.

### Output file

The coordinates (element, x, y, z in Ångström) are printed on the screen
**and** written to a file named after your choice and the log file:

| Command | File written |
|---|---|
| `perl geom.pl scan.log` | `geom_last_scan.txt` |
| `perl geom.pl scan.log max` | `geom_max_scan.txt` |
| `perl geom.pl scan.log 7` | `geom_7_scan.txt` |
| `perl geom.pl scan.log first` | `geom_1_scan.txt` |
| `perl geom.pl scan.log 40 all` | `geom_40_all_scan.txt` |

- `first` is written as `1`.
- The `.log` or `.out` extension and any folder path are dropped from the name,
  and the file is written in the folder you run the command from.
- The file holds only the coordinate block, ready to paste into a Gaussian input
  after the charge/multiplicity line.
- An existing file with the same name is **overwritten**.

Screen messages (step count, selected step and energy) go to standard error and
the coordinates go to standard output, so `perl geom.pl scan.log max > coords.txt`
captures only the coordinates.

## Converged geometries or every step

By default geom.pl only counts **converged** geometries, that is every point
marked `Optimization completed` in the log:

- in a **relaxed scan**, each finished scan point;
- in an **optimization**, the final structure.

So in a 20-point scan, `perl geom.pl scan.log 7` gives you the 7th scan point
and `max` gives you the top of the scan, whatever the number of optimization
steps in between.

Add `all` to count **every SCF step** instead (every geometry Gaussian computed
an energy for), for example to look at the path of an optimization step by step.

If the log has **no converged geometry at all** (for example a job that ran out
of time or crashed), geom.pl falls back to every SCF step by itself and says so:

```
Note: no converged geometry in job.log - using every SCF step.
```

## Example

The `examples` folder has a shortened log of a 3-point relaxed scan of water
(two optimization steps per point):

```
cd examples
perl ../geom.pl water_scan.log max
```

Output on screen:

```
Total number of steps: 3 converged geometries (3 converged, 6 SCF steps in all)
Selected (max): step 3 of 3, E = -76.40430872 Hartree

O       0.00000000     0.00000000     0.11730000
H       0.00000000     0.82600000    -0.40600000
H       0.00000000    -0.82600000    -0.40600000

Geometry written to geom_max_water_scan.txt
```

`geom_max_water_scan.txt` (included in `examples`) holds just the three
coordinate lines. With `all`, the same log counts 6 steps:

```
perl ../geom.pl water_scan.log 2 all
```

```
Total number of steps: 6 SCF steps (3 converged, 6 SCF steps in all)
Selected (2): step 2 of 6, E = -76.40852110 Hartree
...
Geometry written to geom_2_all_water_scan.txt
```

## Good to know

- **Which orientation?** Each energy is paired with the last `Input orientation:`
  or `Standard orientation:` block printed before it. Gaussian normally prints
  the standard orientation after the input orientation, so you usually get
  standard-orientation coordinates. With `nosymm` (or Z-matrix input without a
  standard orientation) you get the input orientation.
- **Energies** are the `SCF Done` energies (in Hartree). For post-SCF methods
  (MP2, CCSD, ...) `min` and `max` therefore compare SCF energies, not the
  correlated ones.
- Elements are written by symbol up to radon (Z = 86); heavier atoms are written
  by atomic number.
- geom.pl only reads the log file; it never changes it.
- If the number you ask for is out of range, the script stops and tells you
  the valid range.
- Reads Gaussian 09 and Gaussian 16 output, which print geometries and SCF energies in the same format.

## How to cite

If geom.pl helps your research, please consider citing it. Thank you! Click
**"Cite this repository"** on the right side of the GitHub page for a
ready-made reference, or use:

> Das, A. (2026). *geom: pull one geometry (first, last, n-th, lowest or highest energy) out of a Gaussian log file* (Version 1.0.0) [Computer software]. Zenodo. https://doi.org/10.5281/zenodo.25267801

This DOI always points to the newest version.

## Related tools

- [log2com](https://github.com/arnabdaschem/gaussian-log2com) writes a complete new
  Gaussian input (`.com`) from the last geometry in a `.log` file, using your
  previous input as a template.
- [cclib](https://cclib.github.io/) and [GaussSum](https://gausssum.sourceforge.net/)
  are larger packages for reading Gaussian and other quantum-chemistry output.

## License and author

MIT License (see [LICENSE](LICENSE)). Free to use, modify and share, as long as the copyright notice is kept.

Written by **Arnab Das**, Department of Chemistry, University of Massachusetts Amherst · [arnabdas.net](https://arnabdas.net)

Developed with the help of AI coding assistance; tested by the author.

*Gaussian is a registered trademark of Gaussian, Inc. This project is not affiliated with or endorsed by Gaussian, Inc.*

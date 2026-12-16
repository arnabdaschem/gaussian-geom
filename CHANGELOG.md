# Changelog

## 1.0.0

First public release.

- Perl script (`geom.pl`) that pulls one geometry out of a Gaussian `.log` / `.out` file.
- Picks the first, last, n-th, lowest-energy (`min`) or highest-energy (`max`) geometry.
- Uses converged geometries by default (every point of a scan, or the final structure of an optimization); `all` switches to every SCF step.
- Falls back to every SCF step, with a note, when the log has no converged geometry (for example a job that died).
- Prints the coordinates on screen and writes them to `geom_<choice>[_all]_<logname>.txt`, ready to paste into a Gaussian input.

# Fuzzy Traffic Control

Mamdani fuzzy inference system for adaptive green-light duration. The controller uses active vehicles, queued vehicles, and fog visibility as inputs, and produces green duration as the output.

## Layout

- `src/build_fis_traffic.m` - builds and saves the FIS.
- `src/demo_fis_traffic.m` - runs example evaluations and regenerates plots.
- `TrafficFIS.fis` and `out/*.fis` - saved FIS files.
- `fig` - membership-function and decision-surface figures.

## Run

```matlab
cd src
build_fis_traffic
demo_fis_traffic
```

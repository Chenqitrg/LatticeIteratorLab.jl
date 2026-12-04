# LatticeIteratorLab

Iterators over lattice positions and traversal order. The current implementation
provides one-dimensional circular and zigzag sweeps, including direction and
completed-sweep counts. Callers decide whether to update, measure or otherwise
process each visited position. The package does not manipulate tensors or caches.

Higher-dimensional traversal is a future direction, not a current feature.

## Review order

1. [01_sweep_order.jl](examples/01_sweep_order.jl): positions, directions, and completed sweep counts.
2. [02_apply_updates.jl](examples/02_apply_updates.jl): apply a schedule to an ordinary vector.
3. [src/state.jl](src/state.jl), then [src/sweep.jl](src/sweep.jl): the complete scheduling implementation.

Each example runs independently with `julia --project=. examples/<file>`.

## Interface

```julia
using LatticeIteratorLab

positions = sweep_states(CircularSweep(max_sweeps=2), 4)
for position in positions
    # Perform the application's local update at position.site.
    println(position)
end
```

For four sites, a circular sweep visits `1, 2, 3, 4`; a zigzag sweep visits
`1, 2, 3, 4, 3, 2`. The zigzag endpoint at site 4 carries `Backward` direction.
`SweepState{D}(site, completed_sweeps)` describes one position. The counter is
zero during the first sweep. The iterator does not mutate application data or
maintain caches; consumers decide what to do at each position.

`completes_sweep(position, following_iteration)` checks whether the current
update ends its sweep. Pass the next `iterate` result, or `nothing` at the end.
For custom sweep policies, implement `LatticeIteratorLab.sweep_states` for a subtype of
`LatticeIteratorLab.AbstractSweep`. The current protocol uses integer iterator cursors.

The configuration hierarchy is
`AbstractSweep <: AbstractUpdate <: AlgorithmsInterface.Algorithm`.
`LatticeIteratorLab.AbstractUpdate` is the common base for update policies;
`LatticeIteratorLab.AbstractSweep` specializes it for sweep-based traversal.
Both abstract types are public and accessed with qualified names.

The package owns traversal, not the operation performed at each position.
The existing one-dimensional sweep types and iteration protocol remain unchanged.

## Configuration and setup

Sweep policies use `Base.@kwdef` and checked ordinary constructors. Accessors
can update parameters; Julia supplies the default equality and hashing semantics.
AlgorithmsInterface owns algorithm display (including tree display when available
upstream). This package defines no policy-specific display or configuration registry.
Applications own their settings formats and serialization; ExperimentLab's `@config`
and configuration JSON helpers are no longer part of this package's interface.

Run:

```sh
julia --project=. -e 'using Pkg; Pkg.instantiate(); Pkg.test()'
```

The existing sweep implementation was extracted from PMPSLab; the direction
and position types follow the existing traversal convention. PeriodicProductsLab
retains its reviewed cache API unchanged. PMPSLab translates scheduling
positions to cache states at the call boundary; neither lower-level package
depends on the other.

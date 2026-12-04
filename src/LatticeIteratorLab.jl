module LatticeIteratorLab

import AlgorithmsInterface as AI

"""Algorithm family for lattice update policies."""
abstract type AbstractUpdate <: AI.Algorithm end

export SweepDirection, Forward, Backward, SweepState
export CircularSweep, ZigzagSweep, sweep_states, completes_sweep
public AbstractUpdate, AbstractSweep

include("state.jl")
include("sweep.jl")

end

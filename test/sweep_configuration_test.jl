using Accessors: @set
import AlgorithmsInterface as AI

@testset "native sweep policies and keyword construction" begin
    @test LatticeIteratorLab.AbstractUpdate <: AI.Algorithm
    @test LatticeIteratorLab.AbstractSweep <: LatticeIteratorLab.AbstractUpdate
    for Sweep in (CircularSweep, ZigzagSweep)
        original = Sweep(max_sweeps=3)
        @test original isa AI.Algorithm
        @test Sweep(Int32(3)).max_sweeps == 3
        @test typeof(original)(; max_sweeps=original.max_sweeps).max_sweeps == 3
        changed = @set original.max_sweeps = 2
        @test changed.max_sweeps == 2
        @test original.max_sweeps == 3
        @test_throws ArgumentError Sweep(max_sweeps=-1)
        @test_throws ArgumentError (@set original.max_sweeps = -1)
        @test which(show, (IO, MIME"text/plain", typeof(original))) ===
              which(show, (IO, MIME"text/plain", AI.Algorithm))
    end
    @test length(sweep_states(CircularSweep(max_sweeps=2), 4)) == 8
    @test !isdefined(LatticeIteratorLab, :CONFIG_REGISTRY)
    loaded = Set(pkg.name for pkg in keys(Base.loaded_modules))
    for name in ("ExperimentLab", "Configurations", "PMPSLab", "MPSKit")
        @test !(name in loaded)
    end
end

@testset "completed-sweep boundaries" begin
    for (sweep, boundaries) in ((CircularSweep(max_sweeps=2), [4, 8]),
                                (ZigzagSweep(max_sweeps=2), [6, 12]))
        positions = sweep_states(sweep, 4)
        current = iterate(positions)
        completed_at = Int[]
        index = 0
        while current !== nothing
            state, cursor = current
            following = iterate(positions, cursor)
            index += 1
            completes_sweep(state, following) && push!(completed_at, index)
            current = following
        end
        @test completed_at == boundaries
    end
    @test completes_sweep(SweepState{Forward}(1, 0), nothing)
end

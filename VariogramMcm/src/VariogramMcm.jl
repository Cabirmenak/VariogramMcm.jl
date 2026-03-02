module VariogramMcm
using LinearAlgebra, Statistics, LsqFit, Distances, Base.Threads, Optim, Plots, SpecialFunctions

const SRC_DIR = @__DIR__

# 1. Veri yapıları (PointData, Spherical, Gaussian vb.)
include(joinpath(SRC_DIR, "core", "types.jl"))

# 2. Matematiksel formüller (predict fonksiyonları)
include(joinpath(SRC_DIR, "models", "variogram_models.jl"))

# 3. Hesaplama motoru ve Görselleştirme
include(joinpath(SRC_DIR, "calculation", "compute.jl"))
include(joinpath(SRC_DIR, "calculation", "visualize.jl"))

# 4. Optimizasyon (Fit işlemleri)
include(joinpath(SRC_DIR, "optimization", "fit.jl"))
include(joinpath(SRC_DIR, "optimization", "optimize_params.jl"))
include(joinpath(SRC_DIR, "calculation", "kriging.jl")) # Kriging dosyasını bağla [cite: 60]
# Dışarıya aktarılacak fonksiyonlar ve tipler [cite: 39, 40]
export PointData, ExperimentalVariogram, VariogramModel
export Spherical, Exponential, Gaussian, Matern
export calculate_variogram, fit_variogram, optimize_parameters, plot_variogram, predict
# Export listesine ekleyin
export ordinary_kriging, cross_validate # [cite: 62]
end # module
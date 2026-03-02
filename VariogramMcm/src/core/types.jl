# src/core/types.jl
abstract type AbstractData end

struct PointData{T<:Real, S<:Real} <: AbstractData
    coords::Matrix{T}
    values::Vector{S}
end

abstract type VariogramModel end

struct Spherical{T<:Real} <: VariogramModel
    nugget::T
    sill::T
    range::T
end
Spherical() = Spherical(0.0, 1.0, 10.0)

struct Exponential{T<:Real} <: VariogramModel
    nugget::T
    sill::T
    range::T
end
# Gaussian (Çan eğrisi) modeli için yapı
struct Gaussian{T<:Real} <: VariogramModel
    nugget::T
    sill::T
    range::T
end
Gaussian() = Gaussian(0.0, 1.0, 10.0)

# Matérn modeli için yapı (Düzgünlük parametresi 'v' eklenmiştir)
struct Matern{T<:Real} <: VariogramModel
    nugget::T
    sill::T
    range::T
    v::T # Smoothness (Düzgünlük) parametresi [cite: 101]
end
Matern() = Matern(0.0, 1.0, 10.0, 0.5)
Exponential() = Exponential(0.0, 1.0, 10.0)

struct ExperimentalVariogram{T<:Real}
    h::Vector{T}
    gamma::Vector{T}
    n_pairs::Vector{Int}
    lags::Tuple
    maxlag::T
end
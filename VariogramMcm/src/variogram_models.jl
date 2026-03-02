# src/models/variogram_models.jl

# Spherical (Küresel) Model Tahmini
function predict(model::Spherical, h::Real, nugget::Real, sill::Real, range::Real)
    if h == 0
        return 0.0
    elseif h <= range
        # Menzil içindeyken yükselen eğri
        return nugget + sill * (1.5 * (h / range) - 0.5 * (h / range)^3)
    else
        # Menzil aşıldığında Eşik (Sill) değerinde sabit kalmalı
        return nugget + sill
    end
end

# Exponential (Üstel) Model Tahmini
function predict(model::Exponential, h::Real, nugget::Real, sill::Real, range::Real)
    if h == 0
        return 0.0
    else
        return nugget + (sill - nugget) * (1.0 - exp(-3 * h / range))
    end
end
# src/models/variogram_models.jl

# --- Küresel (Spherical) ---
function predict(::Spherical, h, nugget, sill, range)
    h == 0 && return 0.0
    h > range && return nugget + sill
    return nugget + sill * (1.5 * (h / range) - 0.5 * (h / range)^3)
end

# --- Üstel (Exponential) ---
function predict(::Exponential, h, nugget, sill, range)
    h == 0 && return 0.0
    return nugget + sill * (1 - exp(-3 * h / range))
end

# --- Gauss (Gaussian) ---
function predict(::Gaussian, h::Real, nugget::Real, sill::Real, range::Real)
    h == 0 && return 0.0
    # Formül: nugget + sill * (1 - exp(-(h/range)^2)) [cite: 34, 94]
    return nugget + sill * (1.0 - exp(-(h / range)^2))
end

# --- Matérn ---
# Bessel fonksiyonları için SpecialFunctions gereklidir [cite: 98]
function predict(model::Matern, h::Real, nugget::Real, sill::Real, range::Real)
    h == 0 && return 0.0
    v = model.v # Düzgünlük parametresi [cite: 101]
    
    # Matérn formülü [cite: 98]
    term = (sqrt(2v) * h) / range
    if term < 1e-10 # Sayısal kararlılık için çok küçük değer kontrolü
        return nugget
    else
        # besselk ve gamma fonksiyonlarını kullanır [cite: 101]
        bessel_part = (2^(1-v) / gamma(v)) * (term^v) * besselk(v, term)
        return nugget + sill * (1.0 - bessel_part)
    end
end
# src/optimization/optimize_params.jl

# NOT: Bağımlılıklar (LsqFit, Optim) artık VariogramMcm.jl içinde tanımlıdır.

using Optim # Sadece Optim fonksiyonlarına erişim için, zaten ana modülde using edildi.

"""
    optimize_parameters(
        data::PointData, 
        model_type::Type{<:VariogramModel};
        maxlag::Real, 
        nlags::Int=20, 
        initial_h_tol::Real=0.1
    )

Deneysel variogram için optimum h-tolerans değerini bulur.
"""
function optimize_parameters(
    data::PointData{T, S}, 
    model_type::Type{<:VariogramModel};
    maxlag::Real, 
    nlags::Int=20, 
    initial_h_tol::Real=0.1
) where {T, S}

    # Amaç Fonksiyonu (Objective Function)
    # LsqFit'ten gelen rezidüel kareleri toplamını (SSE) en aza indirir.
    function objective_func(h_tol_arr)
        h_tol = h_tol_arr[1]

        # 1. Variogramı Hesapla (Verilen h_tol ile)
        exp_v = calculate_variogram(data, maxlag; nlags=nlags, h_tol=h_tol)

        # 2. Modeli Uydur (WLS)
        fitted_model = fit_variogram(exp_v, model_type)
        
        # 3. Hata Kareleri Toplamını (SSE) Hesapla
        # Bu, uydurulan modelin deneysel variograma ne kadar uyduğunu gösterir.
        h = exp_v.h
        gamma = exp_v.gamma
        
        # Teorik variogram değerlerini hesapla
        gamma_theory = [fitted_model(val) for val in h]
        
        # Hata Kareleri Toplamı (SSE)
        sse = sum((gamma_theory .- gamma) .^ 2)
        
        return sse
    end

    # 4. Optimizasyon Parametreleri
    # Sadece h_tol'ü optimize edeceğiz. [h_tol]
    initial_params = [initial_h_tol]

    # Optimizasyon aralığı (h_tol, lag adımının yarısından küçük veya eşit olmalıdır)
    lag_step = maxlag / nlags
    lower = [T(1e-6)]
    upper = [lag_step / T(2.0)] # Maksimum teorik tolerans

    # 5. Optim.jl ile Optimizasyon
    result = optimize(
        objective_func, 
        lower, 
        upper, 
        initial_params, 
        Fminbox(BFGS()), # BFGS algoritmasını kullanıyoruz
        Optim.Options(
            show_trace=false, 
            iterations=100
        )
    )

    # 6. Sonuçları Çıkar
    best_h_tol = Optim.minimizer(result)[1]
    
    return best_h_tol
end
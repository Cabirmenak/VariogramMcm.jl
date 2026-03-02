# src/optimization/fit.jl

function fit_variogram(model::M, exp_v::ExperimentalVariogram; method::Symbol = :LeastSquares) where M <: VariogramModel
    
    if method != :LeastSquares
        error("Şu anda sadece :LeastSquares yöntemi desteklenmektedir.")
    end

    p0 = [model.nugget, model.sill, model.range]
    
    function model_function(h_vals, p)
        nugget_val, sill_val, range_val = p[1], p[2], p[3]
        # HATA DÜZELTİLDİ: M() yerine doğrudan 'model' nesnesini gönderiyoruz
        return [predict(model, val, nugget_val, sill_val, range_val) for val in h_vals]
    end

    fit = curve_fit(model_function, exp_v.h, exp_v.gamma, p0)
    p_opt = coef(fit)
    
    return M(p_opt[1], p_opt[2], p_opt[3])
end
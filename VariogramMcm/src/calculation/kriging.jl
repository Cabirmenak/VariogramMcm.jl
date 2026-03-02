# src/calculation/kriging.jl
using LinearAlgebra

"""
    ordinary_kriging(data::PointData, model::VariogramModel, target_coord::Vector)
Belirlenen bir hedef nokta için Ordinary Kriging tahmini yapar[cite: 62, 123].
"""
function ordinary_kriging(data::PointData, model::VariogramModel, target_coord::Vector)
    n = length(data.values)
    
    # 1. K Matrisini (Noktalar arası semivaryans) Oluşturma
    K = zeros(n + 1, n + 1)
    for i in 1:n, j in 1:n
        h = sqrt(sum((data.coords[i,:] .- data.coords[j,:]).^2))
        K[i, j] = predict(model, h, model.nugget, model.sill, model.range)
    end
    
    # Lagrange çarpanı için 1'ler ekleniyor (Sayısal kararlılık için) 
    K[1:n, n+1] .= 1.0
    K[n+1, 1:n] .= 1.0
    K[n+1, n+1] = 0.0

    # 2. M Vektörünü (Hedef nokta ile gözlemler arası semivaryans) Oluşturma
    M = zeros(n + 1)
    for i in 1:n
        h_target = sqrt(sum((data.coords[i,:] .- target_coord).^2))
        M[i] = predict(model, h_target, model.nugget, model.sill, model.range)
    end
    M[n+1] = 1.0

    # 3. Denklem Sistemini Çöz: w = K \ M
    weights = K \ M
    
    # 4. Ağırlıklı Tahmini Hesapla
    prediction = sum(weights[1:n] .* data.values)
    
    return prediction
end
"""
    cross_validate(data::PointData, model::VariogramModel)
Leave-one-out yöntemiyle RMSE (hata) değerini hesaplar[cite: 63, 128].
"""
function cross_validate(data::PointData, model::VariogramModel)
    n = length(data.values)
    errors = Float64[]

    for i in 1:n
        # i. noktayı dışarıda bırak (LOO)
        train_indices = 1:n .!= i
        train_data = PointData(data.coords[train_indices, :], data.values[train_indices])
        
        test_coord = data.coords[i, :]
        actual_val = data.values[i]

        # Tahmin yap
        pred_val = ordinary_kriging(train_data, model, test_coord)
        push!(errors, (pred_val - actual_val)^2)
    end

    rmse = sqrt(sum(errors) / n) # [cite: 65, 129]
    return rmse
end
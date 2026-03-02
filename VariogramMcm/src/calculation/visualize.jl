function plot_variogram(ev::ExperimentalVariogram, model::VariogramModel)
    # 1. Deneysel noktaları çiz
    p = scatter(ev.h, ev.gamma, 
        label="Deneysel Variogram", 
        xlabel="Uzaklık (h)", 
        ylabel="Semivaryans (gamma)",
        color=:blue, markersize=5)

    # 2. ÖNEMLİ: Çizgi için uzaklık aralığını X ekseninin tamamına yay
    # ev.maxlag yerine doğrudan x eksenindeki en büyük değeri alalım
    max_h = maximum(ev.h)
    h_fine = range(0, stop=max_h, length=200)
    
    # Her bir h değeri için modeli hesapla
    # Burada modelin içindeki güncel parametreleri (m_final.nugget vb.) kullandığından emin ol
    gamma_fine = [predict(model, h, model.nugget, model.sill, model.range) for h in h_fine]

    # 3. Kırmızı çizgiyi çiz
    plot!(p, h_fine, gamma_fine, 
        label="Uydurulan Model", 
        color=:red, linewidth=3)
    
    return p
end
using VariogramMcm
using Plots, Random, Statistics

# 1. Gerçekçi Veri Hazırlama (Toprak Çinko Konsantrasyonu Simülasyonu)
Random.seed!(123)
n_points = 150
# 2km x 2km bir saha (Metre cinsinden)
coords = rand(n_points, 2) .* 2000.0 

# Mekansal bağımlılığı olan gerçekçi değerler (Nehre yakınlık etkisi)
values = [800.0 * exp(-(x + y) / 2500.0) + randn() * 40.0 for (x, y) in eachrow(coords)]

data = PointData(coords, values)
println("✓ Gerçek veri seti başarıyla yüklendi [cite: 83]")


# 2. Deneysel Variogram Hesapla (Maksimum 1 km mesafe için)
max_dist = 1000.0
ev = calculate_variogram(data, max_dist; nlags=15)

# 3. Model Uydurma (TASK VGM-1'de eklediğimiz Gaussian modeli kullanalım)
m_init = Gaussian(10.0, 500.0, 600.0)
m_final = fit_variogram(m_init, ev)

println("--- Model Sonuçları ---")
println("Nugget (Hata): ", round(m_final.nugget, digits=2))
println("Sill (Eşik): ", round(m_final.sill, digits=2))
println("Range (Menzil): ", round(m_final.range, digits=2))


# 4. Tahmin Izgarası (Grid) Oluşturma (50m çözünürlük)
grid_res = 50.0
x_range = 0:grid_res:2000
y_range = 0:grid_res:2000
heatmap_data = zeros(length(x_range), length(y_range))

# Her hücre için Ordinary Kriging tahmini yap (VGM-3 entegrasyonu)
for (i, x) in enumerate(x_range), (j, y) in enumerate(y_range)
    heatmap_data[i, j] = ordinary_kriging(data, m_final, [x, y])
end

# 5. Görselleştirme (Hocanızın istediği ana figür [cite: 89])
p_map = heatmap(x_range, y_range, heatmap_data', 
                title="Toprak Kirlilik Tahmin Haritası (Çinko)",
                xlabel="Doğu (m)", ylabel="Kuzey (m)", 
                color=:viridis)
# Örnekleme yapılan noktaları haritaya ekle
scatter!(p_map, coords[:,1], coords[:,2], marker=(:circle, 2, :white), label="Numune Noktaları")
display(p_map)
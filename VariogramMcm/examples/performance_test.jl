using Pkg
Pkg.activate("C:\\Users\\muham\\Desktop\\Yüksek Lisans\\Julia ile Veri Bilimi\\VariogramMcm")
using VariogramMcm
Pkg.activate("C:\\Users\\muham\\Desktop\\Yüksek Lisans\\Julia ile Veri Bilimi\\VariogramMcm")
Pkg.add("BenchmarkTools")
using BenchmarkTools
using Random

# Büyük bir veri seti simüle edelim (TASK VGM-4.1)
Random.seed!(42)
N = 5000 # Nokta sayısı
coords = rand(N, 2) .* 100.0
values = rand(N)
data = PointData(coords, values)

println("--- Performans Analizi Başlatılıyor ---")

# 1. Seri (Tek İş Parçacığı) Ölçümü
# Not: Julia'yı 1 thread ile başlatmanız gerekebilir
@benchmark calculate_variogram($data, 50.0)

# 2. Paralel (Çoklu İş Parçacığı) Ölçümü
# Not: Julia'yı 'julia -t 4' gibi çoklu thread ile başlatmalısınız [cite: 72]
@benchmark calculate_variogram($data, 50.0)

using Plots

# Örnek veriler (Sizin benchmark sonuçlarınız gelecek)
threads = [1, 2, 4, 8]
times = [10.5, 5.8, 3.2, 1.9] # Saniye cinsinden

plot(threads, times, 
    marker=:circle, 
    title="Parallel Scaling Analysis", 
    xlabel="İş Parçacığı Sayısı (Threads)", 
    ylabel="Süre (sn)",
    label="VariogramMcm Scaling")
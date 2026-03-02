println("="^60)
println("🛠️  VARIOTOGRAMMCM KURULUM DÜZELTME SCRIPT'I")
println("="^60)

using Pkg

println("1. Global environment'a geçiliyor...")
Pkg.activate()
println("   ✓ Global environment aktif")

println("\n2. Paket dizinine gidiliyor...")
cd("C:\Users\muham\JuliaProjects\VariogramMcm")
println("   ✓ Dizin: ", pwd())

println("\n3. Yeni environment oluşturuluyor...")
Pkg.activate(".")
println("   ✓ Local environment aktif")

println("\n4. Project.toml kontrol ediliyor...")
if isfile("Project.toml")
    println("   ✓ Project.toml bulundu")
    
    # Project.toml içeriğini oku
    content = read("Project.toml", String)
    println("   📄 İçerik:")
    println(content)
else
    println("   ❌ Project.toml bulunamadı!")
    return
end

println("\n5. Bağımlılıklar yükleniyor...")
try
    Pkg.instantiate()
    println("   ✅ Bağımlılıklar başarıyla yüklendi!")
catch e
    println("   ❌ Hata: ", e)
    println("\n   Alternatif yöntem deneniyor...")
    
    # Manuel olarak bağımlılıkları ekle
    println("   Manuel bağımlılık ekleniyor...")
    Pkg.add("Distributions")
    Pkg.add("StatsBase")
    Pkg.add("LinearAlgebra")
    Pkg.add("Statistics")
    Pkg.add("Random")
end

println("\n6. Paket yükleniyor...")
try
    using VariogramMcm
    println("   ✅ VariogramMcm başarıyla yüklendi!")
    
    println("\n7. Paket test ediliyor...")
    VariogramMcm.test_package()
    
    println("\n🎉 TÜM KURULUM BAŞARILI!")
    println("\nArtık paketi kullanabilirsiniz:")
    println("   using VariogramMcm")
    println("   data = SpatialData(rand(10, 2), randn(10))")
    
catch e
    println("   ❌ Hata: ", e)
    println("\n   Hata detayları:")
    println(e)
    
    println("\n🔍 Problem çözme önerileri:")
    println("   1. Julia'yı yeniden başlatın")
    println("   2. ']' tuşuna basıp 'activate .' yazın")
    println("   3. 'instantiate' yazın")
    println("   4. Backspace ile çıkıp 'using VariogramMcm' deneyin")
end

println("="^60)

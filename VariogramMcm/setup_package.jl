using UUIDs # Project.toml oluşturmak için gereklidir.

println("="^60)
println(" YENİ DİZİN OLUŞTURMA")
println("="^60)

package_name = "VariogramMcm"
# Bu dizin yolu, bu setup dosyasının çalıştığı yer olmalıdır.
base_dir = joinpath(@__DIR__, package_name)

println("Paket adı: ", package_name)
println("Dizin: ", base_dir)

# Ana dizini oluştur (Zaten varsa uyarı verir)
if !isdir(base_dir)
    mkdir(base_dir)
    println(" Ana dizin oluşturuldu")
else
    println("  Dizin zaten var")
end

# Alt dizinleri oluştur
subdirs = [
    "src",
    "src/core",
    "src/models",
    "src/calculation",
    "test",
    "examples"
]

for dir in subdirs
    full_path = joinpath(base_dir, dir)
    if !isdir(full_path)
        mkpath(full_path)
        println("  ✓ ", dir)
    end
end

println("\nDizin yapısı hazır!")
println("="^60)
###########################################################################################################################################
println("="^60)
println(" ADIM 1.1: Project.toml OLUŞTURULUYOR")
println("="^60)

# Kök dizin olarak, paket klasörünü kullanıyoruz.
project_file = joinpath(base_dir, "Project.toml") 

# UUID oluştur
package_uuid = string(uuid4())

# Project.toml içeriği
project_content = """name = "VariogramMcm"
uuid = "$package_uuid"
authors = ["Muhammed Cabir MENAK <muhammedcabirmenak@gmail.com>"]
version = "0.1.0"

[deps]
LinearAlgebra = "37e2e46d-f89d-539d-b4ee-838fcccc9c8e"
Statistics = "10745b16-79ce-11e8-11f9-7d13ad32a3b2"
Distances = "b4f34e82-20c2-5953-88eb-71172a245580" # <-- Eklenenler
LsqFit = "2fda8390-e549-5f21-995f-36528731c26b"    # <-- Eklenenler
Optim = "429524aa-7788-59c4-9542-2e710280f9d4"     # <-- Eklenenler
Test = "8dfed614-e22c-5e08-85e1-65c5234f0b40"

[compat]
julia = "1.6"

[extras]
Plots = "91a5bcdd-55d7-5caf-9e0b-520d859cae80"
Test = "8dfed614-e22c-5e08-85e1-65c5234f0b40"

[targets]
test = ["Test", "Plots"]
"""

# Dosyayı oluştur
open(project_file, "w") do f
    write(f, project_content)
end

println(" Project.toml oluşturuldu!")
println("  Paket: VariogramMcm")
println("  UUID: ", package_uuid)
println("  Yol: ", project_file)

# Kontrol
if isfile(project_file)
    println("  ✓ Dosya var, boyut: ", filesize(project_file), " bytes")
else
    println("  ✗ Dosya oluşturulamadı!")
end

println("="^60)
###########################################################################################################################################
println("📄 ADIM 1.3: LICENSE DOSYASI OLUŞTURULUYOR")
license_file = joinpath(base_dir, "LICENSE")

license_content = """MIT License

Copyright (c) 2024 Muhammed Cabir MENAK

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE."""

open(license_file, "w") do f
    write(f, license_content)
end

println("✅ LICENSE dosyası oluşturuldu!")
println("  Yol: ", license_file)
println("="^90)
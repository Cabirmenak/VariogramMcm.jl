# src/calculation/compute.jl

"""
    _semivariance_pair(z1, z2)
İki nokta arasındaki semivaryansı hesaplar.
"""
@inline function _semivariance_pair(z1::T, z2::T) where T<:Real
    return 0.5 * (z1 - z2)^2
end

function calculate_variogram(
    data::PointData{T, S},
    maxlag::Real; 
    nlags::Int=20, 
    h_tol::Union{Real, Nothing}=nothing,
    azimuth::Real=0.0,        # YENİ: Derece cinsinden yön (0=Kuzey, 90=Doğu) [cite: 50]
    atol::Real=90.0,          # YENİ: Açısal tolerans (90 = her yönü kapsar/izotropik) [cite: 111]
    distance_metric::Distances.SemiMetric=Euclidean()
) where {T, S}
    
    N = size(data.coords, 1)
    lag_step = maxlag / nlags 
    
    if isnothing(h_tol)
        h_tol = lag_step / 2.0 
    end

    # Thread-safe Toplayıcılar
    nthreads = Threads.nthreads()
    gamma_sums_thread = [zeros(nlags) for _ in 1:nthreads]
    counts_thread = [zeros(Int, nlags) for _ in 1:nthreads]
    
    # Paralel Brute-Force Hesaplama (O(N²)) [cite: 9, 75]
    @threads for i in 1:N
        threadid = Threads.threadid()
        current_gamma_sums = gamma_sums_thread[threadid]
        current_counts = counts_thread[threadid]

        @inbounds for j in (i + 1):N
            coord1 = view(data.coords, i, :)
            coord2 = view(data.coords, j, :)
            
# 1. Mesafe hesapla
h = evaluate(distance_metric, coord1, coord2)

# 2. Açı kontrolü (Anizotropi filtresi)
if h > 0 && atol < 90.0
    dx = coord2[1] - coord1[1]
    dy = coord2[2] - coord1[2]
    
    # İki nokta arasındaki açıyı bul (dereceye çevir)
    point_angle = rad2deg(atan(dy, dx))
    
    # Açıyı azimuth'a göre normalize et (farkı bul)
    angle_diff = abs(point_angle - azimuth)
    if angle_diff > 180; angle_diff = 360 - angle_diff; end
    
    # Eğer açı tolerans dışındaysa bu çifti hesaplamaya katma
    if angle_diff > atol
        continue
    end
end

            # 3. Lag Binning
            if h <= maxlag
                idx = Int(floor(h / lag_step)) + 1
                
                if idx <= nlags && abs(h - ((idx - 0.5) * lag_step)) <= h_tol
                    z1 = data.values[i]
                    z2 = data.values[j]

                    current_gamma_sums[idx] += _semivariance_pair(z1, z2)
                    current_counts[idx] += 1
                end
            end
        end
    end
    
    # İş Parçacığı Toplayıcılarını Birleştir
    gamma_sums = sum(gamma_sums_thread)
    counts = sum(counts_thread)

    # Sonuçları Hesapla
    gamma = zeros(T, nlags)
    avg_h = zeros(T, nlags) 
    
    for k in 1:nlags
        if counts[k] > 0
            gamma[k] = gamma_sums[k] / counts[k]
            avg_h[k] = (k - 0.5) * lag_step 
        end
    end
    
    valid_indices = findall(counts .> 0)
    
    return ExperimentalVariogram(
        avg_h[valid_indices],
        gamma[valid_indices],
        counts[valid_indices],
        (0.0, 0.0, 0.0), 
        T(h_tol)
    )
end
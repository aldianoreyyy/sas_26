# CORRECT IMAGE MAPPING
# Mapping gambar yang BENAR sesuai nama barang

Write-Host "🔄 Mapping images correctly..." -ForegroundColor Cyan
Write-Host ""

# Clear existing processed images
Remove-Item "backend/assets/images/equipment/*" -Force -ErrorAction SilentlyContinue

# MAPPING YANG BENAR:
# Berdasarkan visual content dari screenshot:

$mappings = @{
    # TENDA - Gambar camping/tenda
    "temp_camping_site.png" = @(
        "tenda_dome.jpg",           # ID 1 - Tenda Dome (camping site dengan tenda)
        "tenda_tunnel.jpg",         # ID 2 - Tenda Tunnel (use same, placeholder)
        "tenda_ultralight.jpg"      # ID 3 - Tenda Ultralight (use same, placeholder)
    )
    "temp_camping_site2.png" = @(
        "tenda_family.jpg",         # ID 4 - Tenda Family (camping site alternative)
        "tenda_hexagonal.jpg"       # ID 20 - Tenda Hexagonal
    )
    "temp_night_stars.png" = @(
        "tenda_popup.jpg"           # ID 21 - Tenda Pop-up (malam bintang, cocok untuk pop-up)
    )
    
    # SLEEPING BAG - Gambar karakter/adventure
    "temp_sleeping_bag_kids.png" = @(
        "sleeping_bag_kids.jpg"     # ID 22 - Sleeping Bag Kids Karakter (gambar karakter lucu)
    )
    "temp_waterfall.png" = @(
        "sleeping_bag_extreme.jpg", # ID 23 - Sleeping Bag Extreme (adventure/air terjun)
        "sleeping_bag_mummy.jpg"    # ID 5 - Sleeping Bag Mummy (use waterfall, placeholder)
    )
    "temp_camping_site.png" = @(
        "sleeping_bag_rectangular.jpg", # ID 6 - placeholder
        "sleeping_bag_double.jpg"       # ID 7 - placeholder
    )
    
    # ALAT MASAK - Gambar peralatan masak
    "temp_grill_bbq.png" = @(
        "grill_bbq.jpg",            # ID 24 - Portable Grill BBQ (gambar grill merah)
        "kompor_gas.jpg",           # ID 8 - Kompor Gas (use grill, placeholder)
        "kompor_alcohol.jpg"        # ID 10 - Kompor Alcohol (use grill, placeholder)
    )
    "temp_french_press.png" = @(
        "french_press.jpg",         # ID 25 - French Press (gambar french press)
        "cooking_set.jpg",          # ID 9 - Cooking Set (use french press, placeholder)
        "dutch_oven.jpg"            # ID 11 - Dutch Oven (use french press, placeholder)
    )
    
    # PENERANGAN - Use camping/night images
    "temp_night_stars.png" = @(
        "headlamp.jpg",             # ID 12 - Headlamp
        "lantern.jpg",              # ID 13 - Lantern
        "string_light.jpg"          # ID 15 - String Light
    )
    "temp_camping_site.png" = @(
        "senter.jpg",               # ID 14 - Senter
        "powerbank_solar.jpg",      # ID 26 - Power Bank Solar
        "emergency_flare.jpg"       # ID 27 - Emergency Flare
    )
    
    # CARRIER - Use adventure/camping images  
    "temp_waterfall.png" = @(
        "carrier_60l.jpg",          # ID 16 - Carrier 60L
        "carrier_80l.jpg",          # ID 17 - Carrier 80L
        "carrier_ultralight.jpg"    # ID 19 - Carrier Ultralight
    )
    "temp_camping_site2.png" = @(
        "daypack.jpg",              # ID 18 - Daypack
        "carrier_women.jpg",        # ID 28 - Carrier Women
        "carrier_toddler.jpg"       # ID 29 - Carrier Toddler
    )
}

# Process each source image
foreach ($source in $mappings.Keys) {
    $sourcePath = "assets/images/$source"
    
    if (Test-Path $sourcePath) {
        foreach ($target in $mappings[$source]) {
            $targetPath = "backend/assets/images/equipment/$target"
            Copy-Item $sourcePath $targetPath -Force
            Write-Host "  ✅ Created: $target (from $source)" -ForegroundColor Green
        }
    }
}

Write-Host ""
Write-Host "📊 Total images created:" -ForegroundColor Cyan
(Get-ChildItem "backend/assets/images/equipment" | Measure-Object).Count

Write-Host ""
Write-Host "🎨 Next: Run process-images.js to crop to square (prevent gepeng)" -ForegroundColor Yellow

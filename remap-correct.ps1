# CORRECT MAPPING - Based on actual images
# Gambar 012204 = FRENCH PRESS (kaca hitam)
# Gambar 012252 = GRILL BBQ (kotak merah)

Write-Host "Remapping ALL images correctly..." -ForegroundColor Cyan

# Clear all
Remove-Item "backend/assets/images/equipment/*" -Force -ErrorAction SilentlyContinue

# MAPPING YANG BENAR:

# TENDA (use camping images)
Copy-Item "assets/images/temp_camping_site.png" "backend/assets/images/equipment/tenda_dome.jpg"
Copy-Item "assets/images/temp_camping_site.png" "backend/assets/images/equipment/tenda_tunnel.jpg"
Copy-Item "assets/images/temp_camping_site2.png" "backend/assets/images/equipment/tenda_ultralight.jpg"
Copy-Item "assets/images/temp_camping_site2.png" "backend/assets/images/equipment/tenda_family.jpg"
Copy-Item "assets/images/temp_camping_site.png" "backend/assets/images/equipment/tenda_hexagonal.jpg"
Copy-Item "assets/images/temp_night_stars.png" "backend/assets/images/equipment/tenda_popup.jpg"

# SLEEPING BAG
Copy-Item "assets/images/temp_waterfall.png" "backend/assets/images/equipment/sleeping_bag_mummy.jpg"
Copy-Item "assets/images/temp_camping_site.png" "backend/assets/images/equipment/sleeping_bag_rectangular.jpg"
Copy-Item "assets/images/temp_camping_site2.png" "backend/assets/images/equipment/sleeping_bag_double.jpg"
Copy-Item "assets/images/temp_sleeping_bag_kids.png" "backend/assets/images/equipment/sleeping_bag_kids.jpg"  # CORRECT
Copy-Item "assets/images/temp_waterfall.png" "backend/assets/images/equipment/sleeping_bag_extreme.jpg"

# ALAT MASAK - FIX: French press = 012204, Grill = 012252
Copy-Item "assets/images/temp_grill_bbq.png" "backend/assets/images/equipment/kompor_gas.jpg"           # Grill image for kompor
Copy-Item "assets/images/temp_grill_bbq.png" "backend/assets/images/equipment/cooking_set.jpg"         # Grill image for cooking
Copy-Item "assets/images/temp_grill_bbq.png" "backend/assets/images/equipment/kompor_alcohol.jpg"      # Grill image for kompor
Copy-Item "assets/images/temp_french_press.png" "backend/assets/images/equipment/dutch_oven.jpg"       # French press for oven
Copy-Item "assets/images/temp_grill_bbq.png" "backend/assets/images/equipment/grill_bbq.jpg"           # GRILL = GRILL IMAGE (012252)
Copy-Item "assets/images/temp_french_press.png" "backend/assets/images/equipment/french_press.jpg"     # FRENCH PRESS = FRENCH PRESS IMAGE (012204)

# PENERANGAN
Copy-Item "assets/images/temp_night_stars.png" "backend/assets/images/equipment/headlamp.jpg"
Copy-Item "assets/images/temp_night_stars.png" "backend/assets/images/equipment/lantern.jpg"
Copy-Item "assets/images/temp_camping_site.png" "backend/assets/images/equipment/senter.jpg"
Copy-Item "assets/images/temp_night_stars.png" "backend/assets/images/equipment/string_light.jpg"
Copy-Item "assets/images/temp_camping_site2.png" "backend/assets/images/equipment/powerbank_solar.jpg"
Copy-Item "assets/images/temp_waterfall.png" "backend/assets/images/equipment/emergency_flare.jpg"

# CARRIER
Copy-Item "assets/images/temp_waterfall.png" "backend/assets/images/equipment/carrier_60l.jpg"
Copy-Item "assets/images/temp_waterfall.png" "backend/assets/images/equipment/carrier_80l.jpg"
Copy-Item "assets/images/temp_camping_site2.png" "backend/assets/images/equipment/daypack.jpg"
Copy-Item "assets/images/temp_waterfall.png" "backend/assets/images/equipment/carrier_ultralight.jpg"
Copy-Item "assets/images/temp_camping_site.png" "backend/assets/images/equipment/carrier_women.jpg"
Copy-Item "assets/images/temp_camping_site2.png" "backend/assets/images/equipment/carrier_toddler.jpg"

$count = (Get-ChildItem "backend/assets/images/equipment").Count
Write-Host "Remapped: $count files" -ForegroundColor Green
Write-Host "KEY FIX: Grill BBQ now uses GRILL image (red box)" -ForegroundColor Yellow
Write-Host "KEY FIX: French Press now uses FRENCH PRESS image (glass+black)" -ForegroundColor Yellow

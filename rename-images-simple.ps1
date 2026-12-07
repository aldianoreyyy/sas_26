# Rename images to clean format
$baseDir = "assets/images"

Rename-Item "$baseDir/Cuplikan layar 2026-12-07 011747.png" -NewName "tenda_dome.png" -ErrorAction SilentlyContinue
Rename-Item "$baseDir/Cuplikan layar 2026-12-07 011859.png" -NewName "night_stars.png" -ErrorAction SilentlyContinue
Rename-Item "$baseDir/Cuplikan layar 2026-12-07 011958.png" -NewName "sleeping_bag_winter.png" -ErrorAction SilentlyContinue
Rename-Item "$baseDir/Cuplikan layar 2026-12-07 012121.png" -NewName "sleeping_bag_kids.png" -ErrorAction SilentlyContinue
Rename-Item "$baseDir/Cuplikan layar 2026-12-07 012204.png" -NewName "french_press.png" -ErrorAction SilentlyContinue
Rename-Item "$baseDir/Cuplikan layar 2026-12-07 012252.png" -NewName "grill_bbq.png" -ErrorAction SilentlyContinue
Rename-Item "$baseDir/Cuplikan layar 2026-12-07 012323.png" -NewName "waterfall.png" -ErrorAction SilentlyContinue
Rename-Item "$baseDir/image copy 10.png" -NewName "powerbank_solar.png" -ErrorAction SilentlyContinue
Rename-Item "$baseDir/image copy 11.png" -NewName "flashlight_red.png" -ErrorAction SilentlyContinue
Rename-Item "$baseDir/image copy 12.png" -NewName "headlamp.png" -ErrorAction SilentlyContinue
Rename-Item "$baseDir/image copy 13.png" -NewName "lantern_led.png" -ErrorAction SilentlyContinue
Rename-Item "$baseDir/image copy 14.png" -NewName "senter_tactical.png" -ErrorAction SilentlyContinue
Rename-Item "$baseDir/image copy 15.png" -NewName "string_light_solar.png" -ErrorAction SilentlyContinue
Rename-Item "$baseDir/image copy 16.png" -NewName "sleeping_bag_mummy.png" -ErrorAction SilentlyContinue
Rename-Item "$baseDir/image copy 17.png" -NewName "sleeping_bag_open.png" -ErrorAction SilentlyContinue
Rename-Item "$baseDir/image copy 18.png" -NewName "sleeping_bag_rectangular.png" -ErrorAction SilentlyContinue
Rename-Item "$baseDir/image copy 19.png" -NewName "tenda_yellow.png" -ErrorAction SilentlyContinue
Rename-Item "$baseDir/image copy 2.png" -NewName "kompor_silver.png" -ErrorAction SilentlyContinue
Rename-Item "$baseDir/image copy 20.png" -NewName "tenda_tunnel.png" -ErrorAction SilentlyContinue
Rename-Item "$baseDir/image copy 21.png" -NewName "tenda_orange.png" -ErrorAction SilentlyContinue
Rename-Item "$baseDir/image copy 22.png" -NewName "tenda_keluarga.png" -ErrorAction SilentlyContinue
Rename-Item "$baseDir/image copy 3.png" -NewName "dutch_oven.png" -ErrorAction SilentlyContinue
Rename-Item "$baseDir/image copy 4.png" -NewName "carrier_maroon.png" -ErrorAction SilentlyContinue
Rename-Item "$baseDir/image copy 5.png" -NewName "carrier_baby.png" -ErrorAction SilentlyContinue
Rename-Item "$baseDir/image copy 6.png" -NewName "carrier_red.png" -ErrorAction SilentlyContinue
Rename-Item "$baseDir/image copy 7.png" -NewName "carrier_large_red.png" -ErrorAction SilentlyContinue
Rename-Item "$baseDir/image copy 8.png" -NewName "daypack_blue.png" -ErrorAction SilentlyContinue
Rename-Item "$baseDir/image copy 9.png" -NewName "dry_bag_black.png" -ErrorAction SilentlyContinue
Rename-Item "$baseDir/image copy.png" -NewName "cookware_set.png" -ErrorAction SilentlyContinue
Rename-Item "$baseDir/image.png" -NewName "kompor_portable.png" -ErrorAction SilentlyContinue
Rename-Item "$baseDir/temp_camping_site.png" -NewName "camping_site.png" -ErrorAction SilentlyContinue
Rename-Item "$baseDir/temp_camping_site2.png" -NewName "tenda_bivvy.png" -ErrorAction SilentlyContinue

Write-Host "Done renaming images"
Get-ChildItem $baseDir -File | Select-Object Name

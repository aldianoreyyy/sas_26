# Rename all images to clean format without spaces
$baseDir = "assets/images"

# Mapping old names to new clean names
$renameMap = @{
    'Cuplikan layar 2026-12-07 011747.png' = 'tenda_dome.png'
    'Cuplikan layar 2026-12-07 011859.png' = 'night_stars.png'
    'Cuplikan layar 2026-12-07 011958.png' = 'sleeping_bag_winter.png'
    'Cuplikan layar 2026-12-07 012121.png' = 'sleeping_bag_kids.png'
    'Cuplikan layar 2026-12-07 012204.png' = 'french_press.png'
    'Cuplikan layar 2026-12-07 012252.png' = 'grill_bbq.png'
    'Cuplikan layar 2026-12-07 012323.png' = 'waterfall.png'
    'image copy 10.png' = 'powerbank_solar.png'
    'image copy 11.png' = 'flashlight_red.png'
    'image copy 12.png' = 'headlamp.png'
    'image copy 13.png' = 'lantern_led.png'
    'image copy 14.png' = 'senter_tactical.png'
    'image copy 15.png' = 'string_light_solar.png'
    'image copy 16.png' = 'sleeping_bag_mummy.png'
    'image copy 17.png' = 'sleeping_bag_open.png'
    'image copy 18.png' = 'sleeping_bag_rectangular.png'
    'image copy 19.png' = 'tenda_yellow.png'
    'image copy 2.png' = 'kompor_silver.png'
    'image copy 20.png' = 'tenda_tunnel.png'
    'image copy 21.png' = 'tenda_orange.png'
    'image copy 22.png' = 'tenda_keluarga.png'
    'image copy 3.png' = 'dutch_oven.png'
    'image copy 4.png' = 'carrier_maroon.png'
    'image copy 5.png' = 'carrier_baby.png'
    'image copy 6.png' = 'carrier_red.png'
    'image copy 7.png' = 'carrier_large_red.png'
    'image copy 8.png' = 'daypack_blue.png'
    'image copy 9.png' = 'dry_bag_black.png'
    'image copy.png' = 'cookware_set.png'
    'image.png' = 'kompor_portable.png'
    'temp_camping_site.png' = 'camping_site.png'
    'temp_camping_site2.png' = 'tenda_bivvy.png'
    'temp_french_press.png' = 'temp_french_press.png'
    'temp_grill_bbq.png' = 'temp_grill_bbq.png'
    'temp_night_stars.png' = 'temp_night_stars.png'
    'temp_sleeping_bag_kids.png' = 'temp_sleeping_bag_kids.png'
    'temp_waterfall.png' = 'temp_waterfall.png'
}

Write-Host "🔄 Renaming images to clean format..." -ForegroundColor Cyan
Write-Host ""

foreach ($oldName in $renameMap.Keys) {
    $newName = $renameMap[$oldName]
    $oldPath = Join-Path $baseDir $oldName
    $newPath = Join-Path $baseDir $newName
    
    if (Test-Path $oldPath) {
        Rename-Item -Path $oldPath -NewName $newName -Force
        Write-Host "✓ $oldName → $newName" -ForegroundColor Green
    } else {
        Write-Host "✗ File not found: $oldName" -ForegroundColor Yellow
    }
}

Write-Host ""
Write-Host "✅ All images renamed successfully!" -ForegroundColor Green
Write-Host ""
Write-Host "📋 Current files in assets/images/:" -ForegroundColor Cyan
Get-ChildItem $baseDir -File | Select-Object Name | Format-Table -AutoSize

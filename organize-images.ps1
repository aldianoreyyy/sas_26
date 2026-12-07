# Organize uploaded images to proper names based on content

# Mapping berdasarkan analisis visual:
# 011747.png - Tenda di gunung (437 KB) → tenda_hexagonal.png
# 011859.png - Tenda malam bintang (575 KB) → tenda_popup.png
# 011958.png - Duplicate dari 011747 (437 KB) → tenda_ultralight.png (cadangan)
# 012121.png - Sleeping bag/anjing (293 KB) → sleeping_bag_kids.png
# 012204.png - French press (190 KB) → french_press.png
# 012252.png - Grill BBQ (195 KB) → grill_bbq.png
# 012323.png - Air terjun (302 KB) → sleeping_bag_extreme.png

$mappings = @(
    @{Source="Cuplikan layar 2026-12-07 011747.png"; Target="tenda_hexagonal.jpg"; ID=20},
    @{Source="Cuplikan layar 2026-12-07 011859.png"; Target="tenda_popup.jpg"; ID=21},
    @{Source="Cuplikan layar 2026-12-07 011958.png"; Target="tenda_dome.jpg"; ID=1},
    @{Source="Cuplikan layar 2026-12-07 012121.png"; Target="sleeping_bag_kids.jpg"; ID=22},
    @{Source="Cuplikan layar 2026-12-07 012204.png"; Target="french_press.jpg"; ID=25},
    @{Source="Cuplikan layar 2026-12-07 012252.png"; Target="grill_bbq.jpg"; ID=24},
    @{Source="Cuplikan layar 2026-12-07 012323.png"; Target="sleeping_bag_extreme.jpg"; ID=23}
)

Write-Host "🔄 Organizing images..." -ForegroundColor Cyan
Write-Host ""

foreach ($map in $mappings) {
    $sourcePath = "assets/images/$($map.Source)"
    $targetPath = "backend/assets/images/equipment/$($map.Target)"
    
    if (Test-Path $sourcePath) {
        Copy-Item -Path $sourcePath -Destination $targetPath -Force
        Write-Host "✅ ID $($map.ID): $($map.Target)" -ForegroundColor Green
    } else {
        Write-Host "❌ Not found: $($map.Source)" -ForegroundColor Red
    }
}

Write-Host ""
Write-Host "📂 Images copied to: backend/assets/images/equipment/" -ForegroundColor Yellow
Write-Host ""
Write-Host "📋 Summary:" -ForegroundColor Cyan
Get-ChildItem -Path "backend/assets/images/equipment" | Select-Object Name | Format-Table -AutoSize

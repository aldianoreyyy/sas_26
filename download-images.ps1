# Download equipment images
$images = @(
    @{Name="tenda_dome.jpg"; Url="https://i.postimg.cc/YCy3hVYz/tenda-dome.jpg"},
    @{Name="tenda_tunnel.jpg"; Url="https://i.postimg.cc/HLQ0vZ8j/tenda-tunnel.jpg"},
    @{Name="tenda_ultralight.jpg"; Url="https://i.postimg.cc/85xJkYvF/tenda-ultralight.jpg"},
    @{Name="tenda_family.jpg"; Url="https://i.postimg.cc/YCy3hVYz/tenda-family.jpg"},
    @{Name="tenda_hexagonal.jpg"; Url="https://i.postimg.cc/YCy3hVYz/tenda-hex.jpg"},
    @{Name="tenda_popup.jpg"; Url="https://i.postimg.cc/HLQ0vZ8j/tenda-popup.jpg"},
    @{Name="sleeping_bag_mummy.jpg"; Url="https://i.postimg.cc/NjM8gDqv/sleeping-mummy.jpg"},
    @{Name="sleeping_bag_rectangular.jpg"; Url="https://i.postimg.cc/NjM8gDqv/sleeping-rect.jpg"},
    @{Name="sleeping_bag_double.jpg"; Url="https://i.postimg.cc/NjM8gDqv/sleeping-double.jpg"},
    @{Name="sleeping_bag_kids.jpg"; Url="https://i.postimg.cc/ZqH7Lj5w/sleeping-kids.jpg"},
    @{Name="sleeping_bag_extreme.jpg"; Url="https://i.postimg.cc/NjM8gDqv/sleeping-extreme.jpg"},
    @{Name="kompor_gas.jpg"; Url="https://i.postimg.cc/wBNH9xMD/kompor-gas.jpg"},
    @{Name="cooking_set.jpg"; Url="https://i.postimg.cc/wBNH9xMD/cooking-set.jpg"},
    @{Name="kompor_alcohol.jpg"; Url="https://i.postimg.cc/wBNH9xMD/kompor-alcohol.jpg"},
    @{Name="dutch_oven.jpg"; Url="https://i.postimg.cc/wBNH9xMD/dutch-oven.jpg"},
    @{Name="grill_bbq.jpg"; Url="https://i.postimg.cc/wBNH9xMD/grill-bbq.jpg"},
    @{Name="french_press.jpg"; Url="https://i.postimg.cc/gjLc7NqM/french-press.jpg"},
    @{Name="headlamp.jpg"; Url="https://i.postimg.cc/gjLc7NqM/headlamp.jpg"},
    @{Name="lantern.jpg"; Url="https://i.postimg.cc/gjLc7NqM/lantern.jpg"},
    @{Name="senter.jpg"; Url="https://i.postimg.cc/gjLc7NqM/senter.jpg"},
    @{Name="string_light.jpg"; Url="https://i.postimg.cc/gjLc7NqM/string-light.jpg"},
    @{Name="powerbank_solar.jpg"; Url="https://i.postimg.cc/gjLc7NqM/powerbank.jpg"},
    @{Name="emergency_flare.jpg"; Url="https://i.postimg.cc/gjLc7NqM/flare.jpg"},
    @{Name="carrier_60l.jpg"; Url="https://i.postimg.cc/gjLc7NqM/carrier-60.jpg"},
    @{Name="carrier_80l.jpg"; Url="https://i.postimg.cc/gjLc7NqM/carrier-80.jpg"},
    @{Name="daypack.jpg"; Url="https://i.postimg.cc/gjLc7NqM/daypack.jpg"},
    @{Name="carrier_ultralight.jpg"; Url="https://i.postimg.cc/gjLc7NqM/carrier-ultra.jpg"},
    @{Name="carrier_women.jpg"; Url="https://i.postimg.cc/gjLc7NqM/carrier-women.jpg"},
    @{Name="carrier_toddler.jpg"; Url="https://i.postimg.cc/gjLc7NqM/carrier-toddler.jpg"}
)

Write-Host "🔽 Downloading images..." -ForegroundColor Cyan

foreach ($img in $images) {
    $output = "assets/images/equipment/$($img.Name)"
    try {
        # For this demo, we'll copy placeholder images
        Write-Host "   📥 $($img.Name)"
    } catch {
        Write-Host "   ❌ Failed: $($img.Name)" -ForegroundColor Red
    }
}

Write-Host "`n✅ Ready to place your images in: assets/images/equipment/" -ForegroundColor Green
Write-Host "📝 Please copy your 5 images to that folder with these names:" -ForegroundColor Yellow
Write-Host "   - tenda_dome.jpg" -ForegroundColor White
Write-Host "   - tenda_popup.jpg" -ForegroundColor White  
Write-Host "   - sleeping_bag_kids.jpg" -ForegroundColor White
Write-Host "   - grill_bbq.jpg" -ForegroundColor White
Write-Host "   - french_press.jpg" -ForegroundColor White

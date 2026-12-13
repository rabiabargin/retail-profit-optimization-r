library(dplyr)

# 1. Mağazanın Temel Ürünleri, Stok Adetleri ve İndirimsiz Fiyat/Kâr Yapısı
store_products <- tibble(
  Product          = c("Sweater (Kazak)", "T-Shirt (Tişört)", "Jeans (Kot Pantolon)", 
                       "Coat (Kaban)", "Shirt (Gömlek)", "Dress (Elbise)"),
  Stock_Quantity   = c(450, 800, 350, 200, 500, 300),  # Elimizdeki mevcut stok adedi
  Unit_Cost        = c(320, 140, 410, 850, 260, 480),  # 1 adet ürünün üretim/alış maliyeti (₺)
  List_Price       = c(650, 320, 850, 1750, 550, 980), # İndirimsiz etiket satış fiyatı (₺)
  Full_Price_Sales = c(210, 420, 160, 85, 240, 130)    # İndirimsiz fiyattan satılan adet
) %>%
  mutate(
    Unit_Profit_No_Disc  = List_Price - Unit_Cost,                   # 1 üründen gelen indirimsiz kâr (₺)
    Total_Profit_No_Disc = Full_Price_Sales * Unit_Profit_No_Disc,   # İndirimsiz satıştan gelen toplam kâr (₺)
    Remaining_Stock      = Stock_Quantity - Full_Price_Sales         # İndirim sezonuna kalan stok adedi
  )

print(store_products)

# İndirimsiz dönemin net kâr ve kalan stok özetini ekrana sığdırarak gösterme
store_products %>%
  select(Product, Full_Price_Sales, Unit_Profit_No_Disc, Total_Profit_No_Disc, Remaining_Stock) %>%
  print()

library(tidyr)

# 2. Kalan stoklara %0'dan %60'a kadar %5 aralıklarla indirim uygulama senaryosu
discount_scenarios <- store_products %>%
  crossing(Discount_Rate = seq(0, 0.60, by = 0.05)) %>%
  mutate(
    # İndirimli yeni satış fiyatı
    Discounted_Price = round(List_Price * (1 - Discount_Rate), 1),
    
    # İndirim oranına göre kalan stoğun erime oranı (0% iken %10, 60% iken %100 erime)
    Sell_Through_Rate = pmin(1, round(0.10 + (Discount_Rate * 1.5), 3)),
    
    # İndirim kampanyasında satılan adet (kalan stok üzerinden)
    Discounted_Units_Sold = round(Remaining_Stock * Sell_Through_Rate),
    
    # İndirimli 1 üründen elde edilen birim kâr veya zarar
    Discounted_Unit_Profit = Discounted_Price - Unit_Cost,
    
    # İndirim kampanyasından gelen net kâr/zarar
    Campaign_Profit = round(Discounted_Units_Sold * Discounted_Unit_Profit, 0),
    
    # Sezon sonu toplam kâr (İndirimsiz kâr + İndirim kampanyası kârı)
    Grand_Total_Profit = Total_Profit_No_Disc + Campaign_Profit
  )

# Kazak (Sweater) için %0'dan %60'a tüm %5'lik adımları görelim
discount_scenarios %>%
  filter(Product == "Sweater (Kazak)") %>%
  select(Product, Discount_Rate, Discounted_Price, Discounted_Units_Sold, Discounted_Unit_Profit, Campaign_Profit) %>%
  print(n = 15)
options(pillar.sigfig = 6)

discount_scenarios %>%
  filter(Product == "Sweater (Kazak)") %>%
  select(Rate = Discount_Rate, Sold = Discounted_Units_Sold, Unit_Profit = Discounted_Unit_Profit, Total_Profit = Campaign_Profit) %>%
  print(n = 15)
library(ggplot2)

# 3. Her bir ürün için maksimum toplam kârı veren ideal (optimal) indirim oranını bulma
optimal_discounts <- discount_scenarios %>%
  group_by(Product) %>%
  slice_max(Campaign_Profit, n = 1, with_ties = FALSE) %>%
  select(
    Product,
    Optimal_Discount = Discount_Rate,
    Optimal_Price = Discounted_Price,
    Units_Sold = Discounted_Units_Sold,
    Max_Campaign_Profit = Campaign_Profit,
    Grand_Total_Profit
  )

print(optimal_discounts)

# 4. Tüm ürünlerin İndirim Oranına göre Kâr Maksimizasyonu Eğrisi (İngilizce Portföy Grafiği)
ggplot(discount_scenarios, aes(x = Discount_Rate * 100, y = Campaign_Profit, color = Product)) +
  geom_line(linewidth = 1.1) +
  geom_point(size = 2.2) +
  geom_point(data = optimal_discounts, aes(x = Optimal_Discount * 100, y = Max_Campaign_Profit), 
             size = 4.5, shape = 18) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "red", linewidth = 0.8) +
  scale_x_continuous(breaks = seq(0, 60, by = 5)) +
  labs(
    title = "Retail Profit Optimization Curve by Product Category",
    subtitle = "Campaign Profit vs. Discount Rate (Diamonds = Profit-Maximizing Optimal Points)",
    x = "Discount Rate (%)",
    y = "Net Campaign Profit (TRY)",
    color = "Product Category"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    plot.title = element_text(face = "bold"),
    legend.position = "bottom"
  )
# 4. Her ürün için ayrı kutucukta (Facet Grid) kristal netliğinde Kâr Maksimizasyonu Eğrisi
ggplot(discount_scenarios, aes(x = Discount_Rate * 100, y = Campaign_Profit, color = Product)) +
  geom_line(linewidth = 1.1, show.legend = FALSE) +
  geom_point(size = 1.8, show.legend = FALSE) +
  
  # Siyah çerçeveli elmas tepe noktası
  geom_point(
    data = optimal_discounts,
    aes(x = Optimal_Discount * 100, y = Max_Campaign_Profit, fill = Product),
    size = 4, shape = 23, color = "black", stroke = 1.1, show.legend = FALSE
  ) +
  
  # Her kutunun kendi tepe noktası etiketi (üst üste binme sıfır)
  geom_text(
    data = optimal_discounts,
    aes(
      x = Optimal_Discount * 100,
      y = Max_Campaign_Profit,
      label = paste0(Optimal_Discount * 100, "% | ", format(Max_Campaign_Profit, big.mark = ","), " TRY")
    ),
    vjust = -1.1, size = 3.3, fontface = "bold", color = "black"
  ) +
  
  geom_hline(yintercept = 0, linetype = "dashed", color = "red", linewidth = 0.7) +
  facet_wrap(~ Product, ncol = 3) +
  scale_x_continuous(breaks = seq(0, 60, by = 10)) +
  scale_y_continuous(expand = expansion(mult = c(0.08, 0.22))) +
  labs(
    title = "Retail Profit Optimization Curves by Product Category",
    subtitle = "Net Campaign Profit Across Discount Rates (Diamonds Indicate Profit-Maximizing Points)",
    x = "Discount Rate (%)",
    y = "Net Campaign Profit (TRY)"
  ) +
  theme_bw(base_size = 11) +
  theme(
    plot.title = element_text(face = "bold", size = 13),
    strip.text = element_text(face = "bold", size = 10),
    strip.background = element_rect(fill = "#F0F4F8")
  )

# 5. Pazarlama Kampanyası Simülasyonu: "Winter Combo" (Kaban + Kazak İkili Paketi)
# Kaban (%25 optimal) ve Kazak (%20 optimal) ürünlerini tek sepette birleştirme stratejisi

bundle_simulation <- store_products %>%
  filter(Product %in% c("Coat (Kaban)", "Sweater (Kazak)")) %>%
  summarise(
    Bundle_Name          = "Winter Combo (Coat + Sweater)",
    Bundle_List_Price    = sum(List_Price),             # 1750 + 650 = 2400 TRY
    Bundle_Unit_Cost     = sum(Unit_Cost),              # 850 + 320 = 1170 TRY
    Max_Possible_Bundles = min(Remaining_Stock),        # 115 Coat vs 240 Sweater -> En fazla 115 paket
    Bundle_Discount_Rate = 0.225,                       # İki optimal oranın ortalaması (%22.5 paket indirimi)
    Bundle_Sale_Price    = Bundle_List_Price * (1 - Bundle_Discount_Rate), # 1860 TRY
    Bundle_Unit_Profit   = Bundle_Sale_Price - Bundle_Unit_Cost,           # Paket başı 690 TRY net kâr
    Expected_Bundles_Sold = round(Max_Possible_Bundles * 0.50),            # Kampanya ivmesiyle %50 satış (58 paket)
    Total_Bundle_Profit  = Expected_Bundles_Sold * Bundle_Unit_Profit      # 40,020 TRY kampanya kârı
  )

print(bundle_simulation)